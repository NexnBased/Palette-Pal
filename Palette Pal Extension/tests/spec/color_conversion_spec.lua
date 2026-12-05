local function assert_rgb(c, r, g, b, label)
  assert(c.red == r and c.green == g and c.blue == b,
    string.format("%s: expected (%d,%d,%d), got (%d,%d,%d)",
      label or "colour", r, g, b, c.red, c.green, c.blue))
end

return {
  { name = "hsv(0,1,1) -> red",        fn = function(_, s) assert_rgb(s._internal.hsv(0, 1, 1), 255, 0, 0) end },
  { name = "hsv(120,1,1) -> green",    fn = function(_, s) assert_rgb(s._internal.hsv(120, 1, 1), 0, 255, 0) end },
  { name = "hsv(240,1,1) -> blue",     fn = function(_, s) assert_rgb(s._internal.hsv(240, 1, 1), 0, 0, 255) end },
  { name = "hsv(180,1,1) -> cyan",     fn = function(_, s) assert_rgb(s._internal.hsv(180, 1, 1), 0, 255, 255) end },
  { name = "hsv(0,0,0) -> black",      fn = function(_, s) assert_rgb(s._internal.hsv(0, 0, 0), 0, 0, 0) end },
  { name = "hsv(0,0,1) -> white",      fn = function(_, s) assert_rgb(s._internal.hsv(0, 0, 1), 255, 255, 255) end },
  { name = "hsv hue wraps 360 -> red", fn = function(_, s) assert_rgb(s._internal.hsv(360, 1, 1), 255, 0, 0) end },

  { name = "hsl(0,1,0.5) -> red",      fn = function(_, s) assert_rgb(s._internal.hsl(0, 1, 0.5), 255, 0, 0) end },
  { name = "hsl(0,1,0) -> black",      fn = function(_, s) assert_rgb(s._internal.hsl(0, 1, 0), 0, 0, 0) end },
  { name = "hsl(0,1,1) -> white",      fn = function(_, s) assert_rgb(s._internal.hsl(0, 1, 1), 255, 255, 255) end },
  { name = "hsl(0,1,0.1) -> dark red", fn = function(_, s) assert_rgb(s._internal.hsl(0, 1, 0.1), 51, 0, 0) end },
  { name = "hsl(120,1,0.5) -> green",  fn = function(_, s) assert_rgb(s._internal.hsl(120, 1, 0.5), 0, 255, 0) end },
  { name = "hsl(240,1,0.5) -> blue",   fn = function(_, s) assert_rgb(s._internal.hsl(240, 1, 0.5), 0, 0, 255) end },

  { name = "clamp lower bound",        fn = function(_, s) assert(s._internal.clamp(-5, 0, 1) == 0) end },
  { name = "clamp upper bound",        fn = function(_, s) assert(s._internal.clamp(5, 0, 1) == 1) end },
  { name = "clamp passthrough",        fn = function(_, s) assert(s._internal.clamp(0.5, 0, 1) == 0.5) end },
}
