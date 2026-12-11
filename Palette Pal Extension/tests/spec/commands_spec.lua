return {
  {
    name = "InvertFG flips foreground colour",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.InvertFG()
      local c = _G.app.fgColor
      assert(c.red == 0 and c.green == 255 and c.blue == 255)
    end
  },

  {
    name = "InvertFG preserves alpha",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0, 128)
      scripts.InvertFG()
      assert(_G.app.fgColor.alpha == 128,
        "alpha should survive inversion, got " .. tostring(_G.app.fgColor.alpha))
    end
  },

  {
    name = "InvertBG flips background colour",
    fn = function(_, scripts)
      _G.app.bgColor = _G.Color(0, 0, 255)
      scripts.InvertBG()
      local c = _G.app.bgColor
      assert(c.red == 255 and c.green == 255 and c.blue == 0)
    end
  },

  {
    name = "InvertBG preserves alpha",
    fn = function(_, scripts)
      _G.app.bgColor = _G.Color(0, 0, 255, 64)
      scripts.InvertBG()
      assert(_G.app.bgColor.alpha == 64)
    end
  },

  {
    name = "no active sprite triggers alert",
    fn = function(mock, scripts)
      _G.app.activeSprite = nil
      scripts.applyTriadic()
      assert(mock.last_alert and mock.last_alert:find("No active sprite"),
        "expected 'no active sprite' alert, got: " .. tostring(mock.last_alert))
    end
  },

  {
    name = "copyPaletteHex writes hex codes to clipboard",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyComplementary()
      scripts.copyPaletteHex()
      assert(_G.app.clipboard.text == "#FF0000\n#00FFFF",
        "unexpected clipboard: " .. tostring(_G.app.clipboard.text))
    end
  },

  {
    name = "formatGpl produces a valid GIMP palette",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyComplementary()
      local pal = _G.app.activeSprite.palettes[1]
      local gpl = scripts.formatGpl(pal)
      assert(gpl:find("GIMP Palette"), "header missing")
      assert(gpl:find("#FF0000"), "red hex missing")
      assert(gpl:find("#00FFFF"), "cyan hex missing")
    end
  },

  {
    name = "exportGpl writes a valid .gpl file",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyComplementary()
      local path = os.tmpname()
      scripts.exportGpl(path)
      local f = assert(io.open(path, "r"))
      local content = f:read("*a")
      f:close()
      os.remove(path)
      assert(content:find("GIMP Palette"))
      assert(content:find("#FF0000"))
      assert(content:find("#00FFFF"))
    end
  },

  {
    name = "all expected commands registered at load time",
    fn = function(mock)
      local expected = {
        "InvertForegroundColour", "InvertBackgroundColour",
        "ComplementaryPalette", "AnalogousPalette",
        "SplitComplementaryPalette", "TriadicPalette",
        "TetradicPalette", "SquarePalette",
        "DoubleSplitPalette", "MonochromaticPalette",
        "AltMonochromaticPalette", "CopyPaletteHex", "ExportGpl",
      }
      for _, id in ipairs(expected) do
        assert(mock.commands[id], "missing command: " .. id)
      end
    end
  },

  {
    name = "exportGpl alerts instead of erroring when io.open raises",
    fn = function(mock, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyComplementary()
      local origOpen = io.open
      io.open = function() error("access denied") end
      local ok, err = pcall(scripts.exportGpl, "palette-pal.gpl")
      io.open = origOpen
      assert(ok, "exportGpl should not raise: " .. tostring(err))
      assert(mock.last_alert and mock.last_alert:find("Failed to write"),
        "expected failure alert, got: " .. tostring(mock.last_alert))
    end
  },

  {
    name = "copyPaletteHex alerts instead of erroring when clipboard write raises",
    fn = function(mock, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyComplementary()
      local origClipboard = _G.app.clipboard
      _G.app.clipboard = setmetatable({}, {
        __newindex = function() error("access denied") end,
      })
      local ok, err = pcall(scripts.copyPaletteHex)
      _G.app.clipboard = origClipboard
      assert(ok, "copyPaletteHex should not raise: " .. tostring(err))
      assert(mock.last_alert and mock.last_alert:find("Failed to copy"),
        "expected failure alert, got: " .. tostring(mock.last_alert))
    end
  },

  {
    name = "commands registered in the Palette Pal Edit-menu group",
    fn = function(mock)
      assert(mock.menuGroups.palette_pal, "missing menu group: palette_pal")
      assert(mock.menuGroups.palette_pal.title == "Palette Pal",
        "menu group title should be Palette Pal")
      assert(mock.menuGroups.palette_pal.group == "edit_insert",
        "menu group should be added to edit_insert, got " ..
        tostring(mock.menuGroups.palette_pal.group))
      assert(mock.commands.TriadicPalette.group == "palette_pal",
        "commands should use palette_pal group, got " ..
        tostring(mock.commands.TriadicPalette.group))
    end
  },
}
