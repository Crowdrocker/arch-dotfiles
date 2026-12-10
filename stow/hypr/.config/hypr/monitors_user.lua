-- Pinned dual 1080p@60 layout (DP-1 left 4K panel run at 1080p, DP-2 right 1080p panel)
-- ryoku-monitor autoscale explicitly skips any output named with `output = "..."` here.
hl.monitor({ output = "DP-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "DP-2", mode = "1920x1080@60", position = "1920x0", scale = 1 })
