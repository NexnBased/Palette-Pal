local pluginArg, scriptsArg = ...
local plugin = pluginArg or _G.plugin
local scripts = scriptsArg or (plugin and dofile(plugin.path .. "/scripts.lua"))

local dlg

local function refreshPreview()
    local c = app.fgColor
    dlg:modify { id = "hexLabel",
        text = string.format("FG: #%02X%02X%02X", c.red, c.green, c.blue) }
end

local function section(title)
    dlg:newrow()
    dlg:label { text = "-- " .. title .. " --" }
    dlg:newrow()
end

local function btn(text, fn)
    dlg:button { text = text, onclick = function()
        fn(); refreshPreview()
    end }
    dlg:newrow()
end

local function buildDialog()
    if not scripts then return false end
    dlg = Dialog { title = "Palette Pal",
        onclose = function() dlg = nil end }
    if not dlg then return false end

    dlg:label { id = "hexLabel", text = "FG: #------" }
    dlg:newrow()

    section("Inversion")
    btn("Invert Foreground", scripts.InvertFG)
    btn("Invert Background", scripts.InvertBG)

    section("Harmonies")
    btn("Complementary", scripts.applyComplementary)
    btn("Analogous", scripts.applyAnalogous)
    btn("Split-Complementary", scripts.applySplitComplementary)
    btn("Triadic", scripts.applyTriadic)
    btn("Tetradic (Rectangle)", scripts.applyTetradic)
    btn("Square", scripts.applySquare)
    btn("Double-Split", scripts.applyDoubleSplitComplementary)

    section("Monochromatic")
    btn("Monochromatic (HSL ramp)", scripts.applyMonochromatic)
    btn("Alternative Monochromatic", scripts.applyAltMonochromatic)

    section("Utilities")
    btn("Copy Palette as Hex", scripts.copyPaletteHex)
    btn("Export Palette as .gpl", scripts.exportGpl)

    return true
end

local function showDialog()
    if not dlg and not buildDialog() then return end
    dlg:show { wait = false }
    refreshPreview()
end

if plugin then
    plugin:newCommand {
        id = "PalettePalDialog",
        title = "Palette Pal: Open Dialog",
        group = "palette_pal",
        onclick = showDialog,
    }
end

return showDialog
