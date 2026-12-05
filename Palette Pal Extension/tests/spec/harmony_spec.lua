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
  {
    name = "getComplementary returns {red, cyan} without touching palette",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      local cols = scripts.getComplementary()
      assert(#cols == 2, "expected 2 colours, got " .. #cols)
      assert_rgb(cols[1], 255, 0, 0)
      assert_rgb(cols[2], 0, 255, 255)
      assert(_G.app.activeSprite.palettes[1] == nil,
        "getComplementary must not mutate the sprite palette")
    end
  },

  {
    name = "getTriadic(red) -> {red, green, blue}",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      local cols = scripts.getTriadic()
      assert(#cols == 3)
      assert_rgb(cols[1], 255, 0, 0)
      assert_rgb(cols[2], 0, 255, 0)
      assert_rgb(cols[3], 0, 0, 255)
    end
  },

  {
    name = "getTetradic(red) -> 4 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      local cols = scripts.getTetradic()
      assert(#cols == 4)
      assert_rgb(cols[1], 255, 0, 0)
      assert_rgb(cols[2], 255, 255, 0)
      assert_rgb(cols[3], 0, 255, 255)
      assert_rgb(cols[4], 0, 0, 255)
    end
  },

  {
    name = "getSquare(red) -> 4 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      local cols = scripts.getSquare()
      assert(#cols == 4)
      assert_rgb(cols[1], 255, 0, 0)
      assert_rgb(cols[2], 128, 255, 0)
      assert_rgb(cols[3], 0, 255, 255)
      assert_rgb(cols[4], 128, 0, 255)
    end
  },

  {
    name = "getDoubleSplitComplementary(red) -> 5 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      local cols = scripts.getDoubleSplitComplementary()
      assert(#cols == 5)
      assert_rgb(cols[1], 255, 0, 0)
      assert_rgb(cols[2], 255, 128, 0)
      assert_rgb(cols[3], 0, 255, 128)
      assert_rgb(cols[4], 0, 128, 255)
      assert_rgb(cols[5], 255, 0, 128)
    end
  },

  {
    name = "applyComplementary writes 2 colours to sprite",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyComplementary()
      local pal = palette_from_sprite()
      assert(#pal == 2)
      assert_rgb(pal[1], 255, 0, 0)
      assert_rgb(pal[2], 0, 255, 255)
    end
  },

  {
    name = "applyTriadic writes 3 colours to sprite",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyTriadic()
      assert(#palette_from_sprite() == 3)
    end
  },

  {
    name = "applyAnalogous writes 3 colours to sprite",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyAnalogous()
      local pal = palette_from_sprite()
      assert(#pal == 3)
      assert_rgb(pal[1], 255, 0, 128)
      assert_rgb(pal[2], 255, 0, 0)
      assert_rgb(pal[3], 255, 128, 0)
    end
  },

  {
    name = "applySplitComplementary(red) -> {red, green-cyan, blue-cyan}",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applySplitComplementary()
      local pal = palette_from_sprite()
      assert(#pal == 3)
      assert_rgb(pal[1], 255, 0, 0)
      assert_rgb(pal[2], 0, 255, 128)
      assert_rgb(pal[3], 0, 128, 255)
    end
  },

  {
    name = "applySquare(red) writes 4 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applySquare()
      assert(#palette_from_sprite() == 4)
    end
  },

  {
    name = "applyDoubleSplitComplementary writes 5 colours",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 0)
      scripts.applyDoubleSplitComplementary()
      assert(#palette_from_sprite() == 5)
    end
  },

  {
    name = "hue wrap-around: complementary(magenta)",
    fn = function(_, scripts)
      _G.app.fgColor = _G.Color(255, 0, 255)
      scripts.applyComplementary()
      local pal = palette_from_sprite()
      assert(#pal == 2)
      assert_rgb(pal[1], 255, 0, 255)
      assert_rgb(pal[2], 0, 255, 0)
    end
  },
}
