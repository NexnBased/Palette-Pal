local M = {}

local function rgb_to_hsv(r, g, b)
  r, g, b = r / 255, g / 255, b / 255
  local max = math.max(r, g, b)
  local min = math.min(r, g, b)
  local d = max - min
  local h = 0
  if d > 0 then
    if max == r then h = ((g - b) / d) % 6
    elseif max == g then h = (b - r) / d + 2
    else h = (r - g) / d + 4 end
    h = h * 60
  end
  local s = 0
  if max > 0 then s = d / max end
  return h, s, max
end

local function clamp255(x)
  x = math.floor((x or 0) + 0.5)
  if x < 0 then return 0 end
  if x > 255 then return 255 end
  return x
end

local Color_mt = {
  __eq = function(a, b)
    return a.red == b.red and a.green == b.green and a.blue == b.blue
  end,
  __tostring = function(c)
    return string.format("(%d,%d,%d)", c.red, c.green, c.blue)
  end,
}

local function make_color(r, g, b)
  r, g, b = clamp255(r), clamp255(g), clamp255(b)
  local h, s, v = rgb_to_hsv(r, g, b)
  return setmetatable({
    red = r, green = g, blue = b,
    hsvHue = h, hsvSaturation = s, hsvValue = v,
  }, Color_mt)
end

function M.install()
  M.last_alert = nil
  M.commands = {}

  _G.Color = function(...)
    local args = { ... }
    if type(args[1]) == "table" then
      local t = args[1]
      return make_color(t.r or t.red, t.g or t.green, t.b or t.blue)
    end
    return make_color(args[1], args[2], args[3])
  end

  _G.Palette = function(_)
    local colors = {}
    return setmetatable({}, {
      __index = {
        setColor = function(_, i, c) colors[i] = c end,
        getColor = function(_, i) return colors[i] end,
      },
      __len = function()
        local n = 0
        for _ in pairs(colors) do n = n + 1 end
        return n
      end,
    })
  end

  local sprite = {
    palettes = {},
    setPalette = function(self, pal)
      self.palettes[1] = pal
      self._last_palette = pal
    end,
  }

  _G.app = {
    activeSprite = sprite,
    fgColor = make_color(255, 0, 0),
    bgColor = make_color(0, 0, 255),
    alert = function(msg) M.last_alert = msg end,
    clipboard = { text = "" },
    fs = {
      cwd = "/tmp/palette-pal-test",
      joinPath = function(...) return table.concat({ ... }, "/") end,
      filePath = function(p) return p end,
    },
  }

  _G.plugin = {
    path = ".",
    newCommand = function(_, opts) M.commands[opts.id] = opts end,
  }
end

return M