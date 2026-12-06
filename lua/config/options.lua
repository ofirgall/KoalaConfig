local opt = vim.opt

-- `:help list-options` to see all available options

-- opt.relativenumber = false -- Uncomment to disable relativenumbers

-- One line per wheel report (default ver:3). herdr-app sends one report per
-- notch (terminal_tui_scroll_speed 0.34), so a notch scrolls one line.
-- See dotfiles packages/herdr-app/SETTINGS.md.
opt.mousescroll = 'ver:1,hor:6'
