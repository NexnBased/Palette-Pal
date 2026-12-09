local function extension_dir()
  local source = debug.getinfo(1, "S").source:sub(2)
  local spec_dir = assert(source:match("^(.*)[/\\][^/\\]+$"))
  return spec_dir .. "/../.."
end

local function make_plugin(path, commands)
  return setmetatable({}, {
    __index = function(_, key)
      if key == "path" then return path end
      if key == "newCommand" then
        return function(_, opts) commands[opts.id] = opts end
      end
      error("Field " .. tostring(key) .. " does not exist")
    end,
    __newindex = function(_, key)
      error("Cannot set field " .. tostring(key))
    end,
  })
end

return {
  {
    name = "init.lua evaluates with no global plugin and init(plugin) registers commands",
    fn = function()
      local commands = {}
      local dir = extension_dir()
      local plugin = make_plugin(dir, commands)
      _G.plugin = nil
      _G.init = nil
      assert(loadfile(dir .. "/init.lua"))()
      assert(type(_G.init) == "function",
        "init.lua must define a global init(plugin) function")
      _G.init(plugin)
      assert(commands.InvertForegroundColour, "missing command: InvertForegroundColour")
      assert(commands.ExportGpl, "missing command: ExportGpl")
      assert(commands.PalettePalDialog, "missing command: PalettePalDialog")
      assert(_G.plugin == nil, "init(plugin) must not set a global plugin")
      _G.init = nil
    end,
  },
}
