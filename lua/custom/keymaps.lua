vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

-- 操作符映射
vim.keymap.set('o', "'", '`', { noremap = true })
vim.keymap.set('o', '`', "'", { noremap = true })
vim.keymap.set('n', "'", '`', { noremap = true })
vim.keymap.set('n', '`', "'", { noremap = true })

-- 后退取消搜索高亮
vim.api.nvim_set_keymap('n', '<BS>', [[v:hlsearch ? "<Cmd>nohlsearch\<CR>" : "\<CR>"]], { expr = true, noremap = true })

-- SecureCRT 连接的时候发送的 backspace 是 ctrl-h
-- 注意：这个映射会覆盖 init.lua 中 <C-h> 切到左窗口的映射；
-- 需要切左窗口时请用 <A-h> 或 <C-w>h。
vim.keymap.set('n', '<C-h>', [[v:hlsearch ? ":nohlsearch\<CR>" : "\<CR>"]], { expr = true, noremap = true })

-- 全选操作 普通模式和插入模式下均生效
-- 定义函数：全选复制并保持光标位置
local function async_select_all_and_copy()
  local cursor_pos = vim.fn.getpos '.'
  vim.schedule(function()
    vim.cmd 'normal! ggVG"+y'
    vim.fn.setpos('.', cursor_pos)
  end)
end
-- 映射 Ctrl+A 到函数
vim.keymap.set({ 'n', 'i' }, '<C-a>', async_select_all_and_copy, { desc = '全选并复制到剪贴板（保持光标）' })

-- 复制粘贴操作
vim.keymap.set('v', '<C-x>', '"+x', { noremap = true })
vim.keymap.set('v', '<S-Del>', '"+x', { noremap = true })
vim.keymap.set('v', '<C-c>', '"+y', { noremap = true })
vim.keymap.set('v', '<C-Insert>', '"+y', { noremap = true })
-- 在 windows terminal 中配置了 ctrl+v 粘贴系统剪贴板的内容，这里的配置在这windows terminal平台下在行视图模式下粘贴有问题，可以使用 <leader>p 来粘贴
vim.keymap.set('n', '<C-v>', '"+gP', { noremap = true })
vim.keymap.set('v', '<C-v>', '"+gP', { noremap = true })
vim.keymap.set('i', '<C-v>', '<C-r>+', { noremap = true })
vim.keymap.set('c', '<C-v>', '<C-R>+', { noremap = true })
vim.keymap.set('', '<S-Insert>', '"+gP', { noremap = true })
-- 全局补齐插入模式和命令行模式的 <S-Insert>，不再只在 Neovide 下生效
vim.keymap.set('i', '<S-Insert>', '<C-r>+', { noremap = true })
vim.keymap.set('c', '<S-Insert>', '<C-R>+', { noremap = true })

-- Alt+Shift+V 粘贴系统剪贴板 (参照 <C-v> 的映射), 借助autohotkey等工具将 Ctrl+V 转换成 Alt+Shift+V 发送给 Neovim，这样在 Windows Terminal 中也能正常使用 Ctrl+v 来粘贴系统剪贴板的内容。
vim.keymap.set('n', '<A-S-v>', '"+gP', { noremap = true })
vim.keymap.set('v', '<A-S-v>', '"+gP', { noremap = true })
vim.keymap.set('i', '<A-S-v>', '<C-r>+', { noremap = true })
vim.keymap.set('c', '<A-S-v>', '<C-R>+', { noremap = true })

-- 监听鼠标左键弹起 (Release)
-- 当在可视模式下松开鼠标时，执行 y (yank) 并退出可视模式
-- vim.keymap.set('v', '<LeftRelease>', '"*y', { desc = '鼠标选中即复制到系统剪贴板' })
-- local function yank_and_exit()
--     -- 检查是否处于可视模式（双击拖拽会自动进入可视模式）
--     local mode = vim.api.nvim_get_mode().mode
--     if mode:match("[vV\22]") then
--         -- 执行复制到系统剪贴板
--         vim.cmd('normal! "*y')
--         -- 视觉反馈：瞬间回到普通模式，让用户知道复制完成了
--         vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), 'n', true)
--         print("已成功复制选中内容")
--     end
-- end

-- 鼠标右键点击后复制选中的文字
-- 使用 popup 模式，这是最稳妥的合法参数
-- vim.opt.mousemodel = 'popup'
--  彻底禁用右键菜单内容 (关键点)
-- 这会清空 Neovim 默认的右键菜单，防止它在右键点击时弹出
-- vim.cmd([[
--   silent! aunmenu PopUp
--   silent! aunmenu PopUp.-1-
-- ]])
-- vim.keymap.set({'v', 'x'}, '<RightRelease>', function()
--     yank_and_exit()
-- end, { noremap = true, silent = true })

vim.keymap.set('x', '<RightMouse>', '"+y', { silent = true })
-- vim.keymap.set('n', '<RightMouse>', ':silent! normal! "+yiw<CR>', { silent = true })

-- bufferline 切换标签页后会残留一次顶部点击状态，直接处理拖动可避免跳回旧标签页。
local function select_text_with_left_drag()
  local pos = vim.fn.getmousepos()
  if pos.winid == 0 or pos.line == 0 then return end

  if vim.api.nvim_get_current_win() ~= pos.winid then vim.api.nvim_set_current_win(pos.winid) end
  if vim.api.nvim_get_mode().mode:match '^i' then vim.cmd.stopinsert() end

  local mode = vim.api.nvim_get_mode().mode
  if not mode:match '^[vV\22sS\19]' then vim.cmd.normal { 'v', bang = true } end

  local line = vim.api.nvim_buf_get_lines(0, pos.line - 1, pos.line, false)[1] or ''
  local column = math.min(math.max(pos.column - 1, 0), #line)
  vim.api.nvim_win_set_cursor(pos.winid, { pos.line, column })
end

vim.keymap.set({ 'n', 'x', 's', 'i' }, '<LeftDrag>', select_text_with_left_drag, { desc = 'Select text with mouse drag' })

-- Ctrl+s 进行保存操作
-- vim.keymap.set('n', '<C-s>', ':w<CR>', { noremap = true })
-- vim.keymap.set('v', '<C-s>', '<Esc>:w<CR>', { noremap = true })
-- vim.keymap.set('i', '<C-s>', '<Esc>:w<CR>a', { noremap = true })
-- 使用下边的方法在保存的过程中不会闪的一下出现弹窗
vim.keymap.set({ 'n', 'i', 'v' }, '<C-s>', function()
  local bufname = vim.api.nvim_buf_get_name(0)
  if bufname == '' or bufname:match '^term://' then
    -- 空缓冲区或终端缓冲区
    local cwd = vim.fn.getcwd()
    -- 判断路径是否以分隔符结尾
    local is_ends_with_sep = cwd:match '[\\/]$' ~= nil
    if not is_ends_with_sep then
      local sep = vim.fs.get_separator()
      cwd = cwd .. sep
    end
    local filename = vim.fn.input('Save to: ', cwd, 'file')
    if filename ~= '' then vim.cmd('write ' .. filename) end
  else
    vim.cmd 'w'
  end
end, { desc = 'Save file' })

-- 终端兼容：将 Ctrl-s 转义序列绑定到保存
if vim.fn.has 'terminal' == 1 then vim.keymap.set('t', '<C-s>', [[<C-\><C-n>:w<CR>]], { noremap = true }) end

-- 使用 leader 键进行复制粘贴
vim.keymap.set('v', '<leader>y', '"+y', { noremap = true })
vim.keymap.set('v', '<leader>yy', '"+Y', { noremap = true })
vim.keymap.set('v', '<leader>p', '"+p', { noremap = true })
vim.keymap.set('v', '<leader>P', '"+P', { noremap = true })
vim.keymap.set('n', '<leader>y', '"+y', { noremap = true })
vim.keymap.set('n', '<leader>yy', '"+Y', { noremap = true })
vim.keymap.set('n', '<leader>p', '"+p', { noremap = true })
vim.keymap.set('n', '<leader>P', '"+P', { noremap = true })

-- 复制文件名、路径等到系统剪贴板
-- <leader>cf: 复制当前文件名（不含路径）到剪贴板
--   示例：/path/to/file.txt -> file.txt
vim.keymap.set('n', '<leader>cf', ':let @+ = expand("%:t") | echo "cb> " . @+<CR>', { noremap = true })

-- <leader>cn: 复制当前文件名（不含路径和扩展名）到剪贴板
--   示例：/path/to/file.txt -> file
vim.keymap.set('n', '<leader>cn', ':let @+ = expand("%:t:r") | echo "cb> " . @+<CR>', { noremap = true })

-- <leader>cc: 复制当前文件的完整绝对路径到剪贴板
--   示例：/path/to/file.txt -> /path/to/file.txt
vim.keymap.set('n', '<Leader>cc', ':let @+ = expand("%:p") | echo "cb> " . @+<CR>', { noremap = true })

-- <leader>cd: 复制当前文件所在目录的完整路径到剪贴板
--   示例：/path/to/file.txt -> /path/to
vim.keymap.set('n', '<Leader>cd', ':let @+ = expand("%:p:h") | echo "cb> " . @+<CR>', { noremap = true })

-- <leader>cp: 复制当前文件所在目录的名称到剪贴板（parent dir name）
--   示例：/path/to/file.txt -> to
vim.keymap.set('n', '<Leader>cp', ':let @+ = expand("%:p:h:t") | echo "cb> " . @+<CR>', { noremap = true })

-- 修改粘贴行为
vim.keymap.set('x', 'p', 'p:let @"=@0<CR>', { silent = true })

-- 插入模式下 jk 退出插入模式
vim.keymap.set('i', 'jk', '<Esc>', { noremap = true })

-- 不要通过删除 x 键输入默认寄存器
vim.keymap.set('n', 'x', '"_x', { noremap = true })
vim.keymap.set('v', 'x', '"_x', { noremap = true })
vim.keymap.set('n', 'X', '"_X', { noremap = true })
vim.keymap.set('v', 'X', '"_X', { noremap = true })
vim.keymap.set('n', 's', '"_s', { noremap = true })
vim.keymap.set('v', 's', '"_s', { noremap = true })
vim.keymap.set('n', 'S', '"_S', { noremap = true })
vim.keymap.set('v', 'S', '"_S', { noremap = true })
vim.keymap.set('n', 'C', '"_C', { noremap = true })
vim.keymap.set('v', 'C', '"_C', { noremap = true })

-- 插入模式下 Ctrl-Z 撤销，Ctrl-Y 恢复
vim.keymap.set('i', '<C-z>', '<C-O>u', { noremap = true })
vim.keymap.set('i', '<C-y>', '<C-O><C-r>', { noremap = true })

-- 修改 Y 命令为复制到最后一行
vim.keymap.set('n', 'Y', 'y$', { noremap = true })

-- Tab 键转成 %
vim.keymap.set('n', '<Tab>', '%', { noremap = true })
vim.keymap.set('v', '<Tab>', '%', { noremap = true })
vim.keymap.set('n', '>', '>>', { noremap = true })
vim.keymap.set('v', '>', '>gv', { noremap = true })
vim.keymap.set('n', '<', '<<', { noremap = true })
vim.keymap.set('v', '<', '<gv', { noremap = true })

-- 回车直接加上一行
vim.keymap.set('n', '<CR>', 'o<Esc>', { noremap = true })
vim.keymap.set('n', '<C-CR>', 'O<Esc>', { noremap = true })
vim.keymap.set('n', '<NL>', 'O<Esc>', { noremap = true })
vim.keymap.set('i', '<C-CR>', '<C-O>O', { noremap = true })
vim.keymap.set('i', '<NL>', '<C-O>O', { noremap = true })
vim.keymap.set('i', '<S-CR>', '<C-O>o', { noremap = true, desc = '在当前行下方新建一行并保持插入模式' })

-- 新建标签快捷键（仅普通模式；插入/命令行/可视模式的 <C-t> 保留原生缩进行为）
vim.keymap.set('n', '<C-t>', '<Cmd>tabnew<CR>', { noremap = true, desc = 'New tab' })

-- 关闭当前窗口/标签页快捷键（仅普通模式；插入/命令行的 <C-w> 保留原生删词）
vim.keymap.set('n', '<C-w>', '<Cmd>close<CR>', { noremap = true, desc = 'Close current window/tab' })

-- <C-w> 被上面的关闭映射占用后会遮蔽原生 <C-w> 前缀，这里显式补回窗口切换
vim.keymap.set('n', '<C-w>h', '<Cmd>wincmd h<CR>', { noremap = true, desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-w>j', '<Cmd>wincmd j<CR>', { noremap = true, desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-w>k', '<Cmd>wincmd k<CR>', { noremap = true, desc = 'Move focus to the upper window' })
vim.keymap.set('n', '<C-w>l', '<Cmd>wincmd l<CR>', { noremap = true, desc = 'Move focus to the right window' })

-- -- 插入模式下粘贴
-- vim.keymap.set('i', '<S-Insert>', '<C-R>+')
-- -- 普通模式下粘贴
-- vim.keymap.set('n', '<S-Insert>', '"+P')
-- -- 命令行模式下粘贴
-- vim.keymap.set('c', '<S-Insert>', '<C-R>+')
-- -- 可视模式下替换粘贴
-- vim.keymap.set('v', '<S-Insert>', '"+P')

-- 从寄存器或系统剪切板里查找
vim.keymap.set('n', '<Leader>nn', '/<C-R>"<CR>', { noremap = true })
vim.keymap.set('n', '<Leader>n<space>', '/<C-R>+<CR>', { noremap = true })
vim.keymap.set('n', '<Leader>NN', '?<C-R>"<CR>', { noremap = true })
vim.keymap.set('n', '<Leader>N<space>', '?<C-R>+<CR>', { noremap = true })


-- 向下滚动 1/3 屏幕 (对应 Ctrl-e)
vim.keymap.set('n', '<Leader>d', function()
  local lines = math.floor(vim.api.nvim_win_get_height(0) / 3)
  vim.cmd('normal! ' .. lines .. '\x05') -- \x05 是 Ctrl-e 的转义码
end, { silent = true, desc = 'Scroll down 1/3 screen' })

-- 向上滚动 1/3 屏幕 (对应 Ctrl-y)
vim.keymap.set('n', '<Leader>u', function()
  local lines = math.floor(vim.api.nvim_win_get_height(0) / 3)
  vim.cmd('normal! ' .. lines .. '\x19') -- \x19 是 Ctrl-y 的转义码
end, { silent = true, desc = 'Scroll up 1/3 screen' })

-- n当前标签页下，分割一个空白窗口，做差异对比; n 表示 Normal 模式，<C-d> 代表 Ctrl+d
-- 映射为 <leader>dn (d 代表 diff, n 代表 new)
vim.keymap.set('n', '<leader>dn', ':vnew | windo diffthis<CR>', { desc = 'Diff with empty buffer' })
-- 直接对比当前文件和指定文件的差异,我们将 silent 设为 false。这是因为你需要看到命令行弹出的 :vert diffsplit 提示，才能知道接下来要输入路径
-- 映射为 <leader>df (d 代表 diff, f 代表 file)
-- 末尾不加 <CR>，方便您直接输入文件名
vim.keymap.set('n', '<leader>df', ':vert diffsplit ', { desc = 'Diff with file' })

-- 拆分窗口切换
vim.api.nvim_set_keymap('n', '<A-h>', '<C-w>h', { noremap = true })
vim.api.nvim_set_keymap('n', '<A-j>', '<C-w>j', { noremap = true })
vim.api.nvim_set_keymap('n', '<A-k>', '<C-w>k', { noremap = true })
vim.api.nvim_set_keymap('n', '<A-l>', '<C-w>l', { noremap = true })

-- 分屏窗口大小调整 (使用 Alt + uiop)
-- vim.keymap.set('n', '<A-i>', '<C-w>+', { desc = 'Increase window height' })
-- vim.keymap.set('n', '<A-u>', '<C-w>-', { desc = 'Decrease window height' })
-- vim.keymap.set('n', '<A-o>', '<C-w>>', { desc = 'Increase window width' })
-- vim.keymap.set('n', '<A-y>', '<C-w><', { desc = 'Decrease window width' })
vim.keymap.set('n', '<leader>r', function()
  vim.notify('Resize mode: h/l width -/+2, j/k height -/+2, Esc/q quit', vim.log.levels.INFO)
  while true do
    local ok, key = pcall(vim.fn.getchar)
    if not ok then break end

    local c = vim.fn.nr2char(key)
    if c == 'h' then
      vim.cmd 'vertical resize -2'
    elseif c == 'l' then
      vim.cmd 'vertical resize +2'
    elseif c == 'j' then
      vim.cmd 'resize -2'
    elseif c == 'k' then
      vim.cmd 'resize +2'
    elseif c == '\27' or c == 'q' then -- Esc
      break
    end

    -- 重绘屏幕
    vim.cmd 'redraw!'
  end
end, { desc = 'Enter window resize mode' })

-- 映射 Ctrl+Backspace 删除前一个单词
vim.api.nvim_set_keymap('i', '<C-BS>', '<C-w>', { noremap = true })
vim.api.nvim_set_keymap('c', '<C-BS>', '<C-w>', { noremap = true })

-- ReplaceWithRegister 的 gr{motion} 与 LSP 默认的 gra/gri/grt 冲突：
-- 删除这三个全局 LSP 映射，保留 gr+i / gr+a 等内部、外部文本对象给 ReplaceWithRegister。
-- LSP 的“跳转到实现”改在 init.lua 的 LspAttach 中用 buffer-local 的 grI（大写 I）提供，
-- “查找引用”用 grr；这样 <Leader>gr iw / gr aw 仍能正常工作。
if vim.fn.maparg('gra', 'n') ~= '' then vim.keymap.del('n', 'gra') end
if vim.fn.maparg('gri', 'n') ~= '' then vim.keymap.del('n', 'gri') end
if vim.fn.maparg('grt', 'n') ~= '' then vim.keymap.del('n', 'grt') end

-- 普通模式下：注释/取消注释当前行
vim.keymap.set('n', '<C-_>', 'gcc', { remap = true, desc = 'Toggle line comment' })
vim.keymap.set('n', '<C-/>', 'gcc', { remap = true, desc = 'Toggle line comment' })

-- 插入模式下：注释当前行并保持在插入模式
-- 这里先回到普通模式执行 gcc，再返回插入模式,光标处在行尾
-- vim.keymap.set('i', '<C-_>', '<Esc>gccA', { remap = true, desc = 'Toggle line comment' })
-- vim.keymap.set('i', '<C-/>', '<Esc>gccA', { remap = true, desc = 'Toggle line comment' })

-- 插入模式下注释当前行：先切换成普通模式，进行注释操作，，再切换回插入模式，并且保持光标位置不变
local function toggle_comment_insert_mode()
  local win = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  local old_line_len = #vim.api.nvim_get_current_line()

  -- 1. 退出插入模式
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'n', false)

  -- 2. 调度执行注释
  vim.schedule(function()
    vim.cmd 'normal gcc'

    -- 3. 再次调度：计算偏移并恢复
    vim.schedule(function()
      if vim.api.nvim_win_is_valid(win) then
        local new_line_len = #vim.api.nvim_get_current_line()
        -- 计算长度差：新长度 - 旧长度
        -- 如果是注释，偏移量为正；如果是取消注释，偏移量为负
        local diff = new_line_len - old_line_len

        -- 更新光标列位置，确保不小于 0
        local new_col = math.max(0, cursor[2] + diff)

        vim.api.nvim_win_set_cursor(win, { cursor[1], new_col })
        vim.cmd 'startinsert'
      end
    end)
  end)
end
-- 插入模式下注释当前行
vim.keymap.set('i', '<C-/>', toggle_comment_insert_mode, { desc = 'Toggle comment with offset' })
vim.keymap.set('i', '<C-_>', toggle_comment_insert_mode, { desc = 'Toggle comment with offset' })

-- 可选：可视模式下（按行注释选择的部分）
vim.keymap.set('v', '<C-_>', 'gc', { remap = true, desc = 'Toggle comment for selection' })
vim.keymap.set('v', '<C-/>', 'gc', { remap = true, desc = 'Toggle comment for selection' })

-- 解决在 WSL (Windows Subsystem for Linux) 环境下，Neovim 与 Windows 系统剪贴板无法互通的问题
local function setup_clipboard()
  if vim.fn.executable 'win32yank.exe' == 1 then
    -- 您的现有配置
    vim.g.clipboard = {
      name = 'win32yank-wsl',
      copy = {
        ['+'] = 'win32yank.exe -i --crlf',
        ['*'] = 'win32yank.exe -i --crlf',
      },
      paste = {
        ['+'] = 'win32yank.exe -o --lf',
        ['*'] = 'win32yank.exe -o --lf',
      },
      cache_enabled = true, -- 启用缓存提升性能
    }
  elseif vim.fn.executable 'clip.exe' == 1 then
    vim.g.clipboard = {
      name = 'windows-clip',
      copy = {
        ['+'] = 'iconv -f UTF-8 -t UTF-16LE | clip.exe',
        ['*'] = 'iconv -f UTF-8 -t UTF-16LE | clip.exe',
      },
      paste = {
        ['+'] = 'powershell.exe Get-Clipboard',
        ['*'] = 'powershell.exe Get-Clipboard',
      },
      cache_enabled = true, -- 启用缓存提升性能
    }
  end
end
-- setup_clipboard()

-- 实现 Ctrl + 鼠标左键 点击打开链接
vim.keymap.set('n', '<C-LeftMouse>', function()
  -- 获取鼠标点击的窗口和行列位置
  local mouse_pos = vim.fn.getmousepos()

  -- 检查点击是否在有效的普通窗口内（排除侧边栏、浮动窗等）
  if mouse_pos.winid == 0 or vim.api.nvim_win_get_config(mouse_pos.winid).relative ~= '' then return end

  -- 1. 切换到点击的窗口
  vim.api.nvim_set_current_win(mouse_pos.winid)
  -- 2. 将光标移动到点击的行和列
  vim.api.nvim_win_set_cursor(mouse_pos.winid, { mouse_pos.line, mouse_pos.column - 1 })

  -- 3. 执行打开链接的命令
  vim.cmd 'normal gx'
end, { desc = 'Move cursor and open URL under mouse' })
