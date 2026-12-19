return {
	{
		"saghen/blink.cmp",
		dependencies = "rafamadriz/friendly-snippets",

		version = "1.*",

		opts = {
			keymap = { preset = "default", ["<CR>"] = { "select_and_accept", "fallback" } },

			cmdline = {
			  enabled = false
			},

			appearance = {
				nerd_font_variant = "mono",
			},

			signature = { enabled = true },
		},
	},
}
