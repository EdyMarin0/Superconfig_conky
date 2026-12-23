local home = os.getenv('HOME')
package.path = os.getenv('HOME') .. '/.config/conky/?.lua;' .. package.path
require 'cairo'
require 'cairo_xlib'
local settings = require 'settings'
local param = require 'scripts.parameters'
local modules = require 'scripts.modules'
local icons_path = os.getenv('HOME') .. '/.config/conky/icons/'

local function draw_icon(cr, path, x, y, width, height)
    local img = cairo_image_surface_create_from_png(path)
    if cairo_surface_status(img) ~= CAIRO_STATUS_SUCCESS then
        cairo_surface_destroy(img)
    return -- missing/bad file — skip rather than crash
    end
    cairo_save(cr)
    cairo_translate(cr, x, y)
    local img_w = cairo_image_surface_get_width(img)
    local img_h = cairo_image_surface_get_height(img)
    if img_w > 0 and img_h > 0 then
        cairo_scale(cr, width / img_w, height / img_h)
    end
    cairo_set_source_surface(cr, img, 0, 0)
    cairo_paint(cr)
    cairo_restore(cr)
    cairo_surface_destroy(img)
end

local function icon_path(base_name, is_high)
    local state = is_high and 'high' or 'low'
    return icons_path .. base_name .. '_' .. state .. '_' .. settings.icon_var .. '.png'
end

local border = settings.window_border_distance

local icon_drawing = {}
    -- CPU
    icon_drawing.cpu = function(cr,position)
        local cpu_usage = tonumber(conky_parse('${cpu cpu0}')) or 0
        draw_icon(cr, icon_path('cpu', cpu_usage >= settings.cpu_threshold),border, border + position, settings.icon_width, settings.icon_height)
        local usable_width = conky_window.width - (2 * settings.window_border_distance)
        local bar_width = (usable_width - (settings.bar_gap * (settings.cpu_cores - 1))) / settings.cpu_cores
        local cpu_graph_y = position + settings.icon_height + 4 * param.line_height + param.graph_offset + settings.horizontal_line_offset
        for i = 1, settings.cpu_cores do
            local usage = tonumber(conky_parse('${cpu cpu' .. i .. '}')) or 0
            local x = settings.window_border_distance + (i - 1) * (bar_width + settings.bar_gap)

            cairo_set_source_rgba(cr, param.graph_background_rgb.r, param.graph_background_rgb.g, param.graph_background_rgb.b, param.graph_background_rgb.a)
            cairo_rectangle(cr, x, cpu_graph_y, bar_width, settings.bar_height)
            cairo_fill(cr)

            local fill_h = settings.bar_height * (usage / 100)
            cairo_set_source_rgba(cr, param.graph_rgb.r, param.graph_rgb.g, param.graph_rgb.b, param.graph_rgb.a)
            cairo_rectangle(cr, x, cpu_graph_y + (settings.bar_height - fill_h), bar_width, fill_h)
            cairo_fill(cr)
        end
    end
    -- RAM
    icon_drawing.ram = function(cr,position)
        local mem_perc = tonumber(conky_parse('${memperc}')) or 0
        draw_icon(cr, icon_path('ram', mem_perc >= settings.ram_threshold),border, border + position, settings.icon_width, settings.icon_height)
    end
    -- GPU
    icon_drawing.gpu = function(cr,position)
        local gpu_raw = conky_parse('${execi 1 nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits}')
        local gpu_util = tonumber(gpu_raw) or 0
        draw_icon(cr, icon_path('gpu', gpu_util >= settings.gpu_threshold),border, border + position, settings.icon_width, settings.icon_height)
    end
    -- Temp (CPU OR GPU over threshold)
    icon_drawing.temp = function(cr,position)
        local cpu_temp = tonumber(conky_parse('${hwmon ' .. settings.cpu_temp_sensor .. ' temp ' .. settings.cpu_temp_index .. '}')) or 0
        local gpu_temp_raw = conky_parse('${execi 1 nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits}')
        local gpu_temp = tonumber(gpu_temp_raw) or 0
        local temp_high = (cpu_temp > settings.cpu_temperature_threshold) or (gpu_temp > settings.gpu_temperature_threshold)
        draw_icon(cr, icon_path('temp', temp_high),border, border + position, settings.icon_width, settings.icon_height)
    end
    -- Drives (One icon for each drive displayed)
    icon_drawing.drives = function(cr,position)
        draw_icon(cr,icons_path .. 'drive_' .. settings.icon_var .. '.png',border, border + position,settings.icon_width, settings.icon_height)
    end
    -- Battery
    icon_drawing.battery = function(cr,position)
        local battery_perc = tonumber(conky_parse('${battery_percent '..settings.battery_id..'}'))
        draw_icon(cr, icon_path('battery', battery_perc >= settings.battery_threshold),border, border + position, settings.icon_width, settings.icon_height)

        local battery_graph_x = settings.window_border_distance + settings.icon_width + settings.icon_gap
        local battery_graph_y = border + position + (settings.icon_height - settings.battery_graph_height)//2
        local battery_perc = tonumber(conky_parse('${battery_percent '..settings.battery_id..'}'))
        cairo_set_source_rgba(cr, param.graph_background_rgb.r, param.graph_background_rgb.g, param.graph_background_rgb.b, param.graph_background_rgb.a)
        cairo_rectangle(cr, battery_graph_x, battery_graph_y, param.graph_width, settings.battery_graph_height) -- figure this out
        cairo_fill(cr)

        local battery_fill = param.graph_width * (battery_perc / 100)
        cairo_set_source_rgba(cr, param.graph_rgb.r, param.graph_rgb.g, param.graph_rgb.b, param.graph_rgb.a)
        cairo_rectangle(cr, battery_graph_x, battery_graph_y, battery_fill, settings.battery_graph_height) -- and this
        cairo_fill(cr)
    end


function conky_graphs_and_icons_modular()
    if conky_window == nil then return end
    local cs = conky_surface()
    if not cs then return end
    local cr = cairo_create(cs)
    local y = 0
    for _, name in ipairs(settings.mod) do
        if name == 'drives' then
            for d = 1, settings.number_of_drives,1 do
                local draw = icon_drawing.drives
                if draw then draw(cr,y) end
                y = y + modules.size.drives[d]
                end
        else
            local draw = icon_drawing[name]
            if draw then draw(cr, y) end
            y = y + modules.size[name]
        end
    end
    cairo_destroy(cr)
end








