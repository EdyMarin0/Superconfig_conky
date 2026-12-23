--==================================
--
-- Superconfig_conky Modules
--
-- For version 1.0
--
-- Creator: Edy Marin
--
--==================================

local param = require 'scripts.parameters'
local settings = require 'settings'
local module = {}
module.size={}

module.cpu = [[
#======= CPU ========
${voffset ]]..(param.graph_offset-param.line_height)..[[}
${offset ]]..(settings.icon_width  + settings.icon_gap)..[[}${cpugraph cpu0 ]]..settings.low_color..' '..settings.high_color..[[ -t}
${voffset ]]..settings.horizontal_line_offset..[[}${color2}${hr ]]..settings.horizontal_line_thickness..' '..settings.window_width..[[}${color}
Total CPU usage:${alignr}${cpu cpu0}%
${voffset ]]..(settings.bar_height)..[[}
]]

module.size.cpu = settings.icon_height + 4 * param.line_height + settings.bar_height + param.graph_offset + settings.horizontal_line_offset

module.ram = [[
#======= RAM ========
${voffset ]]..(param.graph_offset-param.line_height)..[[}
${offset ]]..(settings.icon_width  + settings.icon_gap)..[[}${memgraph ]]..settings.low_color..' '..settings.high_color..[[ -t}
${voffset ]]..settings.horizontal_line_offset..[[}${color2}${hr ]]..settings.horizontal_line_thickness..' '..settings.window_width..[[}${color}
Used:${alignc}${mem} / ${memmax}${alignr}${memperc}%

]]

module.size.ram = settings.icon_height + 4 * param.line_height + param.graph_offset + settings.horizontal_line_offset

module.gpu = [[
#======= GPU ========
${voffset ]]..(param.graph_offset-param.line_height)..[[}
${offset ]]..(settings.icon_width  + settings.icon_gap)..[[}${execgraph "nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits" ]]..settings.low_color..' '..settings.high_color..[[ -t}
${voffset ]]..settings.horizontal_line_offset..[[}${color2}${hr ]]..settings.horizontal_line_thickness..' '..settings.window_width..[[}${color}
Total GPU usage:${alignr}${lua_parse gpu_util}%
VRAM:${alignc}${lua_parse gpu_mem_used} GiB / ${lua_parse gpu_mem_total} GiB${alignr}${lua_parse gpu_mem_perc}%

]]

module.size.gpu = settings.icon_height + 5 * param.line_height + param.graph_offset + settings.horizontal_line_offset

module.temp = [[
#======= Temp ========
${voffset ]]..(param.graph_offset-param.line_height)..[[}
${offset ]]..(settings.icon_width  + settings.icon_gap)..[[}${execgraph "sensors ]]..settings.cpu_temp_chip..[[ | grep -m1 -oP ']]..settings.cpu_temp_label..[[:\s*\+\K[0-9.]+'" ]]..param.graph_height..','..param.graph_half_width..' '..settings.low_color..' '..settings.high_color..[[ -t}\
${offset ]]..settings.graph_gap..[[}${execgraph "nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits" ]]..param.graph_height..','..param.graph_half_width..' '..settings.low_color..' '..settings.high_color..[[ -t}
${voffset ]]..settings.horizontal_line_offset..[[}${color2}${hr ]]..settings.horizontal_line_thickness..' '..settings.window_width..[[}${color}
CPU Temp:${alignr}${hwmon ]]..settings.cpu_temp_sensor..' temp '..settings.cpu_temp_index..[[}°C
GPU Temp:${alignr}${lua_parse gpu_temp}°C

]]

module.size.temp = settings.icon_height + 5 * param.line_height + param.graph_offset + settings.horizontal_line_offset

module.fans = [[
#======= Fans ========
${voffset ]]..settings.horizontal_line_offset..[[}${color2}${hr ]]..settings.horizontal_line_thickness..' '..settings.window_width..[[}${color}
CPU Fan:${alignr}${hwmon ]]..settings.fan_chip..[[ fan ]]..settings.cpu_fan_id..[[} RPM
GPU Fan:${alignr}${hwmon ]]..settings.fan_chip..[[ fan ]]..settings.gpu_fan_id..[[} RPM

]]

module.size.fans = 4 * param.line_height + settings.horizontal_line_offset

module.drives={}
module.size.drives={}

for i=1, settings.number_of_drives, 1 do
module.drives[i] = [[
#== Drive 1 ==
${voffset ]]..(param.graph_offset-param.line_height)..[[}
${offset ]]..(settings.icon_width  + settings.icon_gap)..[[}${diskiograph_write ]]..settings.drive_name[i]..' '..param.graph_height..','..param.graph_half_width..' '..settings.low_color..' '..settings.high_color..[[ -t}\
${offset ]]..settings.graph_gap..[[}${diskiograph_read ]]..settings.drive_name[i]..' '..param.graph_height..','..param.graph_half_width..' '..settings.low_color..' '..settings.high_color..[[ -t}
${voffset ]]..settings.horizontal_line_offset..[[}${color2}${hr ]]..settings.horizontal_line_thickness..' '..settings.window_width..[[}${color}
Storage:${alignc}${fs_used ]]..settings.drive_path[i]..[[} / ${fs_size ]]..settings.drive_path[i]..[[}${alignr}${fs_used_perc ]]..settings.drive_path[i]..[[}%
I/O:${alignr}${diskio_write ]]..settings.drive_name[i]..[[} / ${diskio_read ]]..settings.drive_name[i]..[[}

]]

module.size.drives[i] = settings.icon_height + 5 * param.line_height + param.graph_offset + settings.horizontal_line_offset

end



module.battery = [[
#======= Battery Info ========
${voffset ]]..(settings.icon_height + param.graph_offset)..[[}
${voffset ]]..settings.horizontal_line_offset..[[}${color2}${hr ]]..settings.horizontal_line_thickness..' '..settings.window_width..[[}${color}
${if_match "${battery_status ]]..settings.battery_id..[[}" == "unknown"}\
Stand-by:${alignr}${battery_percent ]]..settings.battery_id..[[}%\
${else}\
${startcase ${battery_status ]]..settings.battery_id..[[}}:${alignr}${battery_percent ]]..settings.battery_id..[[}%\
${endif}

]]

module.size.battery = settings.icon_height + 4 * param.line_height + param.graph_offset + settings.horizontal_line_offset

module.ending = [[
#======== Removing last line ===========
${voffset ]].. -2*param.line_height..[[}
]]

module.list=''

for i,module_name in ipairs(settings.mod) do
    if module_name == 'drives' then
        for d = 1, settings.number_of_drives,1 do
            module.list = module.list..module.drives[d]
        end
    else
        module.list = module.list..module[module_name]
    end
end
module.list=module.list..module.ending

return module

