local icons = require("icons")
local sysmon = require("helpers.sysmon")

-- 内存占用% = 100 − memory_pressure 的 free%（sys_load 直接读同一个 sysctl kern.memorystatus_level）
local memory = sysmon.graph("widgets.memory", icons.memory)

sysmon.watch(memory, function(env)
  local load = tonumber(env.mem)
  if load then
    sysmon.show(memory, load, 75, 90)
  else
    sysmon.idle(memory)
  end
end)

memory:subscribe("mouse.clicked", function()
  sbar.exec("open -a 'Activity Monitor'")
end)

return memory
