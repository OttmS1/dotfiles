local colors = {
    normal_fg    = "{{nvim.status.normal.fg}}",
    normal_bg    = "{{nvim.status.normal.bg}}",
    secondary_fg = "{{nvim.status.secondary.fg}}",
    secondary_bg = "{{nvim.status.secondary.bg}}",
    middle_fg    = "{{nvim.status.middle.fg}}",
    middle_bg    = "{{nvim.status.middle.bg}}",
    insert_bg    = "{{nvim.status.insert.bg}}",
    replace_bg   = "{{nvim.status.replace.bg}}",
    visual_bg    = "{{nvim.status.visual.bg}}",
    inactive_fg  = "{{nvim.status.inactive.fg}}",
    inactive_bg  = "{{nvim.status.inactive.bg}}",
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
