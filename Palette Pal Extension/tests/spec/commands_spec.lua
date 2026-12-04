return {
  { name = "InvertFG flips foreground colour", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.InvertFG()
      local c = _G.app.fgColor
      assert(c.red == 0 and c.green == 255 and c.blue == 255,
        string.format("expected cyan, got (%d,%d,%d)", c.red, c.green, c.blue))
    end },

  { name = "InvertBG flips background colour", fn = function(_, scripts)
      _G.app.bgColor = _G.Color(0, 0, 255)
      scripts.InvertBG()
      local c = _G.app.bgColor
      assert(c.red == 255 and c.green == 255 and c.blue == 0,
        string.format("expected yellow, got (%d,%d,%d)", c.red, c.green, c.blue))
    end },

  { name = "no active sprite triggers alert", fn = function(mock, scripts)
      _G.app.activeSprite = nil
      scripts.triadic()
      assert(mock.last_alert and mock.last_alert:find("No active sprite"),
        "expected 'no active sprite' alert, got: " .. tostring(mock.last_alert))
    end },

  { name = "applyPalette replaces the sprite palette", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.triadic()
      local pal = _G.app.activeSprite.palettes[1]
      assert(pal, "palette should be set")
      assert(#pal == 3, "expected 3 colours")
    end },

  { name = "copyPaletteHex writes hex codes to clipboard", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.complementary()
      scripts.copyPaletteHex()
      assert(_G.app.clipboard.text == "#FF0000\n#00FFFF",
        "unexpected clipboard: " .. tostring(_G.app.clipboard.text))
    end },

  { name = "all expected commands registered at load time", fn = function(mock)
      local expected = {
        "InvertForegroundColour", "InvertBackgroundColour",
        "ComplementaryPalette",   "AnalogousPalette",
        "SplitComplementaryPalette", "TriadicPalette",
        "TetradicPalette",        "SquarePalette",
        "DoubleSplitPalette",     "MonochromaticPalette",
        "AltMonochromaticPalette", "CopyPaletteHex", "ExportGpl",
      }
      for _, id in ipairs(expected) do
        assert(mock.commands[id], "missing command: " .. id)
      end
    end },
}