-- Follow matugen's light/dark mode with tokyonight:
--   dark  -> tokyonight-night
--   light -> tokyonight-day
-- matugen writes "dark" or "light" to this file (see the `nvim` template in
-- matugen/config.toml). We read it on startup and watch it so running
-- instances switch live when the wallpaper or mode changes.
local mode_dir = vim.fn.stdpath("state")
local mode_name = "matugen-mode"
local mode_file = mode_dir .. "/" .. mode_name

local function read_mode()
  local f = io.open(mode_file, "r")
  if not f then
    return nil
  end
  local mode = vim.trim(f:read("*a") or "")
  f:close()
  if mode == "dark" or mode == "light" then
    return mode
  end
end

local function apply_mode()
  local mode = read_mode()
  if not mode or mode == vim.o.background then
    return
  end
  vim.o.background = mode
  -- `tokyonight` (no suffix) picks `style` or `light_style` from 'background'
  if (vim.g.colors_name or ""):find("^tokyonight") then
    vim.cmd.colorscheme("tokyonight")
  end
end

local function watch_mode()
  local handle = vim.uv.new_fs_event()
  if not handle then
    return
  end
  local timer = vim.uv.new_timer()
  -- Watch the directory: matugen may replace the file instead of editing it,
  -- which would break a watch on the file itself.
  handle:start(mode_dir, {}, function(err, filename)
    if err or (filename and filename ~= mode_name) then
      return
    end
    -- Debounce bursts of events from a single write
    timer:stop()
    timer:start(100, 0, vim.schedule_wrap(apply_mode))
  end)
end

return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "tokyonight",
      -- colorscheme = "catppuccin-mocha",
    },
  },
  {
    "folke/tokyonight.nvim",
    init = function()
      -- Set 'background' before LazyVim loads the colorscheme
      local mode = read_mode()
      if mode then
        vim.o.background = mode
      end
      watch_mode()
    end,
    opts = {
      style = "night",
      light_style = "day",
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
    },
  },
}
