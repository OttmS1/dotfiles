vim.cmd("highlight clear")
  vim.g.colors_name = "themeux"

  local h = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  local c = {
    bg       = "{{ALACRITTY_BG}}",
    fg       = "{{ALACRITTY_FG}}",
    cyan     = "{{ACCENT_COLOR}}",
    green    = "{{ALACRITTY_NORMAL_GREEN}}",
    red      = "{{ALACRITTY_NORMAL_RED}}",
    yellow   = "{{ALACRITTY_NORMAL_YELLOW}}",
    purple   = "{{BTOP_PURPLE}}",
    string   = "{{STRING_COLOR}}",
    comment  = "{{LIGHTLINE_INACTIVE_FG}}",
    sel_bg   = "{{FOCUS_BG_COLOR}}",
    line_bg  = "{{LIGHTLINE_MIDDLE_BG}}",
  }

  -- Editor
  h("Normal",       { fg = c.fg,      bg = c.bg })
  h("NormalFloat",  { fg = c.fg,      bg = c.line_bg })
  h("LineNr",       { fg = c.comment })
  h("CursorLine",   { bg = c.line_bg })
  h("CursorLineNr", { fg = c.cyan,    bold = true })
  h("Visual",       { bg = c.sel_bg })
  h("Search",       { fg = c.bg,      bg = c.yellow })
  h("IncSearch",    { fg = c.bg,      bg = c.cyan })
  h("MatchParen",   { fg = c.cyan,    bold = true })
  h("StatusLine",   { fg = c.fg,      bg = c.line_bg })
  h("VertSplit",    { fg = c.comment })
  h("SignColumn",   { bg = c.bg })

  -- Syntax
  h("Comment",      { fg = c.comment, italic = true })
  h("Keyword",      { fg = c.purple,  bold = true })
  h("Function",     { fg = c.cyan })
  h("String",       { fg = c.string })
  h("Number",       { fg = c.yellow })
  h("Boolean",      { fg = c.yellow })
  h("Type",         { fg = c.green })
  h("Identifier",   { fg = c.fg })
  h("Operator",     { fg = c.cyan })
  h("Constant",     { fg = c.yellow })
  h("PreProc",      { fg = c.purple })
  h("Special",      { fg = c.cyan })

  -- Diagnostics
  h("DiagnosticError", { fg = c.red })
  h("DiagnosticWarn",  { fg = c.yellow })
  h("DiagnosticInfo",  { fg = c.cyan })
  h("DiagnosticHint",  { fg = c.comment })

  -- Diff
  h("DiffAdd",    { bg = "{{CLAUDE_DIFF_ADD_BG}}" })
  h("DiffDelete", { bg = "{{CLAUDE_DIFF_REM_BG}}" })
  h("DiffChange", { bg = c.sel_bg })
