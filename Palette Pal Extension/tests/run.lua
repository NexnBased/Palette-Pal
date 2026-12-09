local sep = package.config:sub(1, 1)
local script_path = (arg and arg[0]) or "tests/run.lua"
local tests_dir = script_path:match("^(.*)" .. sep .. "[^" .. sep .. "]+$") or "."
package.path = tests_dir .. "/?.lua;" .. package.path

local mock = require("mock_aseprite")
local scripts_path = tests_dir .. sep .. ".." .. sep .. "scripts.lua"

local function load_scripts() return assert(loadfile(scripts_path))() end

local specs = {
  { "color_conversion", require("spec.color_conversion_spec") },
  { "harmony",          require("spec.harmony_spec") },
  { "monochromatic",    require("spec.monochromatic_spec") },
  { "commands",         require("spec.commands_spec") },
  { "init",             require("spec.init_spec") },
}

local total, passed, failed = 0, 0, 0
local failures = {}

for _, spec in ipairs(specs) do
  local name, tests = spec[1], spec[2]
  print("\n" .. name)
  print(string.rep("=", #name))
  for _, test in ipairs(tests) do
    total = total + 1
    mock.install()
    local scripts = load_scripts()
    local ok, err = pcall(test.fn, mock, scripts)
    if ok then
      passed = passed + 1
      print("  ok   " .. test.name)
    else
      failed = failed + 1
      table.insert(failures, { spec = name, test = test.name, err = tostring(err) })
      print("  FAIL " .. test.name)
      print("       " .. tostring(err):gsub("\n", "\n       "))
    end
  end
end

print("\n" .. string.rep("=", 40))
print(string.format("%d tests, %d passed, %d failed", total, passed, failed))

if failed > 0 then
  print("\nFailures:")
  for _, f in ipairs(failures) do
    print(string.format("  [%s] %s: %s", f.spec, f.test, f.err))
  end
  os.exit(1)
end
