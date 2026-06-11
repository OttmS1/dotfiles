local colors = {
    normal_fg    = "{{LIGHTLINE_NORMAL_FG}}",
    normal_bg    = "{{LIGHTLINE_NORMAL_BG}}",
    secondary_fg = "{{LIGHTLINE_SECONDARY_FG}}",
    secondary_bg = "{{LIGHTLINE_SECONDARY_BG}}",
    middle_fg    = "{{LIGHTLINE_MIDDLE_FG}}",
    middle_bg    = "{{LIGHTLINE_MIDDLE_BG}}",
    insert_bg    = "{{LIGHTLINE_INSERT_BG}}",
    replace_bg   = "{{LIGHTLINE_REPLACE_BG}}",
    visual_bg    = "{{LIGHTLINE_VISUAL_BG}}",
    inactive_fg  = "{{LIGHTLINE_INACTIVE_FG}}",
    inactive_bg  = "{{LIGHTLINE_INACTIVE_BG}}",
  }

  return {
    normal = {
      a = { fg = colors.normal_fg,    bg = colors.normal_bg,    gui = "bold" },
      b = { fg = colors.secondary_fg, bg = colors.secondary_bg },
      c = { fg = colors.middle_fg,    bg = colors.middle_bg },
    },
    insert = {
      a = { fg = colors.normal_fg, bg = colors.insert_bg, gui = "bold" },
      b = { fg = colors.secondary_fg, bg = colors.secondary_bg },
      c = { fg = colors.middle_fg,    bg = colors.middle_bg },
    },
    visual = {
      a = { fg = colors.normal_fg, bg = colors.visual_bg, gui = "bold" },
      b = { fg = colors.secondary_fg, bg = colors.secondary_bg },
      c = { fg = colors.middle_fg,    bg = colors.middle_bg },
    },
    replace = {
      a = { fg = colors.normal_fg, bg = colors.replace_bg, gui = "bold" },
      b = { fg = colors.secondary_fg, bg = colors.secondary_bg },
      c = { fg = colors.middle_fg,    bg = colors.middle_bg },
    },
    inactive = {
      a = { fg = colors.inactive_fg, bg = colors.inactive_bg },
      b = { fg = colors.inactive_fg, bg = colors.inactive_bg },
      c = { fg = colors.inactive_fg, bg = colors.inactive_bg },
    },
  }
