local ns_id = vim.api.nvim_create_namespace("git_blame")
local augroup = vim.api.nvim_create_augroup("GitBlame", { clear = true })

local DEBOUNCE_MS = 500
local NOT_COMMITTED = " Not Committed Yet"

local timer = nil
local current_mark = nil
local request_id = 0
local user_name_cache = {}

local function run_git(args, opts)
  opts = opts or {}

  local cmd = { "git" }
  vim.list_extend(cmd, args)

  return vim.fn.jobstart(cmd, {
    cwd = opts.cwd,
    stdout_buffered = true,
    stderr_buffered = true,
    on_stdout = opts.on_stdout,
    on_exit = opts.on_exit,
  })
end

local function normalize_stdout(data)
  if type(data) ~= "table" then
    return {}
  end

  if data[#data] == "" then
    table.remove(data, #data)
  end

  return data
end

local function clear_blame(bufnr)
  if bufnr and vim.api.nvim_buf_is_valid(bufnr) then
    vim.api.nvim_buf_clear_namespace(bufnr, ns_id, 0, -1)
  end
  current_mark = nil
end

local function is_file_buffer(bufnr)
  return vim.api.nvim_buf_is_valid(bufnr)
    and vim.api.nvim_buf_is_loaded(bufnr)
    and vim.bo[bufnr].buftype == ""
    and vim.api.nvim_buf_get_name(bufnr) ~= ""
end

local function get_repo_root(file, callback)
  run_git({ "-C", vim.fs.dirname(file), "rev-parse", "--show-toplevel" }, {
    on_stdout = function(_, data)
      data = normalize_stdout(data)
      callback(data[1])
    end,
  })
end

local function get_relative_file(repo_root, file)
  return vim.fs.relpath(repo_root, file) or file
end

local function get_user_name(repo_root, callback)
  if user_name_cache[repo_root] ~= nil then
    callback(user_name_cache[repo_root])
    return
  end

  run_git({ "config", "user.name" }, {
    cwd = repo_root,
    on_stdout = function(_, data)
      data = normalize_stdout(data)
      local name = data[1] or ""
      user_name_cache[repo_root] = name
      callback(name)
    end,
  })
end

local function format_time_ago(timestamp)
  local commit_time = tonumber(timestamp)
  if not commit_time then
    return nil
  end

  local diff = os.time() - commit_time
  if diff < 0 then
    return "Now"
  end

  local seconds = {
    minute = 60,
    hour = 3600,
    day = 86400,
    week = 604800,
    month = 2592000,
    year = 31536000,
  }

  if diff < seconds.minute then
    return "Now"
  elseif diff < seconds.hour then
    local minutes = math.floor(diff / seconds.minute)
    return string.format("%d minute%s ago", minutes, minutes == 1 and "" or "s")
  elseif diff < seconds.day then
    local hours = math.floor(diff / seconds.hour)
    return string.format("%d hour%s ago", hours, hours == 1 and "" or "s")
  elseif diff < seconds.week then
    local days = math.floor(diff / seconds.day)
    return string.format("%d day%s ago", days, days == 1 and "" or "s")
  elseif diff < seconds.month then
    local weeks = math.floor(diff / seconds.week)
    return string.format("%d week%s ago", weeks, weeks == 1 and "" or "s")
  elseif diff < seconds.year then
    local months = math.floor(diff / seconds.month)
    return string.format("%d month%s ago", months, months == 1 and "" or "s")
  end

  local years = math.floor(diff / seconds.year)
  return string.format("%d year%s ago", years, years == 1 and "" or "s")
end

local function parse_blame_porcelain(lines)
  local info = {}
  local header = lines[1] or ""
  info.hash = header:match("^(%S+)")

  for _, line in ipairs(lines) do
    local key, value = line:match("^([%w-]+) (.*)$")
    if key == "author" then
      info.author = value
    elseif key == "author-time" then
      info.author_time = value
    elseif key == "summary" then
      info.summary = value
    end
  end

  return info
end

local function is_uncommitted(info)
  return not info.hash or info.hash:match("^0+$") ~= nil
end

local function is_modified_line(bufnr, line)
  local ok, mini_diff = pcall(require, "mini.diff")
  if not ok then
    return false
  end

  local data = mini_diff.get_buf_data(bufnr)
  if not data or not data.hunks then
    return false
  end

  for _, hunk in ipairs(data.hunks) do
    if hunk.buf_count > 0 and line >= hunk.buf_start and line < hunk.buf_start + hunk.buf_count then
      return true
    end
  end

  return false
end

local function build_message(info, user_name)
  if is_uncommitted(info) then
    return NOT_COMMITTED
  end

  local author = info.author or "Unknown"
  if user_name ~= "" and author == user_name then
    author = "You"
  end

  local time_ago = format_time_ago(info.author_time) or "Unknown time"
  local summary = info.summary or "No commit summary"

  return string.format(" %s, %s • %s", author, time_ago, summary)
end

local function make_request(bufnr, file, line)
  request_id = request_id + 1
  return {
    id = request_id,
    bufnr = bufnr,
    file = file,
    line = line,
  }
end

local function request_is_current(request)
  if request.id ~= request_id or not vim.g.git_blame_enable then
    return false
  end

  if not is_file_buffer(request.bufnr) then
    return false
  end

  if vim.api.nvim_get_current_buf() ~= request.bufnr then
    return false
  end

  if vim.api.nvim_buf_get_name(request.bufnr) ~= request.file then
    return false
  end

  if vim.api.nvim_win_get_cursor(0)[1] ~= request.line then
    return false
  end

  return request.line <= vim.api.nvim_buf_line_count(request.bufnr)
end

local function set_blame(request, text)
  vim.schedule(function()
    if not request_is_current(request) then
      return
    end

    clear_blame(request.bufnr)
    vim.api.nvim_buf_set_extmark(request.bufnr, ns_id, request.line - 1, 0, {
      virt_text = { { text, "GitBlameText" } },
      virt_text_pos = "eol",
      hl_mode = "combine",
    })

    current_mark = {
      bufnr = request.bufnr,
      line = request.line,
    }
  end)
end

local function show_blame(request, repo_root, rel_file)
  if is_modified_line(request.bufnr, request.line) then
    set_blame(request, NOT_COMMITTED)
    return
  end

  local blame_output = {}

  run_git({ "blame", "--line-porcelain", "-L", request.line .. "," .. request.line, "--", rel_file }, {
    cwd = repo_root,
    on_stdout = function(_, data)
      blame_output = normalize_stdout(data)
    end,
    on_exit = function(_, code)
      if code ~= 0 then
        vim.schedule(function()
          if request_is_current(request) then
            clear_blame(request.bufnr)
          end
        end)
        return
      end

      local info = parse_blame_porcelain(blame_output)
      get_user_name(repo_root, function(user_name)
        set_blame(request, build_message(info, user_name))
      end)
    end,
  })
end

local function update_git_blame()
  if timer ~= nil then
    vim.fn.timer_stop(timer)
  end

  timer = vim.fn.timer_start(DEBOUNCE_MS, function()
    timer = nil

    vim.schedule(function()
      if not vim.g.git_blame_enable then
        return
      end

      local bufnr = vim.api.nvim_get_current_buf()
      if not is_file_buffer(bufnr) then
        clear_blame(bufnr)
        return
      end

      local line = vim.api.nvim_win_get_cursor(0)[1]
      if current_mark and current_mark.bufnr == bufnr and current_mark.line == line then
        return
      end

      local file = vim.api.nvim_buf_get_name(bufnr)
      local request = make_request(bufnr, file, line)
      clear_blame(bufnr)

      get_repo_root(file, function(repo_root)
        vim.schedule(function()
          if not repo_root or repo_root == "" or not request_is_current(request) then
            return
          end

          show_blame(request, repo_root, get_relative_file(repo_root, file))
        end)
      end)
    end)
  end)
end

local function setup()
  vim.g.git_blame_enable = vim.g.git_blame_enable ~= false

  vim.api.nvim_clear_autocmds({ group = augroup })

  vim.api.nvim_create_autocmd({ "CursorMoved", "CursorHold" }, {
    group = augroup,
    callback = update_git_blame,
    desc = "Update git blame info for the current line",
  })

  vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "TextChanged", "BufLeave", "BufWipeout" }, {
    group = augroup,
    callback = function(args)
      request_id = request_id + 1
      clear_blame(args.buf)
    end,
    desc = "Clear git blame info",
  })

  vim.api.nvim_create_user_command("GitBlameToggle", function()
    vim.g.git_blame_enable = not vim.g.git_blame_enable
    request_id = request_id + 1
    clear_blame(vim.api.nvim_get_current_buf())
  end, { desc = "Toggle git blame" })
end

setup()
