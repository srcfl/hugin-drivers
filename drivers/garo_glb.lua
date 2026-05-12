-- GARO GLB EV Charger Driver
-- Emits: EV
-- Protocol: HTTP (local REST API, port 8080)
--
-- Polls /servlet/rest/chargebox/status every 5 seconds.
-- READ-ONLY: control not implemented.
-- Site sign convention: ev.w is always positive (power consumed by charger)

DRIVER = {
  id           = "garo-glb",
  name         = "GARO GLB",
  manufacturer = "GARO",
  version      = "1.0.0",
  protocols    = { "http" },
  capabilities = { "ev" },
  description  = "GARO GLB/GLB+ wallbox via local REST API. Read-only.",
  homepage     = "https://www.garo.se",
  authors      = { "forty-two-watts contributors" },
  tested_models = { "GLB", "GLB+" },
  verification_status = "beta",
  verification_notes = "Tested against live GLB+ unit via REST API.",
  connection_defaults = {
    port = 8080,
  },
}

PROTOCOL = "http"

local base_url = nil

----------------------------------------------------------------------------
-- Initialization
----------------------------------------------------------------------------

function driver_init(config)
    host.set_make("GARO")

    local h = (config and config.host) or "localhost"
    local p = (config and tonumber(config.port)) or 8080
    base_url = "http://" .. h .. ":" .. tostring(p)

    -- Read serial number from initial status fetch
    local ok, resp = pcall(host.http_get, base_url .. "/servlet/rest/chargebox/status")
    if ok and resp then
        local data = host.json_decode(resp)
        if data and data.serialNumber then
            host.set_sn(tostring(data.serialNumber))
        end
    end

    host.log("info", "GARO: driver initialized (" .. base_url .. ")")
end

----------------------------------------------------------------------------
-- Telemetry polling
----------------------------------------------------------------------------

function driver_poll()
    if not base_url then return 10000 end

    local ok, resp = pcall(host.http_get, base_url .. "/servlet/rest/chargebox/status")
    if not ok or not resp then
        host.log("warn", "GARO: status poll failed")
        return 10000
    end

    local data = host.json_decode(resp)
    if not data then
        host.log("warn", "GARO: failed to decode status response")
        return 10000
    end

    ------------------------------------------------------------------------
    -- EV
    ------------------------------------------------------------------------

    local connector  = data.connector or "DISCONNECTED"
    local connected  = (connector == "CONNECTED" or connector == "CHARGING" or connector == "CHARGING_FINISHED")
    local charging   = (connector == "CHARGING")

    -- GARO keeps stale power/current values after disconnect.
    -- Only report non-zero power when actually charging.
    local power_w    = charging and (data.currentChargingPower or 0) or 0
    local session_wh = connected and (data.accSessionEnergy or 0) or 0
    local phases     = data.nrOfPhases or 3
    local max_a      = data.currentLimit or 0
    local current_ma = charging and (data.currentChargingCurrent or 0) or 0

    host.emit("ev", {
        w          = power_w,
        connected  = connected,
        charging   = charging,
        session_wh = session_wh,
        phases     = phases,
        max_a      = max_a,
    })

    -- Diagnostics: long-format TS DB
    host.emit_metric("ev_current_ma",    current_ma)
    host.emit_metric("ev_temperature_c", data.currentTemperature or 0)
    host.emit_metric("ev_lifetime_wh",   data.latestReading or 0)

    return 5000
end

----------------------------------------------------------------------------
-- Control (read-only driver — not implemented)
----------------------------------------------------------------------------

function driver_command(action, power_w, cmd)
    if action == "init" then
        return true
    end
    host.log("warn", "GARO: control not implemented (action=" .. tostring(action) .. ")")
    return false
end

function driver_default_mode()
    -- Read-only driver: nothing to revert.
end

function driver_cleanup()
    -- Read-only driver: nothing to clean up.
end
