-- CodeCompanion.nvim - AI 编程助手
-- 文档: https://codecompanion.olimorris.dev
-- 使用 GitHub Copilot 作为 AI 后端（复用已有的 copilot.lua 认证）
--
-- 快捷键速查：
--   <leader>ai  打开/关闭聊天窗口 (toggle)
--   <leader>aa  打开动作菜单（内置提示词库）
--   <leader>ac  新建聊天
--   <leader>as  把选中代码加入聊天（visual 模式）
--   <leader>ae  内联编辑（inline，在当前光标位置直接修改代码）
--
-- 聊天窗口内快捷键（内置）：
--   <CR> 或 <C-s>   发送消息
--   q               取消当前请求
--   gx              清空聊天记录
--   ga              切换 adapter/模型

vim.pack.add { 
	'https://github.com/olimorris/codecompanion.nvim',
	'https://github.com/nvim-lua/plenary.nvim',
	'https://github.com/nvim-treesitter/nvim-treesitter',
	'https://github.com/MeanderingProgrammer/render-markdown.nvim',
}

-- 1. 加载依赖配置 (render-markdown)
require("render-markdown").setup({
    ft = { "markdown", "codecompanion" },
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
	-- 使用 GitHub Copilot，不需要额外的 API Key（复用 copilot.lua 的认证）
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

-- ── fidget.nvim 状态提示（已安装 fidget，自动生效）────────────────
local ok_fidget, fidget = pcall(require, "fidget")
if ok_fidget then
	local spinner_handle = nil
	vim.api.nvim_create_autocmd("User", {
		pattern = "CodeCompanionRequest*",
		group = vim.api.nvim_create_augroup("codecompanion_fidget", { clear = true }),
		callback = function(event)
			if event.match == "CodeCompanionRequestStarted" then
				spinner_handle = fidget.notify("AI thinking...", vim.log.levels.INFO, {
					annote = "CodeCompanion",
					ttl = 60,
				})
			elseif event.match == "CodeCompanionRequestFinished" then
				if spinner_handle then
					fidget.notify(nil, nil, { handle = spinner_handle })
					spinner_handle = nil
				end
			end
		end,
	})
end
