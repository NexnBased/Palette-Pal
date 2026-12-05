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
  {
    name = "getMonochromatic(red) -> 9 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      assert(#scripts.getMonochromatic(9) == 9)
    end
  },

  {
    name = "getMonochromatic(2) -> 2 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      assert(#scripts.getMonochromatic(2) == 2)
    end
  },

  {
    name = "getMonochromatic(1) -> clamped to 2 (no crash)",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      local ok, cols = pcall(scripts.getMonochromatic, 1)
      assert(ok, "getMonochromatic(1) must not crash")
      assert(#cols == 2, "expected clamp to 2 colours, got " .. tostring(#cols))
    end
  },

  {
    name = "applyMonochromatic ramp: darker first, lighter last",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyMonochromatic()
      local pal = palette_from_sprite()
      assert(#pal == 9)
      assert(pal[1].red < pal[9].red, "first should be darker than last")
      assert(pal[1].green < 50)
    end
  },

  {
    name = "applyMonochromatic middle is bright",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyMonochromatic()
      local pal = palette_from_sprite()
      assert(pal[5].red > 200)
      assert(pal[5].green < 20 and pal[5].blue < 20)
    end
  },

  {
    name = "applyAltMonochromatic -> 9 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyAltMonochromatic()
      assert(#palette_from_sprite() == 9)
    end
  },

  {
    name = "applyAltMonochromatic is monotonic in HSV value",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(200, 50, 50)
      scripts.applyAltMonochromatic()
      local pal = palette_from_sprite()
      for i = 2, #pal do
        assert(pal[i].hsvValue >= pal[i - 1].hsvValue - 1e-6,
          "hsvValue decreased at step " .. i)
      end
    end
  },

  {
    name = "applyAltMonochromatic keeps hue stable",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(200, 50, 50)
      scripts.applyAltMonochromatic()
      local pal = palette_from_sprite()
      local base_h = pal[1].hsvHue
      for i = 2, #pal do
        assert(hue_distance(pal[i].hsvHue, base_h) < 2,
          "hue drift at step " .. i)
      end
    end
  },

  {
    name = "applyAltMonochromatic stays in [0,255]",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(200, 50, 50)
      scripts.applyAltMonochromatic()
      local pal = palette_from_sprite()
      for i = 1, #pal do
        local c = pal[i]
        assert(c.red >= 0 and c.red <= 255, "red at " .. i)
        assert(c.green >= 0 and c.green <= 255, "green at " .. i)
        assert(c.blue >= 0 and c.blue <= 255, "blue at " .. i)
      end
    end
  },

  {
    name = "applyMonochromatic on grayscale stays neutral",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(128, 128, 128)
      scripts.applyMonochromatic()
      local pal = palette_from_sprite()
      for _, c in ipairs(pal) do
        assert(c.red == c.green and c.green == c.blue,
          "grayscale ramp must stay neutral")
      end
    end
  },
}
