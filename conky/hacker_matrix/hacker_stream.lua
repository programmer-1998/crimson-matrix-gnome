--[[
  Hacker Code Stream — Ruby Red Edition — Crimson Matrix GNOME Edition
  Renders staggered vertical columns of programming & hacker tokens
  along the left 10% (x: 0..192) and right 10% (x: 1728..1920) corridors
  from top to bottom, with zero overlap inside the wallpaper text box
  (x: 105..925, y: 445..745) or any Conky widgets.
]]--

require 'cairo'

local DT = 0.04 -- Matches update_interval in conky.conf (25 FPS)
local FONT_FAMILY = "JetBrains Mono"

-- Hard exclusion box matching user's wallpaper text box (screen coordinates)
local EXCLUDE_X0, EXCLUDE_X1 = 105, 925
local EXCLUDE_Y0, EXCLUDE_Y1 = 445, 745

-- Exact tokens requested, weighted so compact glyphs lead cleanly
local SYMBOLS = { "0", "1", "</>", "#", "{}", "[]", "=>", "0x" }
local KEYWORDS = { "git", "sudo", "const", "return", "fn()", "async", "void" }

-- Vivid Ruby Red palette (RGB 0..1) for crisp visibility on dark wallpaper
local COL_HEAD_CORE   = { 1.00, 0.95, 0.96 } -- Crisp glowing white-pink core (#FFF2F5)
local COL_HEAD_BRIGHT = { 1.00, 0.38, 0.40 } -- Bright glowing red (#FF6166)
local COL_HEAD_GLOW   = { 1.00, 0.14, 0.20 } -- Neon crimson halo (#FF2433)
local COL_RUBY_1      = { 0.960, 0.145, 0.190 } -- #f52530
local COL_RUBY_2      = { 0.840, 0.118, 0.165 } -- #d61e2a
local COL_RUBY_3      = { 0.580, 0.075, 0.110 } -- #94131c
local COL_RUBY_4      = { 0.300, 0.038, 0.058 } -- #4d0a0f

local engines = {}

local function pick_token()
    if math.random() < 0.66 then
        return SYMBOLS[math.random(1, #SYMBOLS)]
    end
    return KEYWORDS[math.random(1, #KEYWORDS)]
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

local function lerp_color(c1, c2, t)
    return lerp(c1[1], c2[1], t),
           lerp(c1[2], c2[2], t),
           lerp(c1[3], c2[3], t)
end

-- Gradient across trail: 0.0 = just behind head, 1.0 = tail tip
local function trail_color(u)
    if u < 0.33 then
        return lerp_color(COL_RUBY_1, COL_RUBY_2, u / 0.33)
    elseif u < 0.68 then
        return lerp_color(COL_RUBY_2, COL_RUBY_3, (u - 0.33) / 0.35)
    else
        return lerp_color(COL_RUBY_3, COL_RUBY_4, (u - 0.68) / 0.32)
    end
end

local function get_text_metrics(state, cr, text, font_size)
    local key = font_size .. ":" .. text
    local cached = state.extents_cache[key]
    if cached then
        return cached
    end
    local ext = cairo_text_extents_t:create()
    tolua.takeownership(ext)
    cairo_text_extents(cr, text, ext)
    local info = {
        dx = -(ext.width * 0.5 + ext.x_bearing),
        half_w = ext.width * 0.5,
    }
    state.extents_cache[key] = info
    return info
end

local function reset_column(col, initial_stagger)
    local n = col.num_rows
    col.tokens = {}
    for r = 1, n do
        col.tokens[r] = pick_token()
    end

    col.head_pos = 0.0
    col.tail_pos = 0.0
    col.stop_row = math.min(n, math.max(5, math.floor(n * (0.84 + math.random() * 0.16))))
    local min_len = math.max(4, math.floor(n * 0.34))
    local max_len = math.max(min_len + 2, math.floor(n * 0.60))
    col.stream_len = math.random(min_len, max_len)

    -- Staggered speeds (rows per second)
    local base_speed = col.depth == 1 and 9.0 or 6.5
    col.speed = base_speed + math.random() * 5.5
    col.tail_speed = col.speed * (0.95 + math.random() * 0.22)

    if initial_stagger then
        -- Pre-warm ~65% of columns mid-flight so the left/right edges are immediately visible
        if math.random() < 0.65 then
            col.wait_timer = 0.0
            local pre = math.random() * (col.stop_row * 0.75)
            col.head_pos = pre
            if pre >= col.stream_len then
                col.tail_pos = pre - col.stream_len
            end
        else
            col.wait_timer = math.random() * 1.5
        end
    else
        col.wait_timer = 0.15 + math.random() * 1.15
    end
    col.head_stopped = false
    col.glitch_tick = 0
end

-- Screen-space coordinates mapped into window (gap_x = 0, gap_y = 42, 1920x990):
-- Left 10% zone  (screen x: 0..192; L1-L3 strictly < x=105, L4 split around red rectangle y:445..745)
local LEFT_SPECS = {
    { x = 26,   y0 = 56,  y1 = 1020, row_h = 21, size = 11, depth = 2 },
    { x = 66,   y0 = 62,  y1 = 1030, row_h = 22, size = 13, depth = 1 },
    { x = 92,   y0 = 58,  y1 = 1018, row_h = 20, size = 10, depth = 2 },
    { x = 158,  y0 = 56,  y1 = 432,  row_h = 21, size = 12, depth = 1 },
    { x = 158,  y0 = 762, y1 = 1020, row_h = 21, size = 12, depth = 1 },
}

-- Center columns: upper-center above bio box (y < 470) & center-right corridor (x > 930, left of portrait)
local CENTER_SPECS = {
    { x = 746,  y0 = 56, y1 = 432, row_h = 21, size = 11, depth = 2 },
    { x = 810,  y0 = 58, y1 = 432, row_h = 22, size = 13, depth = 1 },
    { x = 872,  y0 = 56, y1 = 432, row_h = 20, size = 10, depth = 2 },
    { x = 955,  y0 = 58, y1 = 815, row_h = 22, size = 13, depth = 1 },
    { x = 1010, y0 = 66, y1 = 815, row_h = 20, size = 10, depth = 2 },
    { x = 1065, y0 = 56, y1 = 815, row_h = 21, size = 12, depth = 1 },
    { x = 1118, y0 = 62, y1 = 815, row_h = 21, size = 11, depth = 2 },
}

-- Right 10% zone (screen x: 1728..1920)
local RIGHT_SPECS = {
    { x = 1752, y0 = 56,  y1 = 1020, row_h = 21, size = 11, depth = 2 },
    { x = 1796, y0 = 58,  y1 = 1026, row_h = 22, size = 13, depth = 1 },
    { x = 1840, y0 = 66,  y1 = 1006, row_h = 20, size = 10, depth = 2 },
    { x = 1884, y0 = 56,  y1 = 1024, row_h = 22, size = 12, depth = 1 },
}

local function build_specs(mode)
    local list = {}
    if mode == "left" or mode == "both" then
        for _, s in ipairs(LEFT_SPECS) do table.insert(list, s) end
    end
    if mode == "both" then
        for _, s in ipairs(CENTER_SPECS) do table.insert(list, s) end
    end
    if mode == "right" or mode == "both" then
        for _, s in ipairs(RIGHT_SPECS) do table.insert(list, s) end
    end
    return list
end

local function init_engine(mode, win_x, win_y)
    math.randomseed(os.time() + (mode == "right" and 7919 or 0))
    local state = {
        initialized = true,
        win_x = win_x,
        win_y = win_y,
        columns = {},
        extents_cache = {},
    }

    for _, s in ipairs(build_specs(mode)) do
        local num_rows = math.floor((s.y1 - s.y0) / s.row_h)
        local col = {
            screen_x = s.x,
            screen_y0 = s.y0,
            x = s.x - win_x,
            y0 = s.y0 - win_y,
            row_h = s.row_h,
            font_size = s.size,
            depth = s.depth,
            num_rows = num_rows,
            alpha_scale = (s.depth == 1) and 0.98 or 0.65,
        }
        reset_column(col, true)
        table.insert(state.columns, col)
    end

    engines[mode] = state
    return state
end

local function step_column(col)
    if col.wait_timer > 0 then
        col.wait_timer = col.wait_timer - DT
        return
    end

    if not col.head_stopped then
        col.head_pos = col.head_pos + col.speed * DT
        if col.head_pos >= col.stop_row then
            col.head_pos = col.stop_row
            col.head_stopped = true
        end
    end

    -- Start dissolving row-by-row from top BEFORE head reaches bottom
    if col.head_pos >= col.stream_len or col.head_stopped then
        col.tail_pos = col.tail_pos + col.tail_speed * DT
    end

    -- Subtle live token flicker on the active head row
    col.glitch_tick = col.glitch_tick + 1
    if not col.head_stopped and (col.glitch_tick % 3 == 0) then
        local h_idx = math.floor(col.head_pos)
        if h_idx >= 1 and h_idx <= col.num_rows and math.random() < 0.45 then
            col.tokens[h_idx] = pick_token()
        end
    end

    if col.tail_pos > col.head_pos + 1.5 then
        reset_column(col, false)
    end
end

local function in_excluded_rect(screen_cx, screen_by, half_w, font_size)
    local gx0 = screen_cx - half_w
    local gx1 = screen_cx + half_w
    local gy0 = screen_by - font_size
    local gy1 = screen_by + 4
    return gx1 > EXCLUDE_X0 and gx0 < EXCLUDE_X1 and gy1 > EXCLUDE_Y0 and gy0 < EXCLUDE_Y1
end

local function draw_column(state, cr, col)
    if col.wait_timer > 0 then return end

    cairo_select_font_face(cr, FONT_FAMILY, CAIRO_FONT_SLANT_NORMAL,
        col.depth == 1 and CAIRO_FONT_WEIGHT_BOLD or CAIRO_FONT_WEIGHT_NORMAL)
    cairo_set_font_size(cr, col.font_size)

    local first_row = math.max(1, math.floor(col.tail_pos))
    local last_row = math.min(col.num_rows, math.ceil(col.head_pos))
    if first_row > last_row then return end

    local active_span = math.max(1.0, col.head_pos - col.tail_pos)
    local head_idx = math.floor(col.head_pos)

    for r = first_row, last_row do
        local appear = math.min(1.0, math.max(0.0, col.head_pos - (r - 1)))
        local dissolve = math.min(1.0, math.max(0.0, (r - col.tail_pos) / 2.2))
        local alpha = appear * dissolve * col.alpha_scale

        if alpha > 0.02 then
            local tok = col.tokens[r]
            local m = get_text_metrics(state, cr, tok, col.font_size)
            local px = col.x + m.dx
            local py = col.y0 + (r - 1) * col.row_h
            local screen_by = col.screen_y0 + (r - 1) * col.row_h

            if not in_excluded_rect(col.screen_x, screen_by, m.half_w, col.font_size) then
                local is_head = (not col.head_stopped) and (r == head_idx)
                if is_head then
                    if col.depth == 1 then
                        cairo_set_source_rgba(cr, COL_HEAD_GLOW[1], COL_HEAD_GLOW[2], COL_HEAD_GLOW[3], alpha * 0.36)
                        cairo_move_to(cr, px - 1, py)
                        cairo_show_text(cr, tok)
                        cairo_move_to(cr, px + 1, py)
                        cairo_show_text(cr, tok)
                        cairo_move_to(cr, px, py - 1)
                        cairo_show_text(cr, tok)
                        cairo_move_to(cr, px, py + 1)
                        cairo_show_text(cr, tok)

                        cairo_set_source_rgba(cr, COL_HEAD_CORE[1], COL_HEAD_CORE[2], COL_HEAD_CORE[3], alpha)
                    else
                        cairo_set_source_rgba(cr, COL_HEAD_BRIGHT[1], COL_HEAD_BRIGHT[2], COL_HEAD_BRIGHT[3], alpha)
                    end
                    cairo_move_to(cr, px, py)
                    cairo_show_text(cr, tok)
                else
                    local u = math.min(1.0, math.max(0.0, (col.head_pos - r) / active_span))
                    local cr_r, cr_g, cr_b = trail_color(u)
                    cairo_set_source_rgba(cr, cr_r, cr_g, cr_b, alpha * (1.0 - 0.20 * u))
                    cairo_move_to(cr, px, py)
                    cairo_show_text(cr, tok)
                end
            end
        end
    end
end

local function render_mode(mode, win_x, win_y)
    -- Window is not mapped yet on the first frames after login; bail out but
    -- keep no half-built state, so the engine builds once the real size exists.
    if conky_window == nil or conky_window.width == 0 or conky_window.height == 0 then
        engines[mode] = nil
        return
    end
    local state = engines[mode]
    -- Rebuild when the compositor hands us a different surface size than the
    -- one the columns were laid out for (login resize, monitor change).
    if state and (state.win_w ~= conky_window.width or state.win_h ~= conky_window.height) then
        state = nil
        engines[mode] = nil
    end
    if not state then
        state = init_engine(mode, win_x, win_y)
        state.win_w = conky_window.width
        state.win_h = conky_window.height
    end

    local cs = cairo_xlib_surface_create(
        conky_window.display,
        conky_window.drawable,
        conky_window.visual,
        conky_window.width,
        conky_window.height
    )
    local cr = cairo_create(cs)

    for i = 1, #state.columns do
        local col = state.columns[i]
        step_column(col)
        draw_column(state, cr, col)
    end

    cairo_destroy(cr)
    cairo_surface_destroy(cs)
end

-- Single full-width window (gap_x = 0, gap_y = 42, 1920x990)
function conky_hacker_stream()
    render_mode("both", 0, 42)
end

-- Dual compact windows: left (gap_x = 0, gap_y = 42) & right (gap_x = 1720, gap_y = 42)
function conky_hacker_left()
    render_mode("left", 0, 42)
end

function conky_hacker_right()
    render_mode("right", 1720, 42)
end
