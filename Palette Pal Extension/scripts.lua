local function ensureSprite()
    local sprite = app.activeSprite
    if not sprite then
        app.alert("Palette Pal: No active sprite.")
        return nil
    end
    return sprite
end

local function clamp(v, lo, hi)
    return math.max(lo, math.min(hi, v))
end

local function hsv(h, s, v)
    h = h % 360
    local c = v * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = v - c
    local r, g, b = 0, 0, 0
    if h < 60 then
        r, g, b = c, x, 0
    elseif h < 120 then
        r, g, b = x, c, 0
    elseif h < 180 then
        r, g, b = 0, c, x
    elseif h < 240 then
        r, g, b = 0, x, c
    elseif h < 300 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end
    return Color(math.floor((r + m) * 255 + 0.5),
        math.floor((g + m) * 255 + 0.5),
        math.floor((b + m) * 255 + 0.5))
end

local function hsl(h, s, l)
    h = h % 360
    local c = (1 - math.abs(2 * l - 1)) * s
    local x = c * (1 - math.abs((h / 60) % 2 - 1))
    local m = l - c / 2
    local r, g, b = 0, 0, 0
    if h < 60 then
        r, g, b = c, x, 0
    elseif h < 120 then
        r, g, b = x, c, 0
    elseif h < 180 then
        r, g, b = 0, c, x
    elseif h < 240 then
        r, g, b = 0, x, c
    elseif h < 300 then
        r, g, b = x, 0, c
    else
        r, g, b = c, 0, x
    end
    return Color(math.floor((r + m) * 255 + 0.5),
        math.floor((g + m) * 255 + 0.5),
        math.floor((b + m) * 255 + 0.5))
end

local function baseHSV()
    local c = app.fgColor
    return c.hsvHue, c.hsvSaturation, c.hsvValue
end

local function applyPalette(colors)
    local sprite = ensureSprite()
    if not sprite then return end
    local pal = Palette(#colors)
    for i, col in ipairs(colors) do
        pal:setColor(i - 1, col)
    end
    sprite:setPalette(pal)
end

local function InvertFG()
    local c = app.fgColor
    app.fgColor = Color(255 - c.red, 255 - c.green, 255 - c.blue)
end

local function InvertBG()
    local c = app.bgColor
    app.bgColor = Color(255 - c.red, 255 - c.green, 255 - c.blue)
end

local function complementary()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 180, s, v) }
end

local function analogous()
    local h, s, v = baseHSV()
    return { hsv(h - 30, s, v), hsv(h, s, v), hsv(h + 30, s, v) }
end

local function splitComplementary()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 150, s, v), hsv(h + 210, s, v) }
end

local function triadic()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 120, s, v), hsv(h + 240, s, v) }
end

local function tetradic()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 60, s, v), hsv(h + 180, s, v), hsv(h + 240, s, v) }
end

local function square()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 90, s, v), hsv(h + 180, s, v), hsv(h + 270, s, v) }
end

local function doubleSplitComplementary()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 30, s, v), hsv(h + 150, s, v), hsv(h + 210, s, v), hsv(h + 330, s, v) }
end

local function monochromatic(steps)
    steps = steps or 9
    local h, s = baseHSV()
    local out = {}
    for i = 0, steps - 1 do
        local t = i / (steps - 1)
        local l = 0.1 + 0.8 * t
        table.insert(out, hsl(h, s, clamp(l, 0, 1)))
    end
    return out
end

local function altMonochromatic()
    local h, s, v = baseHSV()
    local out = { hsv(h, s, v) }
    local step = 0.08
    for i = 1, 4 do
        table.insert(out, hsv(h, s, clamp(v - step * i, 0, 1)))
    end
    for i = 1, 4 do
        table.insert(out, hsv(h, s, clamp(v + step * i, 0, 1)))
    end
    return out
end

local function copyPaletteHex()
    local sprite = ensureSprite()
    if not sprite then return end
    local pal = sprite.palettes[1]
    local hexes = {}
    for i = 0, #pal - 1 do
        local c = pal:getColor(i)
        table.insert(hexes, string.format("#%02X%02X%02X", c.red, c.green, c.blue))
    end
    app.clipboard.text = table.concat(hexes, "\n")
    app.alert("Palette Pal: Hex codes copied to clipboard.")
end

local function exportGpl()
    local sprite = ensureSprite()
    if not sprite then return end
    local path = app.fs.joinPath(app.fs.cwd, "palette-pal.gpl")
    local pal = sprite.palettes[1]
    local lines = { "GIMP Palette", "Name: Palette Pal Export", "Columns: 8", "#" }
    for i = 0, #pal - 1 do
        local c = pal:getColor(i)
        table.insert(lines, string.format("%3d %3d %3d\t#%02X%02X%02X",
            c.red, c.green, c.blue, c.red, c.green, c.blue))
    end
    local f = io.open(path, "w")
    if f then
        f:write(table.concat(lines, "\n"))
        f:close()
        app.alert("Palette exported to:\n" .. path)
    else
        app.alert("Failed to write file.")
    end
end

local function addCommand(id, title, fn)
    plugin:newCommand {
        id = id,
        title = "Palette Pal: " .. title,
        group = "Palette Pal",
        onclick = fn,
    }
end

addCommand("InvertForegroundColour", "Invert Foreground Colour", InvertFG)
addCommand("InvertBackgroundColour", "Invert Background Colour", InvertBG)
addCommand("ComplementaryPalette", "Create Complementary Palette", function() applyPalette(complementary()) end)
addCommand("AnalogousPalette", "Create Analogous Palette", function() applyPalette(analogous()) end)
addCommand("SplitComplementaryPalette", "Create Split-Complementary", function() applyPalette(splitComplementary()) end)
addCommand("TriadicPalette", "Create Triadic Palette", function() applyPalette(triadic()) end)
addCommand("TetradicPalette", "Create Tetradic Palette", function() applyPalette(tetradic()) end)
addCommand("SquarePalette", "Create Square Palette", function() applyPalette(square()) end)
addCommand("DoubleSplitPalette", "Create Double-Split Palette", function() applyPalette(doubleSplitComplementary()) end)
addCommand("MonochromaticPalette", "Create Monochromatic Palette", function() applyPalette(monochromatic(9)) end)
addCommand("AltMonochromaticPalette", "Create Alternative Monochromatic", function() applyPalette(altMonochromatic()) end)
addCommand("CopyPaletteHex", "Copy Palette as Hex", copyPaletteHex)
addCommand("ExportGpl", "Export Palette as .gpl", exportGpl)

return {
    InvertFG = InvertFG,
    InvertBG = InvertBG,
    copyPaletteHex = copyPaletteHex,
    exportGpl = exportGpl,
    complementary = function() applyPalette(complementary()) end,
    analogous = function() applyPalette(analogous()) end,
    splitComplementary = function() applyPalette(splitComplementary()) end,
    triadic = function() applyPalette(triadic()) end,
    tetradic = function() applyPalette(tetradic()) end,
    square = function() applyPalette(square()) end,
    doubleSplitComplementary = function() applyPalette(doubleSplitComplementary()) end,
    monochromatic = function() applyPalette(monochromatic(9)) end,
    altMonochromatic = function() applyPalette(altMonochromatic()) end,
    _internal = {
        hsv = hsv,
        hsl = hsl,
        clamp = clamp,
        complementary = complementary,
        analogous = analogous,
        splitComplementary = splitComplementary,
        triadic = triadic,
        tetradic = tetradic,
        square = square,
        doubleSplitComplementary = doubleSplitComplementary,
        monochromatic = monochromatic,
        altMonochromatic = altMonochromatic,
    },
}
