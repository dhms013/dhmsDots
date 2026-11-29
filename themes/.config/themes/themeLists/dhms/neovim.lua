return {
	{
		"bjarneo/aether.nvim",
		name = "aether",
		priority = 1000,
		opts = {
			colors = {
				-- Monotone shades (base00-base07)
				base00 = "#090A08", -- Default background
				base01 = "#121A12", -- Lighter background (status bars)
				base02 = "#02160C", -- Selection background
				base03 = "#008000", -- Comments, invisibles
				base04 = "#2E7D4A", -- Dark foreground
				base05 = "#59CF77", -- Default foreground
				base06 = "#79D891", -- Light foreground
				base07 = "#669900", -- Light background

				-- Accent colors (base08-base0F)
				base08 = "#59CF77", -- Variables, errors, red
				base09 = "#59CF77", -- Integers, constants, orange
				base0A = "#59CF77", -- Classes, types, yellow
				base0B = "#39C65D", -- Strings, green
				base0C = "#52D374", -- Support, regex, cyan
				base0D = "#2E7D4A", -- Functions, keywords, blue
				base0E = "#4DB866", -- Keywords, storage, magenta
				base0F = "#FFB000", -- Deprecated, brown/yellow
			},
			on_colors = function(colors)
				colors.blue = colors.base09
				colors.purple = colors.base08
				colors.yellow = colors.base0F
				colors.green1 = colors.base0F
				colors.warning = colors.base08
				colors.info = colors.base0C
				colors.hint = colors.base0E
				colors.terminal_black = "#2A1F00"
				colors.fg_gutter = "#805500"
				colors.bg_visual = "#004C4C"
				colors.cursorline_bg = colors.base01
			end,
		},
		config = function(_, opts)
			require("aether").setup(opts)
			vim.cmd.colorscheme("aether")
			require("aether.hotreload").setup()
		end,
	},
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "aether",
		},
	},
}
