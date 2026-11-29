---@class CrossfireIADS
--- Smart air defence for both coalitions, built on MOOSE MANTIS (MOOSE must be loaded before this script).
--- MANTIS keeps the campaign's SAM batteries silent until the early warning network sees an enemy aircraft in
--- range, and shuts down radars that are attacked with anti-radiation missiles. This module feeds it the groups
--- the campaign spawns and covers the cases MANTIS does not handle in a dynamic campaign:
---   * a battery outside the cover of a friendly early warning radar or AWACS keeps its own radar on
---   * a battery that has an enemy aircraft close by and in line of sight switches itself on
---   * destroyed and respawned groups (capture, level change, reinforcement, player built batteries) are tracked
---   * if MANTIS stops working, every battery is switched back on and behaves like an unmanaged one
--- Short range air defence that travels with ground forces is not managed.
CrossfireIADS = {}

do

    local DEFAULTS = {
        enabled = true,
        manage_player_sams = true,  -- player built Hawk / NASAMS / Patriot batteries and FPS-117 radars
        detection_interval = 10,    -- seconds between detection and engagement checks
        ew_coverage_km = 100,       -- an early warning radar covers batteries up to this distance
        awacs_coverage_km = 200,    -- same for an airborne AWACS
        self_defence_km = 15,       -- enemy aircraft this close and in line of sight wake a battery up
    }

    local START_DELAY = 10          -- seconds after mission start
    local WATCH_INTERVAL = 10       -- seconds between housekeeping runs
    local MAST_HEIGHT = 15          -- metres above ground used for the line of sight check
    local TIMER_KEEP = 300          -- seconds a finished MOOSE timer is kept before it is removed

    local PREFIX = {
        [coalition.side.BLUE] = { SAM = "IADSBSAM", EWR = "IADSBEWR", name = "blue" },
        [coalition.side.RED]  = { SAM = "IADSRSAM", EWR = "IADSREWR", name = "red" },
    }

    local PLAYER_SAM_TYPES = {
        ["Hawk ln"] = true, ["Hawk tr"] = true, ["Hawk sr"] = true, ["Hawk pcp"] = true, ["Hawk cwar"] = true,
        ["NASAMS_LN_C"] = true, ["NASAMS_Radar_MPQ64F1"] = true, ["NASAMS_Command_Post"] = true,
        ["Patriot ln"] = true, ["Patriot str"] = true, ["Patriot ECS"] = true, ["Patriot AMG"] = true,
        ["S-300PS 5P85C ln"] = true, ["S-300PS 40B6M tr"] = true, ["S-300PS 64H6E sr"] = true,
        ["S-300PS 54K6 cp"] = true, ["S-300PS 40B6MD sr"] = true,
        ["SA-11 Buk LN 9A310M1"] = true, ["SA-11 Buk SR 9S18M1"] = true, ["SA-11 Buk CC 9S470M1"] = true,
        ["Kub 2P25 ln"] = true, ["Kub 1S91 str"] = true,
        ["S_75M_Volhov"] = true, ["SNR_75V"] = true,
        ["5p73 s-125 ln"] = true, ["snr s-125 tr"] = true, ["p-19 s-125 sr"] = true,
    }
    local PLAYER_EWR_TYPES = { ["FPS-117"] = true, ["55G6 EWR"] = true, ["1L13 EWR"] = true }

    -- unit type prefix -> MANTIS data entry. MANTIS guesses the system from unit attributes and can take a battery
    -- for a gun (2 km reach), so the system of every battery the campaign or a player can field is named here.
    local SYSTEMS = {
        { "Patriot", "Patriot" }, { "Hawk ", "Hawk" }, { "NASAMS_", "NASAMS" }, { "CHAP_IRISTSLM", "IRIS-T SLM" },
        { "rapier_", "Rapier" }, { "S-300PS", "SA-10" }, { "SNR_75V", "SA-2" }, { "S_75M_Volhov", "SA-2" },
        { "snr s-125 tr", "SA-3" }, { "5p73 s-125 ln", "SA-3" }, { "Kub ", "SA-6" }, { "SA-11 Buk", "SA-11" },
        { "Tor 9A331", "SA-15" }, { "CHAP_TorM2", "Tor M2" }, { "Osa 9A33", "SA-8" },
    }

    CrossfireIADS.sides = {}

    local function log(level, text)
        local message = "[IADS] " .. text
        if MissionLogger and MissionLogger[level] then
            MissionLogger[level](MissionLogger, message)
        else
            env.info(message)
        end
    end

    --- Setting from Config.iads, with a default for server config files written before this module existed.
    ---@param key string
    function CrossfireIADS.setting(key)
        local user = Config and Config.iads
        local value = user and user[key]
        if type(value) ~= type(DEFAULTS[key]) then return DEFAULTS[key] end
        if key == "detection_interval" and value < 5 then return 5 end
        return value
    end

    --- Name tag that puts a spawned group under MANTIS control.
    ---@param side number coalition.side
    ---@param kind string "SAM" or "EWR"
    ---@return string
    function CrossfireIADS.tag(side, kind)
        if not CrossfireIADS.setting("enabled") or not PREFIX[side] then return "" end
        return PREFIX[side][kind] .. " "
    end

    local function hasTag(name)
        for _, p in pairs(PREFIX) do
            if string.find(name, p.SAM, 1, true) or string.find(name, p.EWR, 1, true) then return true end
        end
        return false
    end

    --- Group name for a player built asset; adds the tag for SAM batteries and early warning radars.
    ---@param base_name string
    ---@param side number coalition.side
    ---@param types string[] unit types in the group
    ---@return string
    function CrossfireIADS.playerGroupName(base_name, side, types)
        if not base_name or hasTag(base_name) or not CrossfireIADS.setting("manage_player_sams") then
            return base_name
        end
        for _, type_name in ipairs(types) do
            if PLAYER_SAM_TYPES[type_name] then return CrossfireIADS.tag(side, "SAM") .. base_name end
        end
        for _, type_name in ipairs(types) do
            if PLAYER_EWR_TYPES[type_name] then return CrossfireIADS.tag(side, "EWR") .. base_name end
        end
        return base_name
    end

    -- MOOSE side effects, switched off as early as possible
    if _SETTINGS and _SETTINGS.SetPlayerMenuOff then
        _SETTINGS:SetPlayerMenuOff() -- no extra "Settings" radio menu for players
    end
    -- MOOSE drives a radar group away when a missile is fired at it, which pulls batteries apart. Managed groups stay put.
    -- Both changes must be made before MOOSE creates the objects they apply to (it copies the methods into each one).
    if GROUP and CONTROLLABLE and CONTROLLABLE.RelocateGroundRandomInRadius then
        -- GROUP objects get this method from CONTROLLABLE, so GROUP itself has none until it is set here
        GROUP.RelocateGroundRandomInRadius = function(self, ...)
            if hasTag(self:GetName() or "") then return self end
            return CONTROLLABLE.RelocateGroundRandomInRadius(self, ...)
        end
    end
    if SET_BASE and SET_BASE.GetRandom then
        -- MOOSE fails on an empty set when it looks for the target of a missile that was fired without one
        local get_random = SET_BASE.GetRandom
        SET_BASE.GetRandom = function(self, ...)
            if not self.Set or next(self.Set) == nil then return nil end
            return get_random(self, ...)
        end
    end

    ----------------------------------------------------------------------------------------------------------------
    -- DCS helpers
    ----------------------------------------------------------------------------------------------------------------

    local function alive(unit)
        return unit and unit:isExist() and unit:getLife() >= 1
    end

    local function firstAliveUnit(group)
        if not group or not group:isExist() then return nil end
        for _, unit in ipairs(group:getUnits() or {}) do
            if alive(unit) then return unit end
        end
        return nil
    end

    --- Early warning radars, AWACS and enemy aircraft as they are right now.
    local function takePicture(side)
        local picture = { ewr = {}, awacs = {}, enemies = {} }
        for _, group in ipairs(coalition.getGroups(side, Group.Category.GROUND) or {}) do
            if string.find(group:getName(), PREFIX[side].EWR, 1, true) then
                local unit = firstAliveUnit(group)
                if unit then picture.ewr[#picture.ewr + 1] = unit:getPoint() end
            end
        end
        for _, group in ipairs(coalition.getGroups(side, Group.Category.AIRPLANE) or {}) do
            local unit = firstAliveUnit(group)
            if unit and unit:hasAttribute("AWACS") and unit:inAir() then
                picture.awacs[#picture.awacs + 1] = unit:getPoint()
            end
        end
        local enemy = (side == coalition.side.BLUE) and coalition.side.RED or coalition.side.BLUE
        for _, category in ipairs({ Group.Category.AIRPLANE, Group.Category.HELICOPTER }) do
            for _, group in ipairs(coalition.getGroups(enemy, category) or {}) do
                if group:isExist() then
                    for _, unit in ipairs(group:getUnits() or {}) do
                        if alive(unit) and unit:inAir() then
                            picture.enemies[#picture.enemies + 1] = unit:getPoint()
                        end
                    end
                end
            end
        end
        return picture
    end

    local function within(points, x, z, range)
        for _, p in ipairs(points) do
            local dx, dz = p.x - x, p.z - z
            if dx * dx + dz * dz <= range * range then return true end
        end
        return false
    end

    --- Why a battery has to keep its own radar on, or nil when MANTIS decides.
    local function reasonToStayOn(picture, x, z)
        local covered = within(picture.ewr, x, z, CrossfireIADS.setting("ew_coverage_km") * 1000)
            or within(picture.awacs, x, z, CrossfireIADS.setting("awacs_coverage_km") * 1000)
        if not covered then return "no early warning cover" end

        local range = CrossfireIADS.setting("self_defence_km") * 1000
        local eye
        for _, p in ipairs(picture.enemies) do
            local dx, dz = p.x - x, p.z - z
            if dx * dx + dz * dz <= range * range then
                eye = eye or { x = x, y = land.getHeight({ x = x, y = z }) + MAST_HEIGHT, z = z }
                if land.isVisible(eye, p) then return "enemy close by" end
            end
        end
        return nil
    end

    ----------------------------------------------------------------------------------------------------------------
    -- MANTIS hooks
    ----------------------------------------------------------------------------------------------------------------

    --- Switches a battery on if it can still fight and is not hiding from a missile. False hands it back to MANTIS.
    local function keepOn(mantis, name)
        if mantis.SuppressedGroups[name] then return false end
        local group = GROUP:FindByName(name)
        local dcs_group = group and group:GetDCSObject()
        if not dcs_group then return false end
        local ammo = group:GetProperty("MANTIS_AMMO")
        if ammo and (ammo.trLost or (ammo.canSleep and ammo.empty)) then return false end
        group:EnableEmission(true, dcs_group)
        if mantis.SamStateTracker[name] ~= "RED" then
            mantis.SamStateTracker[name] = "RED"
            mantis:__RedState(1, group)
        end
        return true
    end

    --- MANTIS data entry for a battery, from the units it holds.
    local function findSystem(name)
        local group = Group.getByName(name)
        if not group then return nil end
        for _, unit in ipairs(group:getUnits() or {}) do
            local type_name = unit:getTypeName()
            for _, system in ipairs(SYSTEMS) do
                if string.sub(type_name, 1, #system[1]) == system[1] then return system[2] end
            end
        end
        return nil
    end

    local function installHooks(state)
        local mantis = state.mantis

        local get_range = mantis._GetSAMRange
        mantis._GetSAMRange = function(self, name, ...)
            -- remembered, so a battery that lost the identifying unit keeps its values
            local key = state.system[name] or findSystem(name)
            local entry = key and self.SamData[key]
            if not entry then return get_range(self, name, ...) end
            state.system[name] = key
            -- Tor counts as an ordinary short range battery here, not as point defence of another battery
            local kind = (entry.Type == "Point") and "Short" or entry.Type
            return entry.Range * 1000 * self.radiusscale[kind], entry.Height * 1000, kind, entry.Blindspot,
                entry.ARMCapacity or 0
        end
        local check_loop = mantis._CheckLoop
        mantis._CheckLoop = function(self, samset, ...)
            local managed = {}
            for _, record in ipairs(samset) do
                local name, point = record[1], record[2]
                local forced = false
                local ok, err = pcall(function()
                    local reason = point and reasonToStayOn(state.picture, point.x, point.z)
                    if reason and keepOn(self, name) then
                        forced = true
                        if state.reason[name] ~= reason then
                            state.reason[name] = reason
                            log("info", name .. " radar on: " .. reason)
                        end
                    elseif state.reason[name] then
                        state.reason[name] = nil
                        log("info", name .. " back under network control")
                    end
                end)
                if not ok then log("error", "check of " .. tostring(name) .. " failed: " .. tostring(err)) end
                if not forced then managed[#managed + 1] = record end
            end
            return check_loop(self, managed, ...)
        end

        local check = mantis._Check
        mantis._Check = function(self, ...)
            local ok, picture = pcall(takePicture, state.side)
            -- without a picture every battery counts as uncovered and keeps its radar on
            state.picture = ok and picture or { ewr = {}, awacs = {}, enemies = {} }
            if not ok then log("error", "could not read the air picture: " .. tostring(picture)) end
            local result = check(self, ...)
            state.beat.mantis = timer.getTime()
            return result
        end
    end

    --- Faster detection than the MOOSE default (up to two minutes from radar contact to SAM activation).
    local function tuneDetection(state)
        local interval = CrossfireIADS.setting("detection_interval")
        local mantis = state.mantis
        for index, intel in ipairs(mantis.intelset or {}) do
            intel.statusupdate = -interval
            local update = intel.UpdateIntel
            local key = "intel" .. index
            state.beat[key] = timer.getTime()
            intel.UpdateIntel = function(self, ...)
                local result = update(self, ...)
                if not self._detectionSweep then state.beat[key] = timer.getTime() end
                return result
            end
        end
        local link = mantis.Detection
        if link and link.contacts then
            link.interval = interval
            local collect = link.onbeforeCollect
            state.beat.link = timer.getTime()
            link.onbeforeCollect = function(self, ...)
                local result = collect(self, ...)
                state.beat.link = timer.getTime()
                return result
            end
        end
    end

    ----------------------------------------------------------------------------------------------------------------
    -- Housekeeping
    ----------------------------------------------------------------------------------------------------------------

    --- Adds spawned groups to MANTIS and drops destroyed ones (the campaign removes groups without DCS events).
    local function syncGroups(state)
        local mantis, side = state.mantis, state.side
        local present, changed = {}, false

        local function adopt(name, kind)
            present[name] = true
            if state.known[name] then return end
            local group = GROUP:FindByName(name) or _DATABASE:AddGroup(name)
            if not group then return end
            state.known[name] = kind
            changed = true
            if kind == "SAM" then
                if not mantis.SAM_Group.Set[name] then mantis.SAM_Group:Add(name, group) end
                group:OptionAlarmStateRed()
                group:OptionEngageRange(mantis.engagerange)
            end
            if not mantis.EWR_Group.Set[name] then mantis.EWR_Group:Add(name, group) end
        end

        for _, group in ipairs(coalition.getGroups(side, Group.Category.GROUND) or {}) do
            local name = group:getName()
            if firstAliveUnit(group) then
                if string.find(name, PREFIX[side].SAM, 1, true) then
                    adopt(name, "SAM")
                elseif string.find(name, PREFIX[side].EWR, 1, true) then
                    adopt(name, "EWR")
                end
            end
        end
        for _, group in ipairs(coalition.getGroups(side, Group.Category.AIRPLANE) or {}) do
            local unit = firstAliveUnit(group)
            if unit and unit:hasAttribute("AWACS") then adopt(group:getName(), "AWACS") end
        end

        local gone = {}
        for name in pairs(state.known) do
            if not present[name] then gone[#gone + 1] = name end
        end
        for name in pairs(mantis.SAM_Group.Set) do
            if not present[name] and not state.known[name] then gone[#gone + 1] = name end
        end
        for _, name in ipairs(gone) do
            state.known[name] = nil
            state.reason[name] = nil
            state.system[name] = nil
            mantis.SAM_Group:Remove(name, true)
            mantis.EWR_Group:Remove(name, true)
            mantis.SamStateTracker[name] = nil
            mantis.SuppressedGroups[name] = nil
            if mantis.mysead then
                mantis.mysead.SEADGroupPrefixes[name] = nil
                mantis.mysead.SuppressedGroups[name] = nil
            end
            changed = true
        end

        if changed then mantis:_RefreshSAMTable() end
    end

    --- Hands every battery of a side back to the DCS AI.
    local function failSafe(state, why)
        state.failed = true
        log("error", string.format("%s network stopped (%s). All its SAM radars are switched on and unmanaged.",
            state.label, why))
        if not state.mantis then return end
        state.mantis._CheckLoop = function() return 0, 0, 0 end
        state.mantis._CheckAdvState = function() end
        state.mantis.onbeforeStatus = function() return false end
    end

    local function releaseGroups(side)
        for _, group in ipairs(coalition.getGroups(side, Group.Category.GROUND) or {}) do
            if string.find(group:getName(), PREFIX[side].SAM, 1, true) and group:isExist() then
                group:enableEmission(true)
                group:getController():setOption(AI.Option.Ground.id.ALARM_STATE, AI.Option.Ground.val.ALARM_STATE.AUTO)
                group:getController():setOption(AI.Option.Ground.id.AC_ENGAGEMENT_RANGE_RESTRICTION, 100)
            end
        end
    end

    --- MOOSE keeps every one-time timer it has already run, together with the data handed to it. Over a server session
    --- the network would collect thousands of them, so its own finished ones are removed.
    local function forgetFinishedTimers(state)
        local dispatcher = _SCHEDULEDISPATCHER
        if not dispatcher or not dispatcher.Schedule then return end
        local mantis = state.mantis
        local ours = {}
        for _, object in ipairs({ mantis, mantis.Detection, mantis.mysead }) do ours[object] = true end
        for _, intel in ipairs(mantis.intelset or {}) do ours[intel] = true end

        local limit = timer.getTime() - TIMER_KEEP
        for scheduler, calls in pairs(dispatcher.Schedule) do
            if scheduler.MasterObject and ours[scheduler.MasterObject] then
                for id, call in pairs(calls) do
                    -- no ScheduleID = it has run and nothing will start it again
                    if not call.ScheduleID and call.Repeat == 0 and (call.StartTime or limit) < limit then
                        calls[id] = nil
                        if dispatcher.ObjectSchedulers then dispatcher.ObjectSchedulers[id] = nil end
                        if dispatcher.PersistentSchedulers then dispatcher.PersistentSchedulers[id] = nil end
                    end
                end
                local kept = {}
                for _, id in ipairs(scheduler.Schedules or {}) do
                    if calls[id] then kept[#kept + 1] = id end
                end
                scheduler.Schedules = kept
            end
        end
    end

    local function watch(state)
        if state.mantis and timer.getTime() - (state.cleaned or 0) >= TIMER_KEEP then
            state.cleaned = timer.getTime()
            local ok, err = pcall(forgetFinishedTimers, state)
            if not ok then log("error", state.label .. " timer clean up: " .. tostring(err)) end
        end
        if not state.failed then
            local ok, err = pcall(syncGroups, state)
            if not ok then log("error", state.label .. " group update failed: " .. tostring(err)) end

            local limit = math.max(90, 9 * CrossfireIADS.setting("detection_interval"))
            for part, last in pairs(state.beat) do
                if timer.getTime() - last > limit then
                    failSafe(state, "no activity from " .. part)
                    break
                end
            end
        end
        if state.failed then
            -- repeated so that a missile evasion timer cannot leave a radar off, and new groups are covered too
            local ok, err = pcall(releaseGroups, state.side)
            if not ok then log("error", state.label .. " fail safe: " .. tostring(err)) end
        end
    end

    local function createSide(state)
        local p = PREFIX[state.side]
        local mantis = MANTIS:New("Crossfire " .. state.label, p.SAM, p.EWR, nil, p.name, true, nil, true)
        state.mantis = mantis
        mantis.autoshorad = false
        mantis:SetDetectInterval(CrossfireIADS.setting("detection_interval"))
        mantis:SetMaxActiveSAMs(99, 99, 99, 99, 99)
        installHooks(state)
        local ok, picture = pcall(takePicture, state.side)
        if ok then state.picture = picture end
        mantis:Start()
        tuneDetection(state)
        state.beat.mantis = timer.getTime()
        syncGroups(state)
    end

    function CrossfireIADS.start()
        if not CrossfireIADS.setting("enabled") then
            log("info", "switched off in the config, SAM sites are unmanaged.")
            return
        end
        if not (MANTIS and SET_GROUP and GROUP and _DATABASE) then
            log("error", "MOOSE is not loaded, SAM sites are unmanaged.")
            return
        end
        for _, side in ipairs({ coalition.side.BLUE, coalition.side.RED }) do
            local state = { side = side, label = PREFIX[side].name:upper(), known = {}, reason = {}, beat = {},
                system = {}, picture = { ewr = {}, awacs = {}, enemies = {} } }
            CrossfireIADS.sides[side] = state
            local ok, err = pcall(createSide, state)
            if ok then
                local count = 0
                for _, kind in pairs(state.known) do
                    if kind == "SAM" then count = count + 1 end
                end
                log("info", string.format("%s network started with %d SAM batteries.", state.label, count))
            else
                -- a half started network must not keep switching radars off
                failSafe(state, "could not start: " .. tostring(err))
                pcall(releaseGroups, side)
            end
        end
        timer.scheduleFunction(function()
            for _, state in pairs(CrossfireIADS.sides) do
                local ok, err = pcall(watch, state)
                if not ok then log("error", "watchdog: " .. tostring(err)) end
            end
            return timer.getTime() + WATCH_INTERVAL
        end, {}, timer.getTime() + WATCH_INTERVAL)
    end

    timer.scheduleFunction(function()
        local ok, err = pcall(CrossfireIADS.start)
        if not ok then log("error", "start failed: " .. tostring(err)) end
    end, {}, timer.getTime() + START_DELAY)

end
