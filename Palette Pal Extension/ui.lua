local scripts = dofile(plugin.path .. "/scripts.lua")
local dialog = Dialog { title = "Palette Pal", onclose = function() end }

local function section(title)
    dialog:newrow { always = true }
    dialog:label { text = "— " .. title .. " —" }
    dialog:newrow { always = true }
end

local function button(id, text, fn)
    dialog:button { id = id, text = text, onclick = fn }
    dialog:newrow { always = true }
end

local function refreshPreview()
    local c = app.fgColor
    dialog:modify {
        id = "preview",
        text = string.format("FG: #%02X%02X%02X",
            c.red, c.green, c.blue),
    }
end

dialog:label { id = "preview", text = "FG: …" }
dialog:newrow { always = true }

section("Inversion")
button("FGInvert", "Invert Foreground", cmdInvertFG)
button("BGInvert", "Invert Background", cmdInvertBG)

section("Harmonies")
button("Complementary", "Complementary", cmdComplementary)
button("Analogous", "Analogous", cmdAnalogous)
button("Split", "Split-Complementary", cmdSplit)
button("Triadic", "Triadic", cmdTriadic)
button("Tetradic", "Tetradic (Rectangle)", cmdTetradic)
button("Square", "Square", cmdSquare)
button("DoubleSplit", "Double-Split", cmdDoubleSplit)

section("Monochromatic")
button("Mono", "Monochromatic (HSL ramp)", cmdMono)
button("AltMono", "Alternative Monochromatic", cmdAltMono)

section("Utilities")
button("CopyHex", "Copy Palette as Hex", copyPaletteHex)

dialog:onShow(refreshPreview)
plugin:newCommand {
    id      = "PalettePalDialog",
    title   = "Palette Pal: Open Dialog",
    group   = "Palette Pal",
    onclick = function() dialog:show { wait = false } end,
}
