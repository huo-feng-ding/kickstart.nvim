-- =====================================================================
-- minuet-ai.nvim - AI 代码补全（平替 copilot.lua / blink-copilot）
-- 文档: https://github.com/milanglacier/minuet-ai.nvim
--
-- 说明：
--   * 作为 blink.cmp 的补全源使用，补全菜单与按键仍由 blink.cmp 统一管理，
--     所以 init.lua 里定制的 <Tab>/<CR>/<A-/> 等快捷键完全不变。
--   * 模型通过 qoder 的 OpenAI 兼容接口单独配置，不依赖 CodeCompanion。
-- =====================================================================

vim.pack.add { 'https://github.com/milanglacier/minuet-ai.nvim' }

require('minuet').setup {
	provider = 'openai_compatible',
	-- 如果有异常，可以加这个调试
	-- notify = 'debug',

	-- 单位是秒；需要与 blink.cmp 源里的 timeout_ms 保持一致
	request_timeout = 15,
	throttle = 1000, -- 两次请求的最小间隔（毫秒）
	debounce = 400, -- 停止输入后再发起请求的等待时间（毫秒）
	-- 光标前后参与补全的上下文上限。注意 minuet 的单位是“字符”（默认 16000，
	-- 约等于 4000 token），这里给到 1M 字符，对齐 deepseek-v4.1 的 1M 上下文。
	context_window = 1000000,
	context_ratio = 0.75,
	provider_options = {
		openai_compatible = {
			-- 这里传环境变量名，不要传具体的 key 值
			api_key = 'QORDER_API_KEY',
			end_point = 'http://wg.cxcommon.com/qoder-0/v1/chat/completions',
			model = 'deepseek-v4.1-flash-1017',
			-- name 会显示为补全项的 kind，同时也用于 blink 的图标映射
			name = 'Qorder',
			stream = false,
			optional = {
				max_tokens = 128,
				-- OpenAI 兼容采样参数（字段名是 top_p，即 topP）
				temperature = 1.0,
				top_p = 1.0,
				-- deepseek-v4.1 默认会输出 reasoning_content，补全场景会明显变慢；
				-- 实测该 qoder 端点支持 reasoning_effort=none 关闭思考（也可用
				-- thinking={type='disabled'}）。
				reasoning_effort = 'none',
			},
		},
	},
	-- 由 blink.cmp 负责展示与按键；此项只控制是否参与自动补全
	blink = { enable_auto_complete = true },
}
