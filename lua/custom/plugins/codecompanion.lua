-- CodeCompanion.nvim - AI 编程助手
-- 文档: https://codecompanion.olimorris.dev
-- 当前默认使用 qorder 的 OpenAI 兼容接口（模型 deepseek-v4.1-flash-1017）
--
-- 快捷键速查：
--   <leader>ai  打开/关闭聊天窗口 (toggle)
--   <leader>aa  打开动作菜单（内置提示词库）
--   <leader>ac  新建聊天
--   <leader>as  把选中代码加入聊天（visual 模式）
--   <leader>ae  内联编辑（inline，在当前光标位置直接修改代码）
--
-- 聊天窗口内快捷键（buffer-local；其中 Q/<C-w> 也由本文件配置）：
--   <CR> 或 <C-s>   发送消息（普通模式；插入模式用 <C-s>）
--   Q 或 <C-w>      关闭聊天窗口
--   q               取消当前请求
--   gx              清空聊天记录
--   ga              切换 adapter/模型
--   <C-j> / <C-k>   跳到下一个/上一个 Reasoning / Response 标题（本文件下方自定义）

vim.pack.add { 
	'https://github.com/olimorris/codecompanion.nvim',
	'https://github.com/nvim-lua/plenary.nvim',
	'https://github.com/nvim-treesitter/nvim-treesitter',
	'https://github.com/MeanderingProgrammer/render-markdown.nvim',
}

-- 1. 加载依赖配置 (render-markdown)
require("render-markdown").setup({
    -- 让聊天窗口（codecompanion）里的 Markdown 也按渲染模式显示。
    -- 注意这里必须是 file_types；lazy.nvim 示例里的 ft 是插件懒加载用的键，不是本插件的配置项。
    file_types = { "markdown", "codecompanion", "codecompanion_chat_input" },
    -- 保留 Markdown 转义符，避免 `\.` 在视图模式的非光标行被显示成 `.`。
    patterns = {
        markdown_inline = {
            disable = true,
            directives = { { id = 6, name = "conceal" } },
        },
    },
    on = {
        attach = function()
            -- markdown_inline 是注入语言，需要在渲染器附加后单独应用上述规则。
            require("render-markdown.core.ts").disable("markdown_inline")
        end,
    },
})

require("codecompanion").setup({
	-- ── Adapter 配置 ──────────────────────────────────────────────────
	-- 当前默认使用 qorder（OpenAI 兼容接口，QORDER_API_KEY），不依赖 Copilot；下面的 copilot adapter 仅保留备用
	adapters = {
		http = {
			copilot = function()
				return require("codecompanion.adapters").extend("copilot", {
					schema = {
						model = {
							-- 可选模型（在聊天窗口内按 ga 切换）：
							--   gpt-4o, gpt-4.1, claude-sonnet-4-5, gemini-2.0-flash-001
							-- default = 'gpt-4o',
						},
					},
				})
			end,
			zhipuai = function()
				local api_key2 = os.getenv("ZHIPU_API_KEY")
				return require("codecompanion.adapters").extend("openai", {
					url = "https://open.bigmodel.cn/api/paas/v4/chat/completions",
					-- env = { api_key = 'a7225fffe5f54c079e2d51d792d7dcc6.WDJKjddsL6xIeTB6' },
					env = { api_key = api_key2 },
					-- env = { api_key = 'env:ZHIPU_API_KEY' },
					-- env = { api_key = 'vim.env.ZHIPU_API_KEY' },
					-- 覆盖参数
					schema = {
						model = {
							default = "glm-4.7-flash", -- 智谱最新的旗舰模型
							-- choices = { 'glm-4', 'glm-4-flash', 'glm-3-turbo' },
						},
						temperature = {
							default = 0.7,
						},
					},
				})
			end,
			aliyun = function()
				local api_key2 = os.getenv("ALIYUN_API_KEY")
				return require("codecompanion.adapters").extend("openai_compatible", {
					name = "aliyun",
					env = {
						url = "https://dashscope.aliyuncs.com/compatible-mode",
						api_key = api_key2,
					},
					-- 覆盖参数
					schema = {
						model = {
							default = "qwen3.6-flash-2026-04-16",
						},
					},
				})
			end,
			qorder = function()
				local api_key2 = os.getenv("QORDER_API_KEY")
				local openai_compatible = require("codecompanion.adapters.http.openai_compatible")
				return require("codecompanion.adapters").extend("openai_compatible", {
					name = "qorder",
					env = {
						url = "http://wg.cxcommon.com/qoder-0",
						api_key = api_key2,
					},
					-- 覆盖参数
					schema = {
						model = {
							default = "deepseek-v4.1-flash-1017",
							-- 该端点不支持 GET /v1/models（无法动态查询模型列表），
							-- 必须用静态列表覆盖 openai_compatible 的 choices。
							-- 否则 CodeCompanion 在渲染/校验聊天设置时会请求
							-- http://wg.cxcommon.com/qoder-0/v1/models，并报
							-- "Could not parse the response from ..."。
							-- 需要更多模型时，把模型 id 继续加到这个列表即可。
							-- meta.context_window 决定 CodeCompanion 的上下文管理/压缩阈值，
							-- 这里按 deepseek-v4.1 的 1M 上下文设置。
							choices = {
								["deepseek-v4.1-flash-1017"] = {
									formatted_name = "DeepSeek V4.1 Flash",
									meta = { context_window = 1000000 },
								},
							},
						},
						-- openai_compatible 的 schema 默认只有 model，采样参数必须显式声明
						-- 才会进入请求体（字段名 top_p，即 topP）。
						temperature = {
							order = 2,
							mapping = "parameters",
							type = "number",
							optional = true,
							default = 1.0,
							desc = "采样温度，取值 0~2。",
							validate = function(n)
								return n >= 0 and n <= 2, "Must be between 0 and 2"
							end,
						},
						-- 单次回复的最大输出 token 数，即请求体里的 max_tokens。
						max_tokens = {
							order = 4,
							mapping = "parameters",
							type = "integer",
							optional = true,
							default = 262144,
							desc = "单次回复允许生成的最大 token 数。",
							validate = function(n)
								return n > 0, "Must be greater than 0"
							end,
						},
						top_p = {
							order = 3,
							mapping = "parameters",
							type = "number",
							optional = true,
							default = 1.0,
							desc = "核采样阈值，取值 0~1。",
							validate = function(n)
								return n >= 0 and n <= 1, "Must be between 0 and 1"
							end,
						},
					},
					-- openai_compatible 基类用的是「扁平」handlers（setup/chat_output/...）。
					-- 这里保持扁平写法，不要混入 lifecycle/request/response 分组：
					-- 一旦出现分组，uses_new_handlers() 会变为 true，基类的扁平 handlers 将全部失效。
					handlers = {
						-- 把 SSE delta 里的 reasoning_content 映射成 CodeCompanion 的
						-- reasoning 消息；配合 display.chat.show_reasoning 即可在聊天窗口
						-- 实时回显思维链（DeepSeek 的格式是 delta.reasoning_content）。
						parse_message_meta = function(self, data)
							local reasoning_content = data.extra and data.extra.reasoning_content
							if reasoning_content then
								data.output.reasoning = { content = reasoning_content }
								-- 纯思考分片没有正文，置空以免产生多余的空消息
								if data.output.content == "" then
									data.output.content = nil
								end
							end
							return data
						end,

						-- 下一轮请求把历史 assistant 消息的 reasoning 转成 DeepSeek 的
						-- reasoning_content 字段；openai_legacy 默认会原样保留
						-- `reasoning = {...}`，该端点并不认识这个字段。
						form_messages = function(self, messages)
							local body = openai_compatible.handlers.form_messages(self, messages)
							for _, message in ipairs(body.messages or {}) do
								if message.reasoning then
									local reasoning = message.reasoning
									message.reasoning_content = type(reasoning) == "table" and reasoning.content or reasoning
									message.reasoning = nil
								end
							end
							return body
						end,
					},
				})
			end,
		},
		acp = {
			-- 使用 Gemini_cli
			gemini_cli = function()
				return require("codecompanion.adapters").extend("gemini_cli", {
					defaults = {
						auth_method = "oauth-personal", -- "oauth-personal"|"gemini-api-key"|"vertex-ai"
					},
					-- 增加这一段来强制检查命令路径, 试了 gemini 和 gemini-cli 都可以没影响; 可能有时候打开gemini时比较慢，会报 response timeout
					-- cmd = 'gemini-cli',
					cmd = "gemini",
					-- env = {
					--   GEMINI_API_KEY = 'cmd:op read op://personal/Gemini_API/credential --no-newline',
					-- },
					-- 添加超时时间
					env = {
						GEMINI_TIMEOUT = 120000, -- 120秒超时
					},
				})
			end,
		},
	},

	-- ── 策略：指定各场景使用哪个 adapter ────────────────────────────
	strategies = {
		chat = {
			-- adapter = 'copilot',
			-- adapter = 'zhipuai',
			adapter = "qorder",
			mode = "edit",

			-- 聊天窗口的键位映射（窗口内生效）
			keymaps = {
				send = {
					modes = { n = { "<CR>", "<C-s>" }, i = "<C-s>" },
				},
				close = {
					modes = { n = { "Q", "<C-w>" }, i = "<C-w>" },
				},
				stop = {
					modes = { n = "q" },
				},
				clear = {
					modes = { n = "gx" },
				},
				change_adapter = {
					modes = { n = "ga" },
				},
			},
		},
		inline = {
			-- adapter = 'copilot',
			-- adapter = 'zhipuai',
			adapter = "qorder",
		},
		agent = {
			-- adapter = 'copilot',
			-- adapter = 'zhipuai',
			adapter = "qorder",
		},
	},

	-- 下边是使用claude在侧边打开，和上边的配置冲突，只能两选一
	-- interactions = {
	--    cli = {
	--      agent = "claude",
	--      agents = {
	--        claude = {
	--          cmd = "claude",
	--          args = {},
	--          description = "Claude Code CLI",
	--          provider = "terminal",
	--        },
	--      },
	--    },
	--  },

	-- ── 全局选项 ────────────────────────────────────────────────────
	opts = {
		-- AI 默认用中文回答
		language = "Chinese",
		-- 日志级别（调试时可改为 'DEBUG'）
		log_level = "ERROR",
		-- 在状态栏显示进度（需要 mini.statusline 或 lualine）
		send_code = true,
	},

	-- ── 界面外观 ────────────────────────────────────────────────────
	display = {
		chat = {
			-- 聊天窗口显示在右侧
			window = {
				layout = "vertical", -- 'vertical' | 'horizontal' | 'float' | 'buffer'
				width = 0.35, -- 占屏幕宽度的 35%
			},
			-- 显示代码引用（把文件/代码加入上下文时显示）
			show_references = true,
			-- 会话过程中回显模型的思维链（reasoning_content）
			show_reasoning = true,
			-- 思维链是否折叠显示；false 表示直接展开、边生成边可读。
			-- 折叠用的是普通 Vim 折叠，展开/收起直接用 Vim 原生键：
			--   zo / zc  展开 / 收起光标下的 Reasoning 折叠
			--   za       切换光标下的折叠（开着就收、收着就开）
			--   zR / zM  展开 / 收起全部折叠
			-- 用 <C-j> / <C-k> 跳到已折叠的 Reasoning 标题时只会看到折叠行，
			-- 按 zo（或 za）即可展开。
			-- 另外聊天 buffer 里 CodeCompanion 内置了 gf：折叠所有代码块。
			fold_reasoning = false,
			-- 每次回复后显示 token 统计
			show_token_count = true,
			-- 显示标题
			show_header_separator = false,
		},
		action_palette = {
			-- 动作菜单使用 telescope（已安装）
			provider = "telescope",
		},
		inline = {
			-- 内联差异的显示方式：'vertical' | 'horizontal' | 'buffer'
			diff = {
				enabled = true,
				layout = "vertical",
			},
		},
	},
})

-- ── 快捷键映射 ──────────────────────────────────────────────────────
local map = vim.keymap.set

-- 打开/关闭聊天窗口
map({ "n", "v" }, "<leader>ai", "<cmd>CodeCompanionChat Toggle<CR>", { desc = "AI: Toggle Chat" })
-- 打开动作菜单（提示词库、快速操作）
map({ "n", "v" }, "<leader>aa", "<cmd>CodeCompanionActions<CR>", { desc = "AI: Actions" })
-- 新建一个聊天
map("n", "<leader>ac", "<cmd>CodeCompanionChat<CR>", { desc = "AI: New Chat" })
-- 把选中内容添加到聊天窗口（Visual 模式）
map("v", "<leader>as", "<cmd>CodeCompanionChat Add<CR>", { desc = "AI: Add to Chat" })
-- 内联编辑：直接在光标位置让 AI 修改代码
map({ "n", "v" }, "<leader>ae", "<cmd>CodeCompanion<CR>", { desc = "AI: Inline Edit" })

-- 聊天缓冲区里用 <C-j> / <C-k> 在 Reasoning / Response 小节之间跳转。
-- 不用 ]] / [[：它们和 Vim 的 [] / ][ 等前缀 motion 冲突，容易误触，
-- 而且需要连续按键、还会被 which-key 拦截。
-- CodeCompanion 内置的 ]] / [[（上/下一条消息）这里不覆盖，保持原样。
-- 跳到已折叠的 Reasoning 标题时只会停在折叠行，按 zo / za 展开（见上方 fold_reasoning 注释）。
vim.api.nvim_create_autocmd("User", {
	pattern = "CodeCompanionChatCreated",
	callback = function(args)
		local bufnr = args.data.bufnr
		local heading = [[\v^\s*###\s+(Reasoning|Response)\s*$]]
		local function at_heading()
			return vim.fn.match(vim.fn.getline("."), heading) >= 0
		end
		local function jump(back)
			return function()
				for _ = 1, vim.v.count1 do
					-- 光标已经在标题行时先挪一行，否则会停在原地
					if at_heading() then
						vim.cmd(back and "normal! k" or "normal! j")
					end
					if vim.fn.search(heading, back and "bW" or "W") == 0 then
						return
					end
				end
				pcall(vim.cmd, "normal! zz")
			end
		end
		map("n", "<C-j>", jump(false), {
			buffer = bufnr,
			silent = true,
			desc = "AI: 下一个 Reasoning / Response",
		})
		map("n", "<C-k>", jump(true), {
			buffer = bufnr,
			silent = true,
			desc = "AI: 上一个 Reasoning / Response",
		})
	end,
})
