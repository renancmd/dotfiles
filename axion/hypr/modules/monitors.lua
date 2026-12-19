hl.monitor({
	output   = "DP-2",
	mode     = "2560x1440@255",
	position = "3840x0",
	scale    = 1,
})

hl.monitor({
	output   = "HDMI-A-2",
	mode     = "1920x1080@75",
	position = "1920x0",
	scale    = 1,
})

-- Fallback
hl.monitor({
	output   = "",
	mode     = "preferred",
	position = "auto",
	scale    = "auto",
})
