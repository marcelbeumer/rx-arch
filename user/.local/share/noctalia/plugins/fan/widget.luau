-- Fan RPM bar widget: propeller glyph + fan speed from rx-fan-rpm.
local CMD = "/home/robotx/.local/share/rx/bin/rx-fan-rpm"

function update()
  noctalia.setUpdateInterval(3000)
  barWidget.setGlyph("propeller")
  noctalia.runAsync(CMD, function(result)
    if result.exitCode == 0 then
      barWidget.setText((result.stdout:gsub("%s+$", "")))
    else
      barWidget.setText("n/a")
    end
  end)
end
