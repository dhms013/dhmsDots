-- Load the Hyprland Lua config with a recording stand-in for the `hl` API and
-- print what it sets, one tab-separated line per item:
--   bind <keys> <description>   env <name> <value>   monitor <output> <position>
local function any()
  return setmetatable({}, { __index = function() return any() end, __call = function() return any() end })
end

local function print_monitor(rule)
  print("monitor", rule.output, rule.position or "")
end

hl = setmetatable({
  bind = function(keys, _, options)
    print("bind", (keys:gsub("%s", ""):upper()), options and options.description or "")
  end,
  env = function(name, value) print("env", name, value) end,
  monitor = print_monitor,
  get_monitors = function() return {} end,
}, { __index = function() return any() end })

dofile(arg[1])
