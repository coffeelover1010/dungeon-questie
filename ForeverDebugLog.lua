-- Optional _DebugLog integration. API verified against installed _DebugLog 1.3.4.
-- Shared implementation; each bundled copy registers only its own addon.
local addonName = ...
if type(addonName) ~= "string" then return end
local D = _G.ForeverDebugLog
if not D then
    D = { addons = {} }
    _G.ForeverDebugLog = D

    function D.Write(name, category, message, ...)
        local api = _G.DLAPI
        if not api or type(api.DebugLog) ~= "function" then return end
        local state = D.addons[name]
        if not state or state.writing or state.lines >= 2000 then return end
        state.writing = true
        state.lines = state.lines + 1
        -- Diagnostics must never interrupt the addon, including format/API errors.
        pcall(api.DebugLog, name, category .. "~" .. message, ...)
        if state.lines == 2000 then
            pcall(api.DebugLog, name, "INFO~Session logging limit reached (2000 entries); /reload to resume.")
        end
        state.writing = false
    end

    function D.Event(name, source, event)
        if not _G.DLAPI or type(event) ~= "string" then return end
        local state = D.addons[name]
        if not state or state.lines >= 2000 then return end
        local now = GetTime()
        if now - state.window >= 60 then state.window, state.burst = now, 0 end
        local key = source .. ":" .. event
        local entry = state.events[key]
        if not entry then entry = { last = -60, skipped = 0 }; state.events[key] = entry end
        if now - entry.last < 30 or state.burst >= 120 then
            entry.skipped = entry.skipped + 1
            return
        end
        state.burst = state.burst + 1
        D.Write(name, "EVENT", "%s: %s (repeats suppressed: %d)", source, event, entry.skipped)
        entry.last, entry.skipped = now, 0
    end
end
if D.addons[addonName] then return end
D.addons[addonName] = { lines = 0, events = {}, window = 0, burst = 0 }
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_LOGOUT")
frame:RegisterEvent("ADDON_ACTION_BLOCKED")
frame:RegisterEvent("ADDON_ACTION_FORBIDDEN")
frame:SetScript("OnEvent", function(_, event, name, action)
    if event == "ADDON_LOADED" then
        if name ~= addonName and name ~= "_DebugLog" then return end
        local metadata = C_AddOns and C_AddOns.GetAddOnMetadata or GetAddOnMetadata
        local version = metadata and metadata(addonName, "Version") or "unknown"
        D.Write(addonName, "LIFECYCLE", "Loaded version %s; DebugLog integration ready", tostring(version))
    elseif event == "ADDON_ACTION_BLOCKED" or event == "ADDON_ACTION_FORBIDDEN" then
        if name == addonName then
            D.Write(addonName, "ERROR", "%s: %s", event, tostring(action))
        end
    else
        D.Write(addonName, "LIFECYCLE", "%s", event)
    end
end)
