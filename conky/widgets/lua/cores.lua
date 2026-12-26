--[[
  Builds the per-thread CPU bar grid at runtime.

  The original widget hardcoded four cores and scraped `sensors` output with
  fixed character offsets, so it showed blanks or wrong values on any machine
  whose core count or sensor labels differed. This counts the threads the
  kernel reports and lays them out in a 4-wide grid instead.
]]--

local CPU_COUNT = nil

local function count_threads()
    local n = 0
    local f = io.open('/proc/stat', 'r')
    if not f then return 4 end
    for line in f:lines() do
        -- "cpu0", "cpu1", ... but not the aggregate "cpu "
        if line:match('^cpu%d') then n = n + 1 end
    end
    f:close()
    return n > 0 and n or 4
end

-- Finds a CPU temperature input across Intel (coretemp), AMD (k10temp/zenpower)
-- and common laptop sensors; returns "" when the machine exposes none.
local TEMP_PATH = nil
local TEMP_DONE = false

local function find_temp()
    local names = { 'coretemp', 'k10temp', 'zenpower', 'cpu_thermal', 'acpitz' }
    for _, want in ipairs(names) do
        for i = 0, 15 do
            local base = string.format('/sys/class/hwmon/hwmon%d', i)
            local nf = io.open(base .. '/name', 'r')
            if nf then
                local nm = nf:read('*l')
                nf:close()
                if nm == want then
                    for _, t in ipairs({ 'temp1_input', 'temp2_input' }) do
                        local tf = io.open(base .. '/' .. t, 'r')
                        if tf then tf:close(); return base .. '/' .. t end
                    end
                end
            end
        end
    end
    return nil
end

function conky_cputemp()
    if not TEMP_DONE then
        TEMP_PATH = find_temp()
        TEMP_DONE = true
    end
    if not TEMP_PATH then return '' end
    local f = io.open(TEMP_PATH, 'r')
    if not f then return '' end
    local v = tonumber(f:read('*l'))
    f:close()
    if not v then return '' end
    return string.format('%d °C', math.floor(v / 1000 + 0.5))
end

function conky_cores()
    if not CPU_COUNT then
        CPU_COUNT = count_threads()
    end

    local per_row = 4
    local col_w = 58
    local out = {}
    local row = {}

    for i = 1, CPU_COUNT do
        local col = (i - 1) % per_row
        row[#row + 1] = string.format(
            '${goto %d}${font Laconic:size=8}%02d${goto %d}${color1}${cpubar cpu%d 5,36}${color}',
            col * col_w, i, col * col_w + 16, i)
        if col == per_row - 1 or i == CPU_COUNT then
            out[#out + 1] = '${voffset 1}' .. table.concat(row)
            row = {}
        end
    end

    return table.concat(out, '\n')
end
