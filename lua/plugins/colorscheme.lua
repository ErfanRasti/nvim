-- Follow matugen's light/dark mode with tokyonight night/day, live in running
-- instances. matugen writes "dark" or "light" to stdpath("state")/matugen-mode
-- (see the `nvim` template in matugen/config.toml).
local dir, name = vim.fn.stdpath("state"), "matugen-mode"

local function apply_mode()
  local f = io.open(dir .. "/" .. name)
  if not f then
    return
  end
  local mode = vim.trim(f:read("*a"))
  f:close()
  if mode == vim.o.background or (mode ~= "dark" and mode ~= "light") then
    return
  end
  local tokyo = (vim.g.colors_name or ""):find("^tokyonight")
  if tokyo then
    vim.g.colors_name = nil -- keep the 'background' change from reloading the old style
  end
  vim.o.background = mode
  if tokyo then
    vim.cmd.colorscheme("tokyonight") -- picks night or day from 'background'
  end
end

return {
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },
  {
    "folke/tokyonight.nvim",
    init = function()
      apply_mode() -- no colorscheme yet: only sets 'background'
      -- Watch the dir: matugen may replace the file, which ends a file watch
      vim.uv.new_fs_event():start(dir, {}, function(err, file)
        if not err and file == name then
          vim.schedule(apply_mode)
        end
      end)
    end,
    opts = {
      style = "night",
      transparent = true,
      styles = { sidebars = "transparent", floats = "transparent" },
    },
  },
}
