local TOGGLE_BUTTON = 5
local RECOIL_ENABLED = false

local GLOBAL_SCALE = 0.75
local INTERVAL_SCALE = 1.10
local HORIZONTAL_SWAY_STEP = 1
local HORIZONTAL_SWAY_EVERY = 2

local PROFILE = {
    {duration_ms = 120, interval_ms = 12, move_y = 1},
    {duration_ms = 180, interval_ms = 11, move_y = 1},
    {duration_ms = 260, interval_ms = 10, move_y = 1},
    {duration_ms = 9999, interval_ms = 9,  move_y = 1}
}

local function get_stage(elapsed_ms)
    local sum = 0
    for i = 1, #PROFILE do
        sum = sum + PROFILE[i].duration_ms
        if elapsed_ms <= sum then
            return PROFILE[i]
        end
    end
    return PROFILE[#PROFILE]
end

local function recoil_loop()
    local start_time = GetRunningTime()
    local carry_y = 0.0
    local sway_direction = 1
    local sway_counter = 0

    local first_stage = get_stage(0)
    local first_y = math.floor(first_stage.move_y * GLOBAL_SCALE + 0.5)
    if first_y < 1 then
        first_y = 1
    end
    MoveMouseRelative(0, first_y)

    while IsMouseButtonPressed(1) do
        local elapsed = GetRunningTime() - start_time
        local stage = get_stage(elapsed)

        local interval = math.max(1, math.floor(stage.interval_ms * INTERVAL_SCALE))
        local y = stage.move_y * GLOBAL_SCALE

        carry_y = carry_y + y
        local move_y = math.floor(carry_y)
        if move_y > 0 then
            MoveMouseRelative(0, move_y)
            sway_counter = sway_counter + 1
            if sway_counter >= HORIZONTAL_SWAY_EVERY then
                MoveMouseRelative(sway_direction * HORIZONTAL_SWAY_STEP, 0)
                sway_direction = -sway_direction
                sway_counter = 0
            end
            carry_y = carry_y - move_y
        end

        Sleep(interval)
    end
end

function OnEvent(event, arg)
    if event == "PROFILE_ACTIVATED" then
        EnablePrimaryMouseButtonEvents(true)
        RECOIL_ENABLED = false
        OutputLogMessage("Recoil OFF\n")
    end

    if event == "MOUSE_BUTTON_PRESSED" and arg == TOGGLE_BUTTON then
        RECOIL_ENABLED = not RECOIL_ENABLED
        if RECOIL_ENABLED then
            OutputLogMessage("Recoil ON\n")
        else
            OutputLogMessage("Recoil OFF\n")
        end
    end

    if event == "MOUSE_BUTTON_PRESSED" and arg == 1 and RECOIL_ENABLED then
        recoil_loop()
    end
end
