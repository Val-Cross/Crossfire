--[[
    Crossfire - timed server restart

    Warns players, saves the campaign and restarts the mission after a fixed
    mission time (default 6 hours).

    USE
    - Built from source: this file is part of tools/insertion_order.py.
    - Ready-made .miz: add a "DO SCRIPT FILE" action with this file in a mission
      start trigger that also loads the Crossfire script.

    SETTING
    Config.server.restart_interval (seconds)
    Missing = 6 hours. 0 = off. Values under 10 minutes are raised to 10 minutes.

    The restart uses the same MISSIONEND user flag as Crossfire's own reset, so
    the .miz needs its restart trigger. Mission time does not advance while a
    dedicated server is paused.
]]
-- written as an "if" block: a second "(function() ... end)()" directly after the one in
-- Localization.lua is a syntax error in the compiled single-file script
if not (CrossfireTimedRestart and CrossfireTimedRestart.installed) then
    local R = {
        installed = true,
        default_interval = 6 * 60 * 60,
        minimum_interval = 10 * 60,
        -- (seconds) delay before reading Config, so the mission and any
        -- config.json override are loaded first
        start_delay = 15,
        -- (seconds) how long to wait before reporting that the restart did not happen
        check_delay = 60,
        warning_minutes = { 30, 15, 5, 1 },
    }
    CrossfireTimedRestart = R

    local function log(message)
        if env and env.info then env.info("[Crossfire timed restart] " .. message) end
    end

    ---@return number seconds, 0 when the timed restart is off
    function R.getInterval()
        local value = Config and Config.server and Config.server.restart_interval
        if type(value) ~= "number" then return R.default_interval end
        if value <= 0 then return 0 end
        return math.max(value, R.minimum_interval)
    end

    local function warn(minutes)
        if MISSION_ENDED then return end
        local unit = minutes == 1 and " minute" or " minutes"
        trigger.action.outText("Server restart in " .. minutes .. unit .. ". Land to claim your XP.", 20)
    end

    local function save()
        if not (PersistenceManager and PersistenceManager.enabled) then return false end
        local ok, err = pcall(function()
            PersistenceManager:saveMissionToFile()
            PersistenceManager:saveUserDataToFile()
        end)
        if not ok then log("save failed, the last auto-save will be used: " .. tostring(err)) end
        return ok
    end

    function R.restart()
        -- a finished campaign has its own reset; saving here would bring the old campaign back
        if MISSION_ENDED then
            log("campaign already ended, timed restart skipped")
            return
        end

        if save() then
            trigger.action.outText("Saving the campaign. Server restarting now.", 20)
        else
            trigger.action.outText("Server restarting now.", 20)
        end

        log("restarting the mission")
        trigger.action.setUserFlag("MISSIONEND", 10)

        timer.scheduleFunction(function()
            log("the mission did not restart: check the MISSIONEND trigger in the .miz")
        end, nil, timer.getTime() + R.check_delay)
    end

    local function start()
        local interval = R.getInterval()
        if interval == 0 then
            log("off (restart_interval = 0)")
            return
        end

        local now = timer.getTime()
        for _, minutes in ipairs(R.warning_minutes) do
            local at = interval - minutes * 60
            if at > now then
                timer.scheduleFunction(function() warn(minutes) end, nil, at)
            end
        end
        timer.scheduleFunction(function() R.restart() end, nil, interval)
        log("restart scheduled at mission time " .. interval .. " s")
    end

    timer.scheduleFunction(function() start() end, nil, timer.getTime() + R.start_delay)
end
