function init(plugin)
    local scripts = assert(loadfile(plugin.path .. "/scripts.lua"))(plugin)
    assert(loadfile(plugin.path .. "/ui.lua"))(plugin, scripts)
end
