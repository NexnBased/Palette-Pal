local function palette_from_sprite()
  local pal = _G.app.activeSprite.palettes[1]
  local cols = {}
  for i = 0, #pal - 1 do cols[i + 1] = pal:getColor(i) end
  return cols
end

local function hue_distance(a, b)
  local d = math.abs(a - b) % 360
  return math.min(d, 360 - d)
end

return {
  { name = "monochromatic(red) -> 9 colours", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.monochromatic()
      local pal = palette_from_sprite()
      assert(#pal == 9, "expected 9 colours, got " .. #pal)
    end },

  { name = "monochromatic ramp: darker first, lighter last", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.monochromatic()
      local pal = palette_from_sprite()
      assert(pal[1].red < pal[9].red, "first should be darker than last")
      assert(pal[1].green < 50, "first should be near black-red")
    end },

  { name = "monochromatic middle is bright", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.monochromatic()
      local pal = palette_from_sprite()
      assert(pal[5].red > 200, "middle step should be bright")
      assert(pal[5].green < 20 and pal[5].blue < 20)
    end },

  { name = "altMonochromatic(red) -> 9 colours", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.altMonochromatic()
      local pal = palette_from_sprite()
      assert(#pal == 9, "expected 9 colours, got " .. #pal)
    end },

  { name = "altMonochromatic stays in [0,255]", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(200, 50, 50)
      scripts.altMonochromatic()
      local pal = palette_from_sprite()
      for i = 1, #pal do
        local c = pal[i]
        assert(c.red   >= 0 and c.red   <= 255, "red out of range at "   .. i)
        assert(c.green >= 0 and c.green <= 255, "green out of range at " .. i)
        assert(c.blue  >= 0 and c.blue  <= 255, "blue out of range at "  .. i)
      end
    end },

  { name = "altMonochromatic keeps hue stable", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(200, 50, 50)
      scripts.altMonochromatic()
      local pal = palette_from_sprite()
      local base_h = pal[1].hsvHue
      for i = 2, #pal do
        assert(hue_distance(pal[i].hsvHue, base_h) < 2,
          "hue drift at step " .. i)
      end
    end },
}