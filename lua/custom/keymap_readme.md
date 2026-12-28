# Neovim 快捷键配置文档

> 最后核对：2026-12-28（Neovim 0.13.0，Kickstart + vim.pack）\
> 配置根目录：`C:\Users\wangx\AppData\Local\nvim`
>
> “配置位置”一列均相对于 Neovim 配置根目录，格式为 `文件:行` 或 `文件:起-止行`。
> 只写“Neovim 内置”或“插件默认”的条目表示本仓库没有为它单独写映射。

---

## 目录

- [基础设置](#基础设置)
- [文件操作](#文件操作)
- [剪贴板操作](#剪贴板操作)
- [鼠标操作](#鼠标操作)
- [窗口管理](#窗口管理)
- [标签页管理](#标签页管理)
- [文件搜索](#文件搜索)
- [LSP 功能](#lsp-功能)
- [Git 操作](#git-操作)
- [注释操作](#注释操作)
- [滚动操作](#滚动操作)
- [代码格式化](#代码格式化)
- [补全与 AI 辅助](#补全与-ai-辅助)
- [文本对象与环绕](#文本对象与环绕)
- [编辑与导航自定义](#编辑与导航自定义)
- [文件管理](#文件管理)
- [其他工具](#其他工具)
- [命令](#命令)
- [冲突与注意事项](#冲突与注意事项)
- [附加信息](#附加信息)

---

## 基础设置

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<Space>` | 前缀（普通/可视/操作符等待等） | Leader 键（前缀）。`init.lua` 先设为空格，`keymaps.lua` 再以相同值覆盖。插入模式里的空格仍然是普通空格，不会触发 Leader 映射 | `init.lua:98`、`lua/custom/keymaps.lua:1` |
| `\` | 前缀 | `maplocalleader`（本地 Leader） | `lua/custom/keymaps.lua:2` |
| `<BS>` | 普通 | 有搜索高亮时取消高亮，否则执行回车 | `lua/custom/keymaps.lua:11` |
| `<C-h>` | 普通 | 有搜索高亮时取消高亮，否则执行回车（兼容 SecureCRT 的 backspace）。**会覆盖左窗口切换**，见[冲突说明](#冲突与注意事项) | `lua/custom/keymaps.lua:16` |
| `<Esc>` | 普通 | 取消搜索高亮 | `init.lua:186` |
| `<Esc><Esc>` | 终端 | 退出终端模式（相当于 `<C-\><C-n>`） | `init.lua:220` |
| `<C-s>` | 普通/插入/可视 | 保存文件；空缓冲区或终端缓冲区会弹出 `Save to:` 另存为 | `lua/custom/keymaps.lua:105-121` |
| `<C-s>` | 终端 | 退出终端插入模式后执行 `:w`（仅当 Neovim 支持 terminal 特性时注册） | `lua/custom/keymaps.lua:124` |
| `<C-z>` | 插入 | 撤销（Undo） | `lua/custom/keymaps.lua:176` |
| `<C-y>` | 插入 | 恢复（Redo） | `lua/custom/keymaps.lua:177` |
| `jk` | 插入 | 退出插入模式 | `lua/custom/keymaps.lua:161` |
| `<C-BS>` | 插入/命令行 | 删除前一个单词（映射为 `<C-w>`） | `lua/custom/keymaps.lua:282-283` |

---

## 文件操作

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<leader>cf` | 普通 | 复制当前文件名（不含路径）到剪贴板 `+` | `lua/custom/keymaps.lua:139` |
| `<leader>cn` | 普通 | 复制当前文件名（不含路径和扩展名）到剪贴板 `+` | `lua/custom/keymaps.lua:143` |
| `<leader>cc` | 普通 | 复制当前文件的完整绝对路径到剪贴板 `+` | `lua/custom/keymaps.lua:147` |
| `<leader>cd` | 普通 | 复制当前文件所在目录的完整路径到剪贴板 `+` | `lua/custom/keymaps.lua:151` |
| `<leader>cp` | 普通 | 复制当前文件所在目录的名称到剪贴板 `+` | `lua/custom/keymaps.lua:155` |
| `gx` | 普通 | 打开光标下的链接/文件路径（Neovim 内置） | Neovim 内置；鼠标入口见 `lua/custom/keymaps.lua:374-388` |
| `<C-LeftMouse>` | 普通 | 把光标移到鼠标点击处并调用 `gx` 打开链接 | `lua/custom/keymaps.lua:374-388` |

---

## 剪贴板操作

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<C-a>` | 普通/插入 | 全选并复制到系统剪贴板（保持光标位置） | `lua/custom/keymaps.lua:20-28` |
| `<C-x>` / `<S-Del>` | 可视 | 剪切到系统剪贴板 | `lua/custom/keymaps.lua:31-32` |
| `<C-c>` / `<C-Insert>` | 可视 | 复制到系统剪贴板 | `lua/custom/keymaps.lua:33-34` |
| `<C-v>` | 普通/可视/插入/命令行 | 从系统剪贴板粘贴 | `lua/custom/keymaps.lua:36-39` |
| `<S-Insert>` | 普通/可视/选择/操作符等待/插入/命令行 | 从系统剪贴板粘贴（插入/命令行模式已改为全局生效，不再只在 Neovide 下生效） | `lua/custom/keymaps.lua:40`、`lua/custom/keymaps.lua:42-43` |
| `<A-S-v>` | 普通/可视/插入/命令行 | 从系统剪贴板粘贴。给 AutoHotkey 等把 Ctrl+V 转成 Alt+Shift+V 的场景用；终端里通常显示为 `<M-V>` | `lua/custom/keymaps.lua:46-49` |
| `<leader>y` | 普通/可视 | 复制选区/动作到系统剪贴板 | `lua/custom/keymaps.lua:127`、`lua/custom/keymaps.lua:131` |
| `<leader>yy` | 普通/可视 | 复制整行到系统剪贴板 | `lua/custom/keymaps.lua:128`、`lua/custom/keymaps.lua:132` |
| `<leader>p` / `<leader>P` | 普通/可视 | 从系统剪贴板粘贴（`p` / `P`） | `lua/custom/keymaps.lua:129-130`、`lua/custom/keymaps.lua:133-134` |
| `p` | 可视 | 粘贴后把默认寄存器 `"` 恢复为 `0`，避免覆盖复制内容 | `lua/custom/keymaps.lua:158` |

> 说明：`vim.o.clipboard` 没有开启（`init.lua:125`、`lua/custom/options.lua:55` 都是注释状态），所有系统剪贴板操作都是显式使用 `+` 寄存器。
> 文件末尾的 `setup_clipboard()`（WSL 的 win32yank/clip.exe 适配）虽然有定义，但调用被注释（`lua/custom/keymaps.lua:341-371`），**当前没有启用**。

---

## 鼠标操作

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<RightMouse>` | 可视 | 右键把当前选中的文字复制到系统剪贴板 `+` | `lua/custom/keymaps.lua:79` |
| `<LeftDrag>` | 普通/可视/选择/插入 | 左键拖拽选择文字；先切到拖拽所在窗口再进入选择，避免 bufferline 切标签后残留点击状态导致跳回旧标签 | `lua/custom/keymaps.lua:83-98` |
| `<C-LeftMouse>` | 普通 | 点击链接并执行 `gx` | `lua/custom/keymaps.lua:374-388` |

---

## 窗口管理

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<C-l>` | 普通 | 焦点切到右侧窗口 | `init.lua:233` |
| `<C-j>` | 普通 | 焦点切到下方窗口 | `init.lua:234` |
| `<C-k>` | 普通 | 焦点切到上方窗口 | `init.lua:235` |
| `<C-h>` | 普通 | **实际不切窗口**：被 `keymaps.lua:16` 覆盖为取消搜索高亮。原本的切左窗口映射在 `init.lua:232`，已被覆盖 | `init.lua:232`（被 `lua/custom/keymaps.lua:16` 覆盖） |
| `<A-h>` / `<A-j>` / `<A-k>` / `<A-l>` | 普通 | 窗口焦点切换（左/下/上/右） | `lua/custom/keymaps.lua:247-250` |
| `<C-w>h` / `<C-w>j` / `<C-w>k` / `<C-w>l` | 普通 | 原生窗口切换（左/下/上/右）。因为 `<C-w>` 被占用，这里用显式映射补回 | `lua/custom/keymaps.lua:205-208` |
| `<C-w>` | 普通 | 执行 `:close`：关闭当前窗口；如果它是当前标签页唯一的窗口且还有其他标签页，则关闭该标签页；如果它是 Neovim 最后一个窗口，则报 `E444: Cannot close last window`，**不会退出**。**不是** `SmartTabClose`，无保存提示逻辑。单独按 `<C-w>` 会等 `timeoutlen`（1500ms）确认不是 `<C-w>h/j/k/l` 后才触发 | `lua/custom/keymaps.lua:202`、`lua/custom/options.lua:25` |
| `<leader>dn` | 普通 | 新建空分屏并做差异对比 | `lua/custom/keymaps.lua:240` |
| `<leader>df` | 普通 | 对比当前文件和指定文件（命令末尾不带 `<CR>`，输入路径后回车） | `lua/custom/keymaps.lua:244` |
| `<leader>r` | 普通 | 进入窗口大小调整模式（`h/l/j/k` 调整当前窗口大小，`Esc`/`q` 退出） | `lua/custom/keymaps.lua:257-279` |

### 分屏窗口大小调整模式

进入 `<leader>r` 后使用（调整的是**当前窗口**，不是相邻窗口）：

| 按键 | 说明 | 配置位置 |
|------|------|----------|
| `h` | 当前窗口宽度 -2 列（`vertical resize -2`） | `lua/custom/keymaps.lua:264-265` |
| `l` | 当前窗口宽度 +2 列（`vertical resize +2`） | `lua/custom/keymaps.lua:266-267` |
| `j` | 当前窗口高度 -2 行（`resize -2`） | `lua/custom/keymaps.lua:268-269` |
| `k` | 当前窗口高度 +2 行（`resize +2`） | `lua/custom/keymaps.lua:270-271` |
| `Esc` / `q` | 退出调整模式 | `lua/custom/keymaps.lua:272-273` |

---

## 标签页管理

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<C-t>` | 普通 | 新建标签页（仅普通模式；插入/可视/命令行的 `<C-t>` 保留原生缩进行为） | `lua/custom/keymaps.lua:199` |
| `<C-w>` | 普通 | `:close` 关闭当前窗口；当前标签页只剩这一个窗口时关闭该标签页；Neovim 仅剩最后一个窗口时报 `E444` 且不退出。仅普通模式；插入/命令行的 `<C-w>` 保留原生删词 | `lua/custom/keymaps.lua:202` |
| `<A-t>` | 普通/插入 | 新建标签页（Bufferline） | `lua/custom/plugins/bufferline.lua:53` |
| `<A-w>` | 普通/插入 | 智能关闭标签页 `SmartTabClose` | `lua/custom/plugins/bufferline.lua:54` |
| `<A-1>` ~ `<A-9>` | 普通/插入 | 切换到第 1~9 个标签页 | `lua/custom/plugins/bufferline.lua:82-84` |
| `<A-u>` | 普通 | 标签页循环上一个（BufferLineCyclePrev） | `lua/custom/plugins/bufferline.lua:57` |
| `<A-i>` | 普通 | 标签页循环下一个（BufferLineCycleNext） | `lua/custom/plugins/bufferline.lua:58` |
| `<A-S-u>` | 普通 | 当前标签页向左移动 | `lua/custom/plugins/bufferline.lua:61-68` |
| `<A-S-i>` | 普通 | 当前标签页向右移动 | `lua/custom/plugins/bufferline.lua:71-79` |

> `bufferline.lua` 没有映射 `<A-h/l>` 滚动键；实际循环标签用的是 `<A-u>` / `<A-i>`（`lua/custom/plugins/bufferline.lua:57-58`）。底部 UI 注释已同步改正。

### 智能关闭标签页说明（仅 `<A-w>` / `:SmartTabClose`）

`SmartTabClose` 定义在 `lua/custom/plugins/bufferline.lua:13-49`：

- 当前缓冲区未修改：执行 `q!` 关闭；仅剩最后一个窗口/标签页时退出 Neovim。
- 当前缓冲区已修改：弹窗 `Save / Discard / Cancel`（`lua/custom/plugins/bufferline.lua:27-47`）。
  - `Save`：保存并关闭；空缓冲区或终端缓冲区会要求输入文件名。
  - `Discard`：`q!` 放弃修改。
  - `Cancel`：什么都不做（`:h confirm` 的取消分支）。
- `<C-w>` 只是 `:close`，没有调用 `SmartTabClose`，也不走保存/放弃/取消弹窗；`<A-w>` 才是智能关闭。
- `<C-w>` 只映射在普通模式；`<A-w>`/`<A-t>`/`<A-1..9>` 映射在普通和插入模式。仅剩最后一个窗口时 `<C-w>` 会报 `E444`，不会退出 Neovim。

---

## 文件搜索

以下均为 Telescope 映射，定义在 `init.lua:599-672` 的搜索配置块内。

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<leader>sh` | 普通 | 搜索帮助文档 | `init.lua:599` |
| `<leader>sk` | 普通 | 搜索键位映射 | `init.lua:600` |
| `<leader>sf` | 普通 | 查找文件 | `init.lua:601` |
| `<leader>ss` | 普通 | 搜索 Telescope 内置功能 | `init.lua:602` |
| `<leader>sw` | 普通/可视 | 搜索当前单词/选区 | `init.lua:603` |
| `<leader>sg` | 普通 | 全局搜索（live grep） | `init.lua:604` |
| `<leader>sd` | 普通 | 搜索诊断信息 | `init.lua:605` |
| `<leader>sr` | 普通 | 恢复上次搜索 | `init.lua:606` |
| `<leader>s.` | 普通 | 搜索最近文件（`.` 重复） | `init.lua:607` |
| `<leader>sc` | 普通 | 搜索命令 | `init.lua:608` |
| `<leader><leader>` | 普通 | 查找现有缓冲区 | `init.lua:609` |
| `<leader>sn` | 普通 | 搜索 Neovim 配置文件（cwd 设为配置目录） | `init.lua:672` |
| `<leader>/` | 普通 | 当前缓冲区模糊搜索 | `init.lua:649-655` |
| `<leader>s/` | 普通 | 在已打开的文件中全局搜索 | `init.lua:659-669` |

### Telescope 内覆盖的按键

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<CR>` | Telescope 输入/普通 | 选中项对应的 buffer 已在某个窗口/标签页打开则跳过去；否则在新标签页打开 | `lua/custom/plugins/bufferline.lua:89-120` |

> Telescope 自身的 `<C-/>`（插入模式查看帮助）和 `?`（普通模式查看帮助）是插件默认键位，本仓库未改（`init.lua:558-564` 有说明）。

---

## LSP 功能

LSP 映射只在 LSP 附加到缓冲区时生效（`LspAttach`）。`gd`/`grr`/`grI`/`gO`/`gW` 在 `init.lua:613-646` 的 Telescope 回调里注册；`grn`/`grD`/`<leader>th` 在 `init.lua:714-776` 的 LSP 回调里注册。

### 跳转与符号

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `gd` | 普通 | 跳转到定义（Telescope `lsp_definitions`）。补回的同名映射 | `init.lua:621` |
| `grr` | 普通 | 查找引用（Telescope `lsp_references`）。仅在 LSP 缓冲区覆盖 ReplaceWithRegister 的 `grr` | `init.lua:625` |
| `grI` | 普通 | 跳转到实现（Telescope `lsp_implementations`）。**大写 `I`**；小写 `gri` 被删除以保留 `gr` + `i` 文本对象 | `init.lua:631` |
| `gO` | 普通 | 当前文件文档符号 | `init.lua:635` |
| `gW` | 普通 | 工作区符号 | `init.lua:639` |
| `grn` | 普通 | 重命名符号 | `init.lua:729`（`map` 辅助函数在 `init.lua:722-725`） |
| `grD` | 普通 | 跳转到声明（不是定义） | `init.lua:737` |
| `<leader>th` | 普通 | 切换 Inlay Hints（仅当 LSP 支持 `textDocument/inlayHint` 时注册） | `init.lua:772-774` |

> - 跳转后返回：用 `<C-o>`（跳转列表上一个位置）。`<C-t>` 已在 `lua/custom/keymaps.lua:199` 映射为新建标签页，不能用来返回。
> - 普通模式的 `gra`（code action）、`gri`（implementation）、`grt`（type definition）在 `lua/custom/keymaps.lua:289-291` 被显式删除，避免和 ReplaceWithRegister 的 `gr{motion}` 抢前缀；所以 **普通模式 `gri` 不可用**，实现跳转用上面的 `grI`。可视模式的默认 `gra`（code action）未被删除，仍可用（Neovim 内置）。
> - Neovim 0.13 内置的 `grx`（运行 CodeLens）仍可用，本仓库未重映射；其他内置默认（如 `grr` 引用）在 LSP 缓冲区被本仓库的 `grr` 覆盖。

### 诊断相关

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<leader>q` | 普通 | 把当前诊断放入位置列表并打开（`vim.diagnostic.setloclist`，不是 quickfix） | `init.lua:212` |
| `[d` / `]d` | 普通 | 跳到上一个/下一个诊断 | Neovim 内置默认；诊断样式与自动悬浮在 `init.lua:190-210` |
| `[D` / `]D` | 普通 | 跳到第一个/最后一个诊断 | Neovim 内置默认 |

---

## Git 操作

以下映射由 gitsigns 的 `on_attach` 在带有 git 改动的缓冲区里注册（`init.lua:366-405`）。

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `]c` | 普通 | 下一个 git hunk（diff 模式下走原生 `]c`） | `init.lua:368-374` |
| `[c` | 普通 | 上一个 git hunk（diff 模式下走原生 `[c`） | `init.lua:376-382` |
| `<leader>hs` | 普通 | 暂存当前 hunk | `init.lua:388` |
| `<leader>hs` | 可视 | 暂存选中范围所在的 hunk | `init.lua:385` |
| `<leader>hr` | 普通 | 重置当前 hunk | `init.lua:389` |
| `<leader>hr` | 可视 | 重置选中范围所在的 hunk | `init.lua:386` |
| `<leader>hS` | 普通 | 暂存整个缓冲区 | `init.lua:390` |
| `<leader>hR` | 普通 | 重置整个缓冲区 | `init.lua:391` |
| `<leader>hp` | 普通 | 预览 hunk | `init.lua:392` |
| `<leader>hi` | 普通 | 行内预览 hunk | `init.lua:393` |
| `<leader>hb` | 普通 | 显示整行 blame | `init.lua:394` |
| `<leader>hd` | 普通 | 与暂存区（index）比较 | `init.lua:395` |
| `<leader>hD` | 普通 | 与上一次提交比较 | `init.lua:396` |
| `<leader>hQ` | 普通 | 整个仓库的改动放入 quickfix 列表 | `init.lua:397` |
| `<leader>hq` | 普通 | 当前文件的改动放入 quickfix 列表 | `init.lua:398` |
| `<leader>tb` | 普通 | 切换当前行 blame 显示 | `init.lua:400` |
| `<leader>tw` | 普通 | 切换行内单词级 diff | `init.lua:401` |
| `ih` | 操作符等待/可视 | hunk 文本对象（`vih`/`dih` 等） | `init.lua:403` |

---

## 注释操作

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<C-_>` / `<C-/>` | 普通 | 注释/取消注释当前行（`gcc`） | `lua/custom/keymaps.lua:294-295` |
| `<C-_>` / `<C-/>` | 插入 | 注释/取消注释当前行并保持在插入模式，按行长度变化恢复光标列 | `lua/custom/keymaps.lua:303-334`（映射在 `333-334`） |
| `<C-_>` / `<C-/>` | 可视 | 注释/取消注释选中行（`gc`） | `lua/custom/keymaps.lua:337-338` |

### `/* ... */` 块注释

对于支持 `/* ... */` 的语言，可以使用 `mini.surround` 为多行代码添加块注释（`mini.surround` 在 `init.lua:518` 启用）：

1. 按 `V` 进入行选择模式并选中多行。
2. 按 `sa?`，在左侧提示中输入 `/*` 并回车。
3. 在右侧提示中输入 `*/` 并回车。

结果示例：

```c
/*第一行
第二行
第三行*/
```

`<C-_>` / `<C-/>` 仍然使用当前文件类型的行注释格式，例如 C/C++ 中的 `//`。

---

## 滚动操作

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<leader>d` | 普通 | 向下滚动 1/3 屏幕 | `lua/custom/keymaps.lua:227-230` |
| `<leader>u` | 普通 | 向上滚动 1/3 屏幕 | `lua/custom/keymaps.lua:233-236` |
| `<C-f>` | 普通/插入/选择 | 优先滚动 Noice/LSP 悬浮窗；没有可滚动悬浮窗时回退到原生 `<C-f>` | `lua/custom/plugins/noice.lua:109-116` |
| `<C-b>` | 普通/插入/选择 | 优先滚动 Noice/LSP 悬浮窗；没有可滚动悬浮窗时回退到原生 `<C-b>` | `lua/custom/plugins/noice.lua:109-116` |

> 注意：`<C-f>` / `<C-b>` 只映射了 `n`、`i`、`s`（选择模式），**没有**命令行模式；旧文档写的“命令行”不正确。

---

## 代码格式化

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<leader>f` | 普通/可视 | 调用 conform.nvim 异步格式化当前缓冲区 | `init.lua:899` |

> - conform 配置在 `init.lua:870-897`：`default_format_opts.lsp_format = 'fallback'`，因此配置了外部 formatter 时优先用外部，否则回退到 LSP 格式化。
> - Lua 使用 stylua（`init.lua:794` 的 `stylua = {}`）；`lua_ls` 的格式化能力在 `init.lua:799` 被禁用，避免重复格式化。
> - `enabled_filetypes` 目前为空（`init.lua:875-878`），所以**没有开启保存时自动格式化**，需要手动按 `<leader>f`。其他语言要自行在 `formatters_by_ft` 中添加格式化器。

---

## 补全与 AI 辅助

### blink.cmp 补全 + minuet-ai（原 Copilot 配置已移除）

当前补全由 `blink.cmp` 管理，AI 补全源是 `minuet-ai.nvim`（qoder 的 `deepseek-v4.1-flash-1017`），不再使用 Copilot。旧文档里的 `<M-l>`、`<M-j>`、`<M-]>`、`<M-[>`、`<C-]>` 等 Copilot 快捷在没有配置，已删除。

插入模式自定义键位（`init.lua:973-979`，`preset = 'default'`）：

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<Tab>` | 插入 | 补全菜单可见时接受补全；否则回退（snippet 跳转/原生 Tab） | `init.lua:977` |
| `<CR>` | 插入 | 补全菜单可见时接受补全；否则回退到原生回车 | `init.lua:978` |
| `<A-/>` | 插入 | 显示补全菜单 / 显示文档 / 隐藏文档 | `init.lua:979` |

> `preset = 'default'` 还提供 `<C-Space>`（显示/文档）、`<C-e>`（取消）、`<C-y>`（接受）、`<C-n>/<C-p>/<Up>/<Down>`（选择）、`<C-b>/<C-f>`（滚动文档）、`<C-k>`（签名帮助）等默认键；这些来自 blink.cmp 插件预设（`init.lua:973` 启用），不是本文件逐条写的。
>
> `nvim-autopairs`（`lua/kickstart/plugins/autopairs.lua:4-5`）启动时也给插入模式 `<CR>` 注册了全局映射；blink.cmp 会在 `InsertEnter` 时为当前 buffer 设置 buffer-local 的 `<CR>`、`<Tab>` 等映射，buffer-local 优先，所以启用补全的 buffer 里 `<CR>` 优先用于接受补全。

命令行模式（`init.lua:924-950`）：

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<Tab>` | 命令行 | 选择并接受补全项 | `init.lua:928` |
| `<Esc>` | 命令行 | 关闭补全菜单；菜单未打开或关闭后退出命令行（发送 `<C-c>`） | `init.lua:930-934` |
| `<CR>` | 命令行 | 显式声明 `fallback`，保持原生回车行为 | `init.lua:929` |

- minuet 配置：`lua/custom/plugins/minuet.lua:13-49`（模型 `deepseek-v4.1-flash-1017` 在 `lua/custom/plugins/minuet.lua:31`，`request_timeout = 15` 在 `lua/custom/plugins/minuet.lua:19`，`blink.enable_auto_complete = true` 在 `lua/custom/plugins/minuet.lua:48`）。
- blink.cmp 中 minuet 源的声明：`init.lua:1001-1019`（`default` 源包含 `minuet` 在 `init.lua:1002`，provider 定义在 `init.lua:1009-1018`）。
- 如果未来仍想用 Copilot 的 `M-l/M-j/M-]/M-[` 等键，那些映射已经不存在，需要重新引入对应插件并重新配置；当前不要按旧文档使用。

### CodeCompanion 聊天

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<leader>ai` | 普通/可视 | 打开/关闭聊天窗口 | `lua/custom/plugins/codecompanion.lua:331` |
| `<leader>aa` | 普通/可视 | 打开动作菜单（提示词库） | `lua/custom/plugins/codecompanion.lua:333` |
| `<leader>ac` | 普通 | 新建聊天 | `lua/custom/plugins/codecompanion.lua:335` |
| `<leader>as` | 可视 | 把选中代码加入聊天 | `lua/custom/plugins/codecompanion.lua:337` |
| `<leader>ae` | 普通/可视 | 内联编辑（inline） | `lua/custom/plugins/codecompanion.lua:339` |

### 聊天窗口内快捷键

聊天窗口内的键位是 buffer-local，只在该聊天 buffer 中生效（`lua/custom/plugins/codecompanion.lua:231-248` 与 `lua/custom/plugins/codecompanion.lua:346-379`）。

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<CR>` / `<C-s>` | 普通（发送） | 发送消息 | `lua/custom/plugins/codecompanion.lua:233-235` |
| `<C-s>` | 插入（发送） | 发送消息 | `lua/custom/plugins/codecompanion.lua:233-235` |
| `Q` / `<C-w>` | 普通（关闭） | 关闭聊天窗口 | `lua/custom/plugins/codecompanion.lua:236-238` |
| `<C-w>` | 插入（关闭） | 关闭聊天窗口 | `lua/custom/plugins/codecompanion.lua:236-238` |
| `q` | 普通 | 取消当前请求（停止生成） | `lua/custom/plugins/codecompanion.lua:239-241` |
| `gx` | 普通 | 清空聊天记录 | `lua/custom/plugins/codecompanion.lua:242-244` |
| `ga` | 普通 | 切换 adapter/模型 | `lua/custom/plugins/codecompanion.lua:245-247` |
| `<C-j>` / `<C-k>` | 普通 | 跳到下一个/上一个 `Reasoning` / `Response` 标题（在聊天窗口内覆盖全局窗口切换） | `lua/custom/plugins/codecompanion.lua:346-379` |

> - 聊天窗口里 `zo`/`zc`/`za`/`zR`/`zM` 是 Vim 原生折叠键，用来展开/折叠 Reasoning（`lua/custom/plugins/codecompanion.lua:297-307` 的相关说明）。
> - CodeCompanion 插件自己还提供 `gf`（折叠代码块）、`[[`/`]]`（上/下一条消息）等默认键，本仓库未覆盖（`lua/custom/plugins/codecompanion.lua:306`、`lua/custom/plugins/codecompanion.lua:344-345`）。
> - 当前默认 adapter 是 `qorder`（`lua/custom/plugins/codecompanion.lua:228`），模型为 `deepseek-v4.1-flash-1017`（`lua/custom/plugins/codecompanion.lua:111`）。

---

## 文本对象与环绕

### mini.ai

`mini.ai` 在 `init.lua:504-511` 启用，`around_next = 'aa'`、`inside_next = 'ii'`（`init.lua:507-508`）。示例：

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `aa` / `ii` | 操作符等待/可视 | 下一个“外部”/“内部”文本对象（`vaa`、`yiiq` 等） | `init.lua:504-511` |
| `va)` / `yiiq` / `ci'` | 可视/操作符等待 | 环绕 `)`、内部引号、内部 `'` 等文本对象示例 | `init.lua:498-511`（示例注释在 `init.lua:500-503`） |

> mini.ai 还接管了 `a`/`i` 系列文本对象；默认映射细节由插件提供。

### mini.surround

`mini.surround` 在 `init.lua:518` 启用（示例注释在 `init.lua:513-517`）：

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `sa` | 可视/普通 | 添加环绕（如 `saiw)`、`sa?` 输入 `/*`/`*/`） | `init.lua:513-518` |
| `sd` | 普通 | 删除环绕（如 `sd'`） | `init.lua:513-518` |
| `sr` | 普通 | 替换环绕（如 `sr)'`） | `init.lua:513-518` |
| `sf` / `sF` / `sh` | 普通 | 查找右侧/左侧/高亮环绕（默认映射） | `init.lua:513-518` |

---

## 编辑与导航自定义

以下为 `lua/custom/keymaps.lua` 中容易漏记的自定义映射：

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `'` / `` ` `` | 普通/操作符等待 | 互换 `'` 和 `` ` `` 两个跳转标记键 | `lua/custom/keymaps.lua:5-8` |
| `x` / `X` / `s` / `S` / `C` | 普通/可视 | 删除/修改时不写入默认寄存器（使用黑洞寄存器 `"_`） | `lua/custom/keymaps.lua:164-173` |
| `Y` | 普通 | 复制到行尾（`y$`） | `lua/custom/keymaps.lua:180` |
| `<Tab>` | 普通/可视 | 跳到匹配的括号（`%`） | `lua/custom/keymaps.lua:183-184` |
| `>` / `<` | 普通 | 当前行缩进/反缩进（`>>` / `<<`） | `lua/custom/keymaps.lua:185`、`lua/custom/keymaps.lua:187` |
| `>` / `<` | 可视 | 缩进/反缩进并保持选区（`>gv` / `<gv`） | `lua/custom/keymaps.lua:186`、`lua/custom/keymaps.lua:188` |
| `<CR>` | 普通 | 在当前行下方新建空行并回到普通模式（`o<Esc>`） | `lua/custom/keymaps.lua:191` |
| `<C-CR>` / `<NL>` | 普通 | 在当前行上方新建空行并回到普通模式（`O<Esc>`） | `lua/custom/keymaps.lua:192-193` |
| `<C-CR>` / `<NL>` | 插入 | 在当前行上方新建一行并保持插入模式 | `lua/custom/keymaps.lua:194-195` |
| `<S-CR>` | 插入 | 在当前行下方新建一行并保持插入模式 | `lua/custom/keymaps.lua:196` |
| `<Leader>nn` | 普通 | 向下搜索当前默认寄存器（`"`）中的文本 | `lua/custom/keymaps.lua:220` |
| `<Leader>n<space>` | 普通 | 向下搜索系统剪贴板（`+`）中的文本 | `lua/custom/keymaps.lua:221` |
| `<Leader>NN` | 普通 | 向上搜索当前默认寄存器（`"`）中的文本 | `lua/custom/keymaps.lua:222` |
| `<Leader>N<space>` | 普通 | 向上搜索系统剪贴板（`+`）中的文本 | `lua/custom/keymaps.lua:223` |
| `p` | 可视 | 粘贴后恢复默认寄存器为 `0`（避免覆盖上一次复制） | `lua/custom/keymaps.lua:158` |

---

## 文件管理

### Yazi 文件管理器

Yazi 入口映射在 `lua/custom/plugins/yazi.lua:22-30`，Yazi 内部键位在 `lua/custom/plugins/yazi.lua:47-95` 配置。

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `\|` | 普通 | 在当前文件目录打开 Yazi | `lua/custom/plugins/yazi.lua:26` |
| `<leader>cw` | 普通 | 在工作目录（Neovim cwd）打开 Yazi | `lua/custom/plugins/yazi.lua:28` |
| `<C-Up>` | 普通 | 恢复/切换上次 Yazi 会话 | `lua/custom/plugins/yazi.lua:30` |
| `<C-e>` | Yazi 终端模式 | 在 Yazi 中跳转到当前文件所在目录 | `lua/custom/plugins/yazi.lua:74-77` |

Yazi 内部快捷键（配置于 `lua/custom/plugins/yazi.lua:51-64`）：

| 快捷键 | 说明 | 配置位置 |
|--------|------|----------|
| `?` | 显示帮助 | `lua/custom/plugins/yazi.lua:52` |
| `<A-v>` | 垂直分屏打开文件 | `lua/custom/plugins/yazi.lua:53` |
| `<A-x>` | 水平分屏打开文件 | `lua/custom/plugins/yazi.lua:54` |
| `o` | 新标签页打开文件（**不是 `<A-o>`**；旧配置 `<A-o>` 已注释） | `lua/custom/plugins/yazi.lua:55-56` |
| `<A-s>` | 目录中搜索 | `lua/custom/plugins/yazi.lua:57` |
| `<A-g>` | 目录中替换 | `lua/custom/plugins/yazi.lua:58` |
| `<Tab>` | 循环打开缓冲区 | `lua/custom/plugins/yazi.lua:59` |
| `<A-y>` | 复制所选文件的相对路径 | `lua/custom/plugins/yazi.lua:60` |
| `<A-q>` | 发送到快速修复列表 | `lua/custom/plugins/yazi.lua:61` |
| `<A-\>` | 更改工作目录 | `lua/custom/plugins/yazi.lua:62` |
| `<C-o>` | 打开并选择窗口 | `lua/custom/plugins/yazi.lua:63` |

> Yazi 的 `q` 退出是 Yazi 自身默认行为，本仓库没有重写（原来的 `<C-q>` 退出映射在 `lua/custom/plugins/yazi.lua:66-70` 被注释）。

### Neo-tree 文件浏览器

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `\` | 普通 | 打开/定位 Neo-tree：有文件时在磁盘根目录（如 `d:/`）打开并 reveal 当前文件；空缓冲区/终端缓冲区打开 `d:/`（Windows）或 `/opt` | `lua/kickstart/plugins/neo-tree.lua:11-25` |
| `o` / `l` / `<CR>` | Neo-tree 窗口 | 在**新标签页**打开当前文件 | `lua/kickstart/plugins/neo-tree.lua:59-61` |
| `h` | Neo-tree 窗口 | 导航到父目录 | `lua/kickstart/plugins/neo-tree.lua:62` |
| `<A-x>` | Neo-tree 窗口 | 清除过滤器 | `lua/kickstart/plugins/neo-tree.lua:57` |
| `f` | Neo-tree 窗口 | 模糊查找器 | `lua/kickstart/plugins/neo-tree.lua:64` |
| `/` | Neo-tree 窗口 | 被设为空，禁用默认的 `/` 过滤快捷键 | `lua/kickstart/plugins/neo-tree.lua:63` |
| `t` | Neo-tree 窗口 | 打开排序/帮助菜单（`show_help`，标题 `Order by`，前缀键 `o`） | `lua/kickstart/plugins/neo-tree.lua:66-70` |
| `\` | Neo-tree 窗口 | 关闭 Neo-tree 窗口 | `lua/kickstart/plugins/neo-tree.lua:56` |
| `<CR>` | Neo-tree 模糊查找器 | 关闭查找器并保留过滤器 | `lua/kickstart/plugins/neo-tree.lua:72-74` |

> Neo-tree 通过 `file_open_requested` 事件在打开文件后自动关闭（`lua/kickstart/plugins/neo-tree.lua:77-87`），窗口默认是浮窗（`lua/kickstart/plugins/neo-tree.lua:32-34`）。旧文档“打开当前文件或工作目录”不准确，实际用于文件时会从磁盘根目录 reveal。

---

## 其他工具

### EasyMotion 快速跳转

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<Leader>` | 普通/可视 | EasyMotion 前缀：**单按一次 `<Space>` 后再按 motion 键**（例如 `<Space>w`）；不是 `<Leader><Leader>` | `lua/custom/plugins/easymotion.lua:66` |
| `<Leader><Leader>` | 普通 | 查找现有缓冲区（Telescope），与 EasyMotion 无关 | `init.lua:609` |
| `<Leader>J` | 普通/可视 | 跳到行尾（向下，`easymotion-eol-j`） | `lua/custom/plugins/easymotion.lua:67` |
| `<Leader>K` | 普通/可视 | 跳到行尾（向上，`easymotion-eol-k`） | `lua/custom/plugins/easymotion.lua:68` |

### WhichKey 按键提示

- 普通模式和操作符等待模式保留自动触发。
- 可视/选择模式**不随模式切换自动触发**，避免进入可视模式后 which-key 阻塞等待并吞掉第一次 `<C-c>`；按下 `"`、`[`、`]`、`g`、`z`、`<C-w>` 时再按需弹出提示（`init.lua:413-425`）。

### ReplaceWithRegister

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<Leader>gr{motion}` | 普通 | 用**系统剪贴板寄存器 `+`** 的内容替换 motion 覆盖的文本（如 `<Leader>gr iw`、`<Leader>gr aw`） | `lua/custom/plugins/replace_with_register.lua:12-16` |
| `gr{motion}` | 普通 | 插件自身的默认映射，使用默认寄存器（不是 `+`）；与 LSP 冲突的细节见下 | 插件默认（`replace_with_register.lua` 仅改写了 `<Leader>gr`） |

> - LSP 缓冲区里 `grr` 被 buffer-local 映射为“查找引用”（`init.lua:625`）；非 LSP 缓冲区里 `grr` 仍是 ReplaceWithRegister 的整行替换。
> - 小写 `gri` 已在 `lua/custom/keymaps.lua:290` 删除，所以 `<Leader>gr iw` / `gb` 等 `gr+i`、`gr+a` 文本对象仍可正常用于替换；实现跳转请用 `grI`（`init.lua:631`）。

### Noice 消息管理

| 快捷键 | 模式 | 说明 | 配置位置 |
|--------|------|------|----------|
| `<S-Enter>` | 命令行 | 重定向当前命令行到 Noice 弹窗 | `lua/custom/plugins/noice.lua:99` |
| `<leader>snl` | 普通 | 显示最后一条消息 | `lua/custom/plugins/noice.lua:102` |
| `<leader>snh` | 普通 | 显示消息历史 | `lua/custom/plugins/noice.lua:103` |
| `<leader>sna` | 普通 | 显示所有消息 | `lua/custom/plugins/noice.lua:104` |
| `<leader>snd` | 普通 | 关闭所有消息 | `lua/custom/plugins/noice.lua:105` |
| `<leader>snt` | 普通 | 选择消息 | `lua/custom/plugins/noice.lua:106` |
| `<C-f>` / `<C-b>` | 普通/插入/选择 | 滚动 Noice/LSP 悬浮窗（回退原生），详见[滚动操作](#滚动操作) | `lua/custom/plugins/noice.lua:109-116` |

### Highlightedyank

| 功能 | 说明 | 配置位置 |
|------|------|----------|
| 复制高亮 | 复制文本时高亮显示 600ms，并使用反显样式 | `lua/custom/plugins/highlightedyank.lua:7`、`lua/custom/plugins/highlightedyank.lua:11` |

### Bufferline 标签页美化

快捷键统一见[标签页管理](#标签页管理)；UI 配置在 `lua/custom/plugins/bufferline.lua:138-267`。`<A-h/l>` 并没有绑定左右滚动，循环标签用 `<A-u>/<A-i>`。

---

## 命令

| 命令 | 说明 | 配置位置 |
|------|------|----------|
| `:PackUpdate` | 更新所有 vim.pack 插件 | `lua/custom/options.lua:127-129` |
| `:SmartTabClose` | 智能关闭标签页（已映射到 `<A-w>`；`<C-w>` 不走它） | `lua/custom/plugins/bufferline.lua:13-49` |
| `:Yazi` | 打开 Yazi 文件管理器（yazi.nvim 插件命令；本仓库映射为 `\|`、`<leader>cw`、`<C-Up>`） | `lua/custom/plugins/yazi.lua:26-30` |
| `:Neotree` | 打开 Neo-tree 文件浏览器（插件命令；本仓库映射为 `\`） | `lua/kickstart/plugins/neo-tree.lua:11-25` |

---

## 冲突与注意事项

1. **`<C-h>` 不能切左窗口**：`init.lua:232` 原本把 `<C-h>` 映射为左窗口，但 `lua/custom/keymaps.lua:16` 后来覆盖为“取消搜索高亮/SecureCRT backspace”。切左窗口请用 `<A-h>` 或 `<C-w>h`（`lua/custom/keymaps.lua:247`、`lua/custom/keymaps.lua:205`）。
2. **`<C-w>` 占用后原生子命令多数失效**：`<C-w>` 在普通模式是关闭窗口（`lua/custom/keymaps.lua:202`），因此原生的 `<C-w>v`、`<C-w>s`、`<C-w>q`、`<C-w>o` 等子命令会被遮蔽；只显式补回了文档用到的 `<C-w>h/j/k/l`（`lua/custom/keymaps.lua:205-208`）。单独按 `<C-w>` 要等 `timeoutlen=1500ms`（`lua/custom/options.lua:25`）才触发 `:close`；Neovim 最后一个窗口下 `:close` 会报 `E444`，不会退出。插入/命令行模式的 `<C-w>` 没有被映射，仍是原生删词。
3. **`<C-t>` 只在普通模式新建标签页**（`lua/custom/keymaps.lua:199`）；插入/可视/命令行的 `<C-t>` 仍保持原生缩进行为。旧文档写的“普通/插入/命令行”不正确。
4. **`<C-h>` 与 `<C-w>` 的旧描述已修正**：`<C-w>` 只是 `:close`，不是 `tabclose`：关闭当前窗口；当前标签页只剩这一个窗口时关闭该标签页；仅剩最后一个窗口时报 `E444`，不会退出 Neovim。只有 `<A-w>`/`:SmartTabClose` 会走保存/放弃/取消弹窗并 `q!`/`wq`（`bufferline.lua:13-49`）。
5. **LSP 的 `gd`/`grr`/`grI` 是 buffer-local**：仅在 `LspAttach` 的缓冲区生效（`init.lua:621`、`init.lua:625`、`init.lua:631`）。其中 `grr` 会覆盖 ReplaceWithRegister 的整行替换；普通模式 `gri`/`gra`/`grt` 被 `lua/custom/keymaps.lua:289-291` 删除，不能使用（可视模式 `gra` 仍是 Neovim 内置）。实现跳转请按大写 `grI`，避免破坏 `<Leader>gr iw` / `<Leader>gr aw`。
6. **`<Leader>gr` 用的是 `+`，不是默认寄存器**：`replace_with_register.lua:12-16` 的 RHS 是 `"+gr`；插件自带的 `gr`/`grr` 才使用默认寄存器。
7. **EasyMotion 前缀是单个 `<Leader>`（空格）**：`easymotion.lua:66` 映射的是 `<Leader>` 本身；`<Leader><Leader>` 被 Telescope `builtin.buffers` 占用（`init.lua:609`）。输入 `空格` 后接 `w` 等 motion 即可触发 EasyMotion。注意：因为 `<Leader>` 本身也是所有 `<Leader>xx` 映射的前缀，按空格后若接了一个没有对应映射的键，会等待 `timeoutlen=1500ms`（`lua/custom/options.lua:25`）后由 EasyMotion 接管；想彻底消除歧义可把第 66 行换成独占前缀（例如 `<Leader>m`），但要同步改文档。插入模式里的空格不会被当成 Leader。
8. **Yazi 新标签页是 `o`，不是 `<A-o>`**：`yazi.lua:55-56` 中 `<A-o>` 被注释，`o` 被赋给 `open_file_in_tab`。
9. **Noice 的 `<C-f>`/`<C-b>` 没有命令行模式**：只映射了 `n`、`i`、`s`（`noice.lua:115-116`），旧文档的“命令行”应删去。
10. **Copilot 相关键位已过时**：当前是 blink.cmp + minuet-ai；`<M-l>`、`<M-j>`、`<M-]>`、`<M-[>`、`<C-]>` 没有配置。当前补全键见[补全与 AI 辅助](#补全与-ai-辅助)。
11. **`<leader>q` 打开的是位置列表（location list）**，不是 quickfix（`init.lua:212` 使用 `vim.diagnostic.setloclist`）。
12. **系统剪贴板没有通过 `vim.o.clipboard` 自动同步**：相关选项和 `setup_clipboard()` 都被注释；快捷键显式使用 `+` 寄存器（详见[剪贴板操作](#剪贴板操作)）。
13. **`<C-Insert>` 可视复制、`<S-Insert>` 插入/命令行粘贴已补齐为全局映射**（`lua/custom/keymaps.lua:34`、`lua/custom/keymaps.lua:42-43`）；旧版只在 Neovide 分支里配 `<S-Insert>`，现在普通终端也生效。
14. **`<A-...>` 在终端中可能以 `<M-...>` 形式出现**：例如 `<A-S-v>` 在运行时按键表里显示为 `<M-V>`；这是终端按键编码差异，不是两套映射。
15. **`<C-s>` 在插入模式覆盖了 Neovim 0.13 的 LSP 签名帮助默认键 `i_CTRL-S`**：当前插入模式 `<C-s>` 保存文件（`lua/custom/keymaps.lua:105`），需要 LSP signature help 时可用 blink.cmp 默认的 `<C-k>`（`init.lua:973` 的 `default` preset）或另设键位。
16. **`gra` / `grt` 的 code action、type definition 目前没有普通模式替代键**：它们被 `lua/custom/keymaps.lua:289-291` 删除以保留 `gr` 文本对象；如需要可在 LspAttach 中用不冲突的键另行添加，并同步本文件。
17. **可视模式第一次 `<C-c>` 曾被 which-key 吞掉**：which-key 默认在进入可视模式后立即阻塞等待下一个按键，第一次 `<C-c>` 只关闭提示，复制要按第二次才成功。`init.lua:413-425` 将自动触发限制为普通/操作符等待模式（`mode = 'no'`），可视/选择模式改为按需触发；不要恢复为 `mode = 'nxso'`。

---

## 附加信息

### 系统剪贴板配置

- `vim.o.clipboard` **未开启**：`init.lua:125` 与 `lua/custom/options.lua:55` 均为注释。
- 所有显式剪贴板操作使用 `+` 寄存器（`"+y`、`"+p` 等），由 Neovim 在 Windows 上调用系统剪贴板提供者完成。
- WSL 的 `win32yank.exe` / `clip.exe` 适配函数 `setup_clipboard()` 存在于 `lua/custom/keymaps.lua:341-371`，但 **`setup_clipboard()` 调用被注释（`lua/custom/keymaps.lua:371`），当前未启用**。

### 文件编码

- 默认文件编码：UTF-8（`lua/custom/options.lua:43`）
- 尝试编码列表：UTF-8、GB18030、GBK、GB2312、CP936、UCS-BOM（`ucs-bom`）、EUC-JP（`lua/custom/options.lua:44`；本次核对修正了原源码里 `usc-bom` 的拼写）

### 自动命令

| 事件/功能 | 说明 | 配置位置 |
|-----------|------|----------|
| `TextYankPost` | 复制时高亮文本 | `init.lua:249-253` |
| `BufReadPost` | 打开文件时恢复上次光标位置 | `lua/custom/options.lua:83-86` |
| `VimLeave` | 退出时清空窗口标题 | `lua/custom/options.lua:68-70` |
| `FileType` | 新建行时不自动添加注释符号（移除 `formatoptions` 的 `r`、`o`） | `lua/custom/options.lua:97-100` |
| `LspAttach` | 注册 LSP 跳转/符号/重命名/声明/Inlay Hints 映射 | `init.lua:613-646`、`init.lua:714-776` |
| `CursorHold`/`CursorHoldI`、`CursorMoved`/`CursorMovedI`、`LspDetach` | LSP 引用高亮与清理 | `init.lua:747-765` |
| `FileType` | Treesitter 语法高亮、缩进等附加 | `init.lua:1080-1100` |
| `PackChanged` | 插件安装/更新时运行构建（fzf-native、LuaSnip、nvim-treesitter） | `init.lua:299-321` |
| `UIEnter` | 延迟初始化 Yazi 配置 | `lua/custom/plugins/yazi.lua:47-95` |
| `User` (`CodeCompanionChatCreated`) | 给聊天 buffer 加 `<C-j>`/`<C-k>` 标题跳转 | `lua/custom/plugins/codecompanion.lua:346-379` |
| `User` (`EasyMotionPromptBegin/End`) | EasyMotion 期间临时关闭诊断 | `lua/custom/plugins/easymotion.lua:43-60` |
| `FocusGained`/`BufEnter`/`CursorHold`/`CursorHoldI` | 检查外部文件修改并重载 | `lua/custom/options.lua:105-124` |
| `FileChangedShellPost` | 文件从磁盘重新加载后提示 `File reloaded from disk` | `lua/custom/options.lua:119-124` |
| `InsertEnter`/`InsertLeave`、`CmdlineEnter`/`CmdlineLeave` | Neovide 下自动切换输入法（IME）状态 | `lua/custom/options.lua:146-157` |

> 上表只列主要自动命令，不是全部；Neovide 光标特效等在 `lua/custom/options.lua:132-178`。

### 模式说明

| 模式代码 | 说明 |
|----------|------|
| `n` | 普通模式 (Normal) |
| `v` | 可视模式 (Visual，含 x 字符可视) |
| `x` | 可视模式（Visual，未含 Select） |
| `s` | 选择模式 (Select) |
| `i` | 插入模式 (Insert) |
| `t` | 终端模式 (Terminal) |
| `c` | 命令行模式 (Command) |
| `o` | 操作符等待模式 (Operator-pending) |
| `''` | `vim.keymap.set` 的多模式简写：普通/可视/选择/操作符等待（`n`/`v`/`x`/`s`/`o`），**不含**插入 `i` 和命令行 `c`；所以需要 `i`/`c` 的映射都在代码里单独写了 |

> 本文件表格里的“可视”包括字符/行/块可视；写“选择”时才指 Select 模式。

### 常用符号说明

| 符号 | 说明 |
|------|------|
| `<Space>` | 空格键（Leader 键） |
| `<CR>` | 回车键 |
| `<Esc>` | 退出键 |
| `<C-...>` | Control + ... |
| `<A-...>` / `<M-...>` | Alt + ...（终端里常显示为 `<M-...>`） |
| `<leader>` | 用户定义的前缀键（当前为空格 `Space`） |
| `<Plug>` | 插件定义的映射 |

---

## 快捷键前缀说明

当前配置使用 `<Space>` 作为 Leader 键（`init.lua:98`、`lua/custom/keymaps.lua:1`）：

```
<Space> + [key] = [功能]
```

例如：

- `<Space> + c` + `f` = 复制文件名（`<leader>cf`）
- `<Space> + c` + `c` = 复制文件路径（`<leader>cc`）
- `<Space> + s` + `f` = 查找文件（`<leader>sf`）
- `<Space> + J` / `<Space> + K` = EasyMotion 行尾跳转（注意是单个空格前缀）
- `<Space> + Space` = 查找现有缓冲区（Telescope）；不是 EasyMotion

---

*本文档由人工按配置代码逐项核对，日期见顶部；如果修改了快捷键，请同步更新对应表格和行号。*
