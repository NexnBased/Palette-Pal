local plugin = (...) or _G.plugin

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

local function genComplementary()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 180, s, v) }
end

local function genAnalogous()
    local h, s, v = baseHSV()
    return { hsv(h - 30, s, v), hsv(h, s, v), hsv(h + 30, s, v) }
end

local function genSplitComplementary()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 150, s, v), hsv(h + 210, s, v) }
end

local function genTriadic()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 120, s, v), hsv(h + 240, s, v) }
end

local function genTetradic()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 60, s, v), hsv(h + 180, s, v), hsv(h + 240, s, v) }
end

local function genSquare()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 90, s, v), hsv(h + 180, s, v), hsv(h + 270, s, v) }
end

local function genDoubleSplit()
    local h, s, v = baseHSV()
    return { hsv(h, s, v), hsv(h + 30, s, v), hsv(h + 150, s, v),
        hsv(h + 210, s, v), hsv(h + 330, s, v) }
end

local function genMonochromatic(steps)
    steps = math.max(2, steps or 9)
    local h, s = baseHSV()
    local out = {}
    for i = 0, steps - 1 do
        local t = i / (steps - 1)
        local l = 0.1 + 0.8 * t
        table.insert(out, hsl(h, s, clamp(l, 0, 1)))
    end
    return out
end

local function genAltMonochromatic()
    local h, s, v = baseHSV()
    local out, step = {}, 0.08
    for i = 4, 1, -1 do
        table.insert(out, hsv(h, s, clamp(v - step * i, 0, 1)))
    end
    table.insert(out, hsv(h, s, v))
    for i = 1, 4 do
        table.insert(out, hsv(h, s, clamp(v + step * i, 0, 1)))
    end
    return out
end

local function InvertFG()
    local c = app.fgColor
    app.fgColor = Color(255 - c.red, 255 - c.green, 255 - c.blue, c.alpha or 255)
end

local function InvertBG()
    local c = app.bgColor
    app.bgColor = Color(255 - c.red, 255 - c.green, 255 - c.blue, c.alpha or 255)
end

local function copyPaletteHex()
    local sprite = ensureSprite()
    if not sprite then return end
    local pal = sprite.palettes[1]
    if not pal then
        app.alert("Palette Pal: No palette to copy.")
        return
    end
    local hexes = {}
    for i = 0, #pal - 1 do
        local c = pal:getColor(i)
        table.insert(hexes, string.format("#%02X%02X%02X", c.red, c.green, c.blue))
    end
    local ok = pcall(function()
        app.clipboard.text = table.concat(hexes, "\n")
    end)
    if not ok then
        app.alert("Palette Pal: Failed to copy palette to clipboard.")
        return
    end
    app.alert("Palette Pal: Hex codes copied to clipboard.")
end

local function formatGpl(pal)
    local lines = { "GIMP Palette", "Name: Palette Pal Export", "Columns: 8", "#" }
    for i = 0, #pal - 1 do
        local c = pal:getColor(i)
        table.insert(lines, string.format("%3d %3d %3d\t#%02X%02X%02X",
            c.red, c.green, c.blue, c.red, c.green, c.blue))
    end
    return table.concat(lines, "\n") .. "\n"
end

local function exportGpl(path)
    local sprite = ensureSprite()
    if not sprite then return end
    local pal = sprite.palettes[1]
    if not pal then
        app.alert("Palette Pal: No palette to export.")
        return
    end

    local content = formatGpl(pal)

    if not path then
        local dlg = Dialog("Export Palette as .gpl")
        dlg:file { id = "path", label = "Save to:", save = true,
            filename = "palette-pal.gpl", filetypes = { "gpl" } }
        dlg:button { id = "ok", text = "Export" }
        dlg:button { id = "cancel", text = "Cancel" }
        dlg:show()
        if not dlg.data.ok or not dlg.data.path then return end
        path = dlg.data.path
    end

    local ok, f = pcall(io.open, path, "w")
    if not ok or not f then
        app.alert("Failed to write " .. path)
        return
    end
    f:write(content)
    f:close()
    app.alert("Palette exported to:\n" .. path)
end

if plugin and plugin.newMenuGroup then
    plugin:newMenuGroup {
        id = "palette_pal",
        title = "Palette Pal",
        group = "edit_insert",
    }
end

local function addCommand(id, title, fn)
    if not plugin then return end
    plugin:newCommand {
        id = id,
        title = "Palette Pal: " .. title,
        group = "palette_pal",
        onclick = fn,
    }
end

addCommand("InvertForegroundColour", "Invert Foreground Colour", InvertFG)
addCommand("InvertBackgroundColour", "Invert Background Colour", InvertBG)
addCommand("ComplementaryPalette", "Create Complementary Palette", function() applyPalette(genComplementary()) end)
addCommand("AnalogousPalette", "Create Analogous Palette", function() applyPalette(genAnalogous()) end)
addCommand("SplitComplementaryPalette", "Create Split-Complementary",
    function() applyPalette(genSplitComplementary()) end)
addCommand("TriadicPalette", "Create Triadic Palette", function() applyPalette(genTriadic()) end)
addCommand("TetradicPalette", "Create Tetradic Palette", function() applyPalette(genTetradic()) end)
addCommand("SquarePalette", "Create Square Palette", function() applyPalette(genSquare()) end)
addCommand("DoubleSplitPalette", "Create Double-Split Palette", function() applyPalette(genDoubleSplit()) end)
addCommand("MonochromaticPalette", "Create Monochromatic Palette", function() applyPalette(genMonochromatic(9)) end)
addCommand("AltMonochromaticPalette", "Create Alternative Monochromatic",
    function() applyPalette(genAltMonochromatic()) end)
addCommand("CopyPaletteHex", "Copy Palette as Hex", copyPaletteHex)
addCommand("ExportGpl", "Export Palette as .gpl", exportGpl)

local M = {
    InvertFG = InvertFG,
    InvertBG = InvertBG,
    copyPaletteHex = copyPaletteHex,
    formatGpl = formatGpl,
    exportGpl = exportGpl,

    getComplementary = genComplementary,
    getAnalogous = genAnalogous,
    getSplitComplementary = genSplitComplementary,
    getTriadic = genTriadic,
    getTetradic = genTetradic,
    getSquare = genSquare,
    getDoubleSplitComplementary = genDoubleSplit,
    getMonochromatic = genMonochromatic,
    getAltMonochromatic = genAltMonochromatic,

    _internal = {
        hsv = hsv,
        hsl = hsl,
        clamp = clamp,
        genComplementary = genComplementary,
        genAnalogous = genAnalogous,
        genSplitComplementary = genSplitComplementary,
        genTriadic = genTriadic,
        genTetradic = genTetradic,
        genSquare = genSquare,
        genDoubleSplit = genDoubleSplit,
        genMonochromatic = genMonochromatic,
        genAltMonochromatic = genAltMonochromatic,
    },
}

M.complementary = function() applyPalette(genComplementary()) end
M.analogous = function() applyPalette(genAnalogous()) end
M.splitComplementary = function() applyPalette(genSplitComplementary()) end
M.triadic = function() applyPalette(genTriadic()) end
M.tetradic = function() applyPalette(genTetradic()) end
M.square = function() applyPalette(genSquare()) end
M.doubleSplitComplementary = function() applyPalette(genDoubleSplit()) end
M.monochromatic = function() applyPalette(genMonochromatic(9)) end
M.altMonochromatic = function() applyPalette(genAltMonochromatic()) end

M.applyComplementary = M.complementary
M.applyAnalogous = M.analogous
M.applySplitComplementary = M.splitComplementary
M.applyTriadic = M.triadic
M.applyTetradic = M.tetradic
M.applySquare = M.square
M.applyDoubleSplitComplementary = M.doubleSplitComplementary
M.applyMonochromatic = M.monochromatic
M.applyAltMonochromatic = M.altMonochromatic

return M
