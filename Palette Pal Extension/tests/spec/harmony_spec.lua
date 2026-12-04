local function palette_from_sprite()
  local pal = _G.app.activeSprite.palettes[1]
  local cols = {}
  for i = 0, #pal - 1 do cols[i + 1] = pal:getColor(i) end
  return cols
end

local function assert_rgb(c, r, g, b, label)
  assert(c.red == r and c.green == g and c.blue == b,
    string.format("%s: expected (%d,%d,%d), got (%d,%d,%d)",
      label or "colour", r, g, b, c.red, c.green, c.blue))
end

return {
  { name = "complementary(red) -> {red, cyan}", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.complementary()
      local pal = palette_from_sprite()
      assert(#pal == 2, "expected 2 colours, got " .. #pal)
      assert_rgb(pal[1], 255, 0, 0, "base")
      assert_rgb(pal[2], 0, 255, 255, "complement")
    end },

  { name = "analogous(red) -> 3 colours", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.analogous()
      local pal = palette_from_sprite()
      assert(#pal == 3, "expected 3 colours")
      assert_rgb(pal[1], 255, 0, 128, "h-30")
      assert_rgb(pal[2], 255, 0, 0,   "base")
      assert_rgb(pal[3], 255, 128, 0, "h+30")
    end },

  { name = "splitComplementary(red) -> 3 colours", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.splitComplementary()
      local pal = palette_from_sprite()
      assert(#pal == 3)
      assert_rgb(pal[1], 255, 0, 0)
      assert_rgb(pal[2], 0, 255, 128, "h+150")
      assert_rgb(pal[3], 0, 128, 255, "h+210")
    end },

  { name = "triadic(red) -> {red, green, blue}", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.triadic()
      local pal = palette_from_sprite()
      assert(#pal == 3)
      assert_rgb(pal[1], 255, 0, 0)
      assert_rgb(pal[2], 0, 255, 0)
      assert_rgb(pal[3], 0, 0, 255)
    end },

  { name = "tetradic(red) -> 4 colours", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.tetradic()
      local pal = palette_from_sprite()
      assert(#pal == 4)
      assert_rgb(pal[1], 255, 0, 0)
      assert_rgb(pal[2], 255, 255, 0)
      assert_rgb(pal[3], 0, 255, 255)
      assert_rgb(pal[4], 0, 0, 255)
    end },

  { name = "square(red) -> 4 colours", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.square()
      local pal = palette_from_sprite()
      assert(#pal == 4)
      assert_rgb(pal[1], 255, 0, 0)
      assert_rgb(pal[2], 128, 255, 0)
      assert_rgb(pal[3], 0, 255, 255)
      assert_rgb(pal[4], 128, 0, 255)
    end },

  { name = "doubleSplitComplementary(red) -> 5 colours", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.doubleSplitComplementary()
      local pal = palette_from_sprite()
      assert(#pal == 5)
      assert_rgb(pal[1], 255, 0, 0)
      assert_rgb(pal[2], 255, 128, 0)
      assert_rgb(pal[3], 0, 255, 128)
      assert_rgb(pal[4], 0, 128, 255)
      assert_rgb(pal[5], 255, 0, 128)
    end },

  { name = "hue wrap-around: complementary(magenta h=300)", fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 255)
      scripts.complementary()
      local pal = palette_from_sprite()
      assert(#pal == 2)
      assert_rgb(pal[1], 255, 0, 255)
      assert_rgb(pal[2], 0, 255, 0)
    end },
}