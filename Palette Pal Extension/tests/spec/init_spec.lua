local function extension_dir()
  local source = debug.getinfo(1, "S").source:sub(2)
  local spec_dir = assert(source:match("^(.*)[/\\][^/\\]+$"))
  return spec_dir .. "/../.."
end

local function make_plugin(path, commands, groups)
  return setmetatable({}, {
    __index = function(_, key)
      if key == "path" then return path end
      if key == "newCommand" then
        return function(_, opts) commands[opts.id] = opts end
      end
      if key == "newMenuGroup" then
        return function(_, opts) groups[opts.id] = opts end
      end
      error("Field " .. tostring(key) .. " does not exist")
    end,
    __newindex = function(_, key)
      error("Cannot set field " .. tostring(key))
    end,
  })
end

return {
  {
    name = "init.lua evaluates with no global plugin and init(plugin) registers commands",
    fn = function(mock)
      local commands = {}
      local groups = {}
      local dir = extension_dir()
      local plugin = make_plugin(dir, commands, groups)
      _G.plugin = nil
      _G.init = nil
      assert(loadfile(dir .. "/init.lua"))()
      assert(type(_G.init) == "function",
        "init.lua must define a global init(plugin) function")
      _G.init(plugin)
      assert(commands.InvertForegroundColour, "missing command: InvertForegroundColour")
      assert(commands.ExportGpl, "missing command: ExportGpl")
      assert(commands.PalettePalDialog, "missing command: PalettePalDialog")
      assert(_G.plugin == nil, "init(plugin) must not set a global plugin")
      assert(groups.palette_pal, "missing menu group: palette_pal")
      assert(groups.palette_pal.title == "Palette Pal",
        "menu group title should be Palette Pal, got " .. tostring(groups.palette_pal.title))
      assert(groups.palette_pal.group == "edit_insert",
        "menu group should be added to edit_insert, got " .. tostring(groups.palette_pal.group))
      assert(commands.PalettePalDialog.title == "Palette Pal: Open Dialog",
        "dialog command title mismatch: " .. tostring(commands.PalettePalDialog.title))
      assert(commands.PalettePalDialog.group == "palette_pal",
        "dialog command should be in palette_pal group, got " ..
        tostring(commands.PalettePalDialog.group))
      assert(commands.TriadicPalette.group == "palette_pal",
        "palette commands should be in palette_pal group, got " ..
        tostring(commands.TriadicPalette.group))
      assert(#mock.dialogs == 0, "dialog must not be created at init time")
      commands.PalettePalDialog.onclick()
      assert(#mock.dialogs == 1, "dialog should be created on first invocation")
      assert(mock.dialog_shows == 1, "dialog should be shown on first invocation")
      commands.PalettePalDialog.onclick()
      assert(#mock.dialogs == 1, "open dialog should be reused, not recreated")
      assert(mock.dialog_shows == 2, "dialog should be shown again on second invocation")
      assert(type(mock.dialogs[1]._onclose) == "function", "dialog should register onclose")
      mock.dialogs[1]._onclose()
      commands.PalettePalDialog.onclick()
      assert(#mock.dialogs == 2, "dialog should be recreated after close")
      assert(mock.dialog_shows == 3, "recreated dialog should be shown")
      local triadicButton = nil
      for _, opts in ipairs(mock.dialog_buttons) do
        if opts.text == "Triadic" then triadicButton = opts end
      end
      assert(triadicButton, "dialog should have a Triadic button")
      assert(type(triadicButton.onclick) == "function", "Triadic button should have onclick")
      _G.app.fgColor = _G.Color(255, 0, 0)
      local modifiesBefore = mock.dialog_modifies
      triadicButton.onclick()
      local pal = _G.app.activeSprite.palettes[1]
      assert(pal and #pal == 3, "Triadic button should apply a 3-colour palette")
      assert(mock.dialog_modifies > modifiesBefore,
        "Triadic button should refresh the FG label after running")
      _G.init = nil
    end,
  },

  {
    name = "ui.lua loads without plugin or scripts and does not error when invoked",
    fn = function(mock)
      local dir = extension_dir()
      _G.plugin = nil
      local showDialog = assert(loadfile(dir .. "/ui.lua"))()
      assert(type(showDialog) == "function", "ui.lua should return showDialog")
      local before = #mock.dialogs
      showDialog()
      assert(#mock.dialogs == before, "no dialog should be created without scripts")
    end,
  },
}
