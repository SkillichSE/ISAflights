local PAD = require("pad")

local CONFIG = {
    nav = { TARGET = PAD.TARGET, DECK_ALT = PAD.DECK_ALT },  -- edit pad.lua, tune DECK_ALT from the REST CHECK log line
    pose = { UP_AXIS = "+Y", FORWARD_AXIS = "+Z", RIGHT_AXIS = "+X" },
    sign = { STEER_RIGHT = 1, STEER_FWD = -1 },
    attitude = {
        RATE_SMOOTH = 0.85,
        TILT_AUTH = 2.0,        -- above this tilt keep enough thrust for rcs authority
        TILT_SAFE_START = 4,    -- above this tilt cap thrust at hover unless braking
        TUMBLE_TILT = 15,
        TILT_FADE_START = 14,   -- commanded lean fades out between these tilts
        TILT_FADE_END = 20,
        MAX_RATE_RAW = 6.0,
        YAW_SAFE_START = 12.0,  -- deg/s
        YAW_LIMIT = 35.0,
    },
    rcs = {
        KP = 3.5,
        KD = 9.0,
        KI = 0.25,
        I_LIMIT = 1.5,
        LEAD = 0.3,
        GS_MIN = 1.0,
        GS_MAX = 1.6,
        LIMIT = 10,
        SLEW_RATE = 10,
        DEADZONE = 0.03,
        LAND_KP_MULT = 2.5,
        LAND_KD_MULT = 1.5,
        LAND_KI_MULT = 1.2,
        LAND_LEVEL_ALT = 40,  -- below this the horizontal speed target fades to zero
    },
    guidance = {
        GRAVITY = 11,
        STABILIZE_ALT = 600,
        LANDING_BURN_ALT = 40,
        LANDING_BURN_MAX_DECEL = 7.3,
        LANDING_BURN_MARGIN = 1.3,
        LANDING_DECEL = 6.3,
        ENTRY_ALT = 1500,
        ENTRY_VS = 60,
        ENTRY_DECEL = 5.8,
        ENTRY_MIN_ALT = 700,
        DESCENT_MAX_VS = 70,
        MAX_DESCENT_VS = 25,
        ANTIHOVER_ALT = 25,
        TOUCH_VS = 1.0,
        TOUCH_MIN_SINK = 1.5,
        FF_FADE_ALT = 4.0,
        TOUCH_CUT_ALT = 1.0,
        TOUCH_SINK_RAMP = 0.15,
        TOUCH_SINK_MAX = 1.5,
        TOUCHDOWN_ALT = 8,
        MAX_SAFE_VH = 30,
        VEL_KP = 0.6,
        CROSS_LIM = 0.12,
        NAV_A_EFF = 1.0,
        NAV_A_TGO = 1.5,
        TGO_TAIL = 1.5,
        NAV_CAP_FLOOR = 1.5,
        NAV_KP = 1.3,
        NAV_LEAN_MAX = 8,
        NAV_VMAX = 18,
        NAV_LAG = 4.0,
        NAV_MIN_ALT = 6,
        NAV_MAX_TILT = 16,
        NAV_DEADZONE_DIST = 1.5,
        NAV_LOW_ALT = 25,
        NAV_LOW_LEAN_MAX = 4,
        LAND_LEAN_MAX = 0.18,
        TOUCH_BRAKE_GAIN = 0.08,
        PRED_LEAD = 0.4,
        TOUCH_BRAKE_MAX = 7,
        STEER_VS = 45,
        STEER_MIN_DIST = 30,
        STEER_RESERVE_ALT = 60,
        LEAN_RAMP_TIME = 0.3,
        LEAN_SLEW_RATE = 0.10,
        LAT_DECEL = 0.6,
    },
    thrust = {
        HOVER = 9,  -- measured at ground level
        HOVER_TRIM_KI = 0.25,
        VS_KP = 1.2,
        ALT_KP = 0.08,
        CEILING = 8000,
        MIN = 0, MAX = 15,
        SMOOTH = 0.5,
        FLOOR_ABOVE_GROUND = 3,
        COAST = 1.5,
        COAST_TILT_BUMP = 2.5,
        IGNITE = 1.5,  -- engines stay fully off until the profile asks for this level
        RUN_MIN = 1.0,  -- after ignition never drop below this, no on/off cycling
    },
    legs = {
        LEGS_ALT = 105,
        LEGS_VS = -3,
        HYSTERESIS = 30,
        FORCE_LANDING = 80,
        SIGNAL = 1,
    },
    touchdown = {
        CONTACT_ALT = 0.3,
        STALL_ALT = 2.5,
        STALL_VS = 0.25,
        CONFIRM_TIME = 0.15,
        TIMEOUT = 30,
    },
    flight = { LOOP_PERIOD = 0.05, DRY_RUN = false, PERF_LOG = true },
    link = {
        gas_landing  = { "copycats:copycat_slab", "createpropulsion:creative_vector_thruster" },
        rcs_to_north = { "railways:slashed_locometal", "create:cyan_seat"           },
        rcs_to_south = { "create:cyan_seat",           "railways:slashed_locometal" },
        rcs_to_east  = { "railways:slashed_locometal", "railways:slashed_locometal" },
        rcs_to_west  = { "create:cyan_seat",           "create:cyan_seat"           },
        legs         = { "minecraft:white_concrete",   "create:sticky_mechanical_piston" },
    },
    log = { EVERY = 6, FILE = "shepard.log", VERBOSE_TILT = 2.0, RING = 8, BYTE_BUDGET = 700000 },
    telemetry = {
        ENABLE = false,  -- failed connects cost loop ticks, enable only with the relay running
        RELAY_HOST = "127.0.0.1:8124",
        RELAY_PATH = "/shepard",
        SEND_INTERVAL = 0.2,
        RECONNECT_INTERVAL = 5.0,
        LIT_THRESHOLD = 0.05,
        ENGINE_COUNT = 4,
        LANDING_ENGINES = { 1, 2, 3, 4 },
    },
}
local C = CONFIG

local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi else return v end end
local function round(v) return math.floor(v + 0.5) end
local function len2(x, z) return math.sqrt(x*x + z*z) end
local function angleDiff(a, b) return ((a - b + 180) % 360) - 180 end
local function dirOf(deg) local r = math.rad(deg) return math.sin(r), math.cos(r) end
local function crossProduct(ax, ay, az, bx, by, bz)
    return ay*bz - az*by, az*bx - ax*bz, ax*by - ay*bx
end
local function horizUnit(x, z)
    local l = len2(x, z); if l < 1e-9 then return nil end
    return x/l, z/l, l
end

local function extractQuaternion(q)
    if type(q) ~= "table" then return nil end
    local x, y, z, w
    if type(q.v) == "table" then
        x, y, z, w = tonumber(q.v.x), tonumber(q.v.y), tonumber(q.v.z), tonumber(q.a)
    else
        x, y, z, w = tonumber(q.x), tonumber(q.y), tonumber(q.z), tonumber(q.w)
    end
    if not (x and y and z and w) then return nil end
    local l = math.sqrt(x*x + y*y + z*z + w*w)
    if l < 1e-6 then return nil end
    return { x=x/l, y=y/l, z=z/l, w=w/l }
end

local function rotateBodyToWorld(qq, x, y, z)
    local qx, qy, qz, qw = qq.x, qq.y, qq.z, qq.w
    local tx = 2*(qy*z - qz*y)
    local ty = 2*(qz*x - qx*z)
    local tz = 2*(qx*y - qy*x)
    return x + qw*tx + (qy*tz - qz*ty),
           y + qw*ty + (qz*tx - qx*tz),
           z + qw*tz + (qx*ty - qy*tx)
end

local AXES = { ["+X"]={1,0,0}, ["-X"]={-1,0,0}, ["+Y"]={0,1,0},
               ["-Y"]={0,-1,0}, ["+Z"]={0,0,1}, ["-Z"]={0,0,-1} }
local function worldAxis(qq, name)
    local v = AXES[name]; if not v then return nil end
    return rotateBodyToWorld(qq, v[1], v[2], v[3])
end

-- gravity by altitude, hover thrust scales with it
local GH = {
    tab = {{0,11},{2000,11},{2017,10.9408},{2500,9.1707},{3000,7.3363},{4000,3.6688},{5000,0.0069}},
}
function GH.g(alt)
    local T = GH.tab
    if alt <= T[1][1] then return T[1][2] end
    for i = 2, #T do
        local a, b = T[i-1], T[i]
        if alt <= b[1] then return a[2] + (b[2]-a[2]) * (alt-a[1]) / (b[1]-a[1]) end
    end
    return 0
end
function GH.hover(alt) return math.max(C.thrust.HOVER * GH.g(alt) / 11, 0.5) end

local bridge = peripheral.find("redstone_link_bridge")
assert(bridge, "redstone_link_bridge not found")

local sendCache = {}
local pendingLinks, pendingOrder = {}, {}
local unpackFn = table.unpack or unpack

local function sendLink(pair, level)
    if C.flight.DRY_RUN then return end
    level = clamp(round(level), 0, 15)
    if sendCache[pair] == level then return end
    sendCache[pair] = level
    if pendingLinks[pair] == nil then pendingOrder[#pendingOrder + 1] = pair end
    pendingLinks[pair] = level
end

-- each bridge call costs a game tick, so changed links are sent in parallel
local function flushLinks()
    local n = #pendingOrder
    if n == 0 then return end
    local order, levels = pendingOrder, pendingLinks
    pendingOrder, pendingLinks = {}, {}
    if n == 1 then
        local pr = order[1]
        bridge.sendLinkSignal(pr[1], pr[2], levels[pr])
        return
    end
    local fns = {}
    for i = 1, n do
        local pr, lv = order[i], levels[order[i]]
        fns[i] = function() bridge.sendLinkSignal(pr[1], pr[2], lv) end
    end
    local ok, err = pcall(parallel.waitForAll, unpackFn(fns))
    if not ok then
        for i = 1, n do sendCache[order[i]] = nil end  -- resend next time
        error(err, 0)
    end
end

local dbg = {}

-- signal is an integer 0..15, dither to get fractional thrust on average
local thrAcc = 0
local function setThrottle(level)
    local lv = clamp(level, 0, 15)
    local base = math.floor(lv)
    thrAcc = thrAcc + (lv - base)
    local extra = 0
    if thrAcc >= 1 then extra = 1; thrAcc = thrAcc - 1 end
    sendLink(C.link.gas_landing, base + extra)
end

local ditherAcc = {}
local function dither(key, v)
    local acc = (ditherAcc[key] or 0) + v
    local out = math.floor(acc + 0.5)
    ditherAcc[key] = clamp(acc - out, -1, 1)
    return out
end

local function setRCS(effortRight, effortFwd)
    if math.abs(effortRight) < C.rcs.DEADZONE then effortRight = 0 end
    if math.abs(effortFwd)   < C.rcs.DEADZONE then effortFwd   = 0 end
    local lim = C.rcs.LIMIT
    local r = dither("rcs_r", clamp(effortRight * C.sign.STEER_RIGHT, -lim, lim))
    local f = dither("rcs_f", clamp(effortFwd   * C.sign.STEER_FWD,   -lim, lim))
    sendLink(C.link.rcs_to_east,  (r < 0) and -r or 0)
    sendLink(C.link.rcs_to_west,  (r > 0) and r or 0)
    sendLink(C.link.rcs_to_north, (f < 0) and -f or 0)
    sendLink(C.link.rcs_to_south, (f > 0) and f or 0)
end

local function neutralRCS()
    sendLink(C.link.rcs_to_north, 0)
    sendLink(C.link.rcs_to_south, 0)
    sendLink(C.link.rcs_to_west,  0)
    sendLink(C.link.rcs_to_east,  0)
end

local function shutdownAll()
    setThrottle(0)
    neutralRCS()
end

local legsDeployed = false
local function setLegs(deploy)
    if deploy and not legsDeployed then
        legsDeployed = true
        sendLink(C.link.legs, C.legs.SIGNAL)
    end
end

local prevRcsRight, prevRcsFwd = 0, 0
local function slewRCS(right, fwd, dtNow)
    local maxStep = C.rcs.SLEW_RATE * dtNow
    prevRcsRight = prevRcsRight + clamp(right - prevRcsRight, -maxStep, maxStep)
    prevRcsFwd   = prevRcsFwd   + clamp(fwd   - prevRcsFwd,   -maxStep, maxStep)
    return prevRcsRight, prevRcsFwd
end

local function hasSable()
    return type(sublevel) == "table" and type(sublevel.getLogicalPose) == "function"
end

local function readAttitude()
    if not hasSable() then return nil end
    local ok, pose = pcall(sublevel.getLogicalPose)
    if not ok or type(pose) ~= "table" or not pose.orientation then return nil end
    local qq = extractQuaternion(pose.orientation)
    if not qq then return nil end
    local ux, uy, uz = worldAxis(qq, C.pose.UP_AXIS)
    local fx, _, fz  = worldAxis(qq, C.pose.FORWARD_AXIS)
    local rx, _, rz  = worldAxis(qq, C.pose.RIGHT_AXIS)
    local fhx, fhz = horizUnit(fx, fz)
    local rhx, rhz = horizUnit(rx, rz)
    if not fhx or not rhx then return nil end
    local px, py, pz
    if type(pose.position) == "table" then
        px, py, pz = tonumber(pose.position.x), tonumber(pose.position.y), tonumber(pose.position.z)
    end
    return {
        qq      = qq,
        up      = { x=ux, y=uy, z=uz },
        fwd     = { x=fhx, z=fhz },
        right   = { x=rhx, z=rhz },
        heading = math.deg(math.atan2(fhx, fhz)),
        tiltDeg = math.deg(math.acos(clamp(uy, -1, 1))),
        pos     = { x=px, y=py, z=pz },
        posY    = py,
    }
end

local function readVelocity()
    if type(sublevel) ~= "table" or type(sublevel.getLinearVelocity) ~= "function" then return nil end
    local ok, v = pcall(sublevel.getLinearVelocity)
    if ok and type(v) == "table" then
        return { x=tonumber(v.x) or 0, y=tonumber(v.y) or 0, z=tonumber(v.z) or 0 }
    end
    return nil
end

local hasAngVelFn = type(sublevel) == "table" and type(sublevel.getAngularVelocity) == "function"
local function readAngularVelocity()
    if not hasAngVelFn then return nil end
    local ok, w = pcall(sublevel.getAngularVelocity)
    if ok and type(w) == "table" then
        return { x=tonumber(w.x) or 0, y=tonumber(w.y) or 0, z=tonumber(w.z) or 0 }
    end
    return nil
end

local rdt = C.flight.LOOP_PERIOD  -- measured loop time
local phase = "DESCENT"
local poseSettled = false
local yawRate = 0
local smoothedThrust = 0
local forceCeilingCut = false
local phaseTimer = 0
local enginesOff = false
local prevAngRateNow = 0

-- kept in one table to stay under the 60 upvalue limit
local ST = {
    entryBurn = false, entryDone = false, ignited = false,
    antiHoverT = 0, contactTimer = 0, poseSettleTimer = 0,
    iRight = 0, iFwd = 0,
    wRateX = 0, wRateZ = 0,
    prevLx = 0, prevLz = 0,
    hoverRes = 0,
}

local logFile = (function()
    local ok, rl = pcall(require, "runlog")
    if ok and type(rl) == "table" and rl.open then return rl.open(C.log.FILE) end
    return fs.open(C.log.FILE, "a")
end)()
local logCount = 0
local function logLine(s)
    print(s)
    if logFile then logFile.writeLine(s); logFile.flush() end
end

logLine(("START shepard  sable=%s dry=%s"):format(tostring(hasSable()), tostring(C.flight.DRY_RUN)))

-- target descent speed (negative) on the landing profile
local function landingDesVS(alt)
    local g = C.guidance
    local h = math.max(alt - g.TOUCH_CUT_ALT, 0)
    local v = math.sqrt(2 * g.LANDING_DECEL * h)
    return -clamp(v, math.max(g.TOUCH_VS, g.TOUCH_MIN_SINK), g.DESCENT_MAX_VS)
end

-- enough altitude left to hold a moderate descent speed and steer with the lean
local function steerWanted(alt, vs)
    local g = C.guidance
    local d = ST.tgtDist
    if not d then return false end
    if d <= g.STEER_MIN_DIST and (ST.vH or 0) < 2 then return false end
    local sp = math.max(-vs, 0)
    local brakeAlt = sp * sp / (2 * g.LANDING_BURN_MAX_DECEL) * g.LANDING_BURN_MARGIN
    return alt > brakeAlt + g.STEER_RESERVE_ALT
end

local function steerThrust(alt, vs, tiltCos)
    local G, T = C.guidance, C.thrust
    local verr = -G.STEER_VS - vs
    local level = clamp(GH.hover(alt) / math.max(tiltCos, 0.5) + T.VS_KP * verr,
                        T.COAST * (GH.g(alt) / 11), T.MAX)
    return level, ("steer-hold vs=%.1f verr=%.1f"):format(vs, verr)
end

local function controlThrust(vs, tiltCos, alt, tilt, yawRateAbs)
    local A, G, T = C.attitude, C.guidance, C.thrust
    local cosT = math.max(tiltCos, 0.5)
    local level, reason

    if phase == "DESCENT" then
        local gScale = GH.g(alt) / 11
        if vs > 1 and not ST.entryBurn then
            level, reason = 0, "ascent-coast"  -- capsule is still right above
        elseif ST.entryBurn then
            level = clamp(GH.hover(alt) * (1 + G.ENTRY_DECEL / math.max(GH.g(alt), 1)) / cosT, T.HOVER, T.MAX)
            reason = ("entry-brake vs=%.1f"):format(vs)
        else
            level, reason = steerThrust(alt, vs, tiltCos)
        end
    else
        local altN = math.max(alt, 0)
        local speed = math.max(-vs, 0)
        local suicideAlt = speed * speed / (2 * math.max(G.LANDING_BURN_MAX_DECEL, 1)) * G.LANDING_BURN_MARGIN
        local mustBrake = altN <= suicideAlt

        local desVS = clamp(-altN * T.ALT_KP * 2, -G.MAX_DESCENT_VS, -0.3)
        do
            desVS = math.max(landingDesVS(altN), -G.STEER_VS)
            if phase == "TOUCHDOWN" and altN > G.TOUCH_CUT_ALT + 2 then
                -- keep sinking so it cannot hover near the deck
                local sink = clamp(G.TOUCH_VS + G.TOUCH_SINK_RAMP * phaseTimer, G.TOUCH_VS, G.TOUCH_SINK_MAX)
                desVS = math.min(desVS, -sink)
            end
            if altN < G.ANTIHOVER_ALT then
                if vs > -G.TOUCH_VS * 0.7 then ST.antiHoverT = ST.antiHoverT + rdt
                else ST.antiHoverT = math.max(0, ST.antiHoverT - rdt * 2) end
                if ST.antiHoverT > 0 then
                    desVS = math.min(desVS, -clamp(G.TOUCH_VS + G.TOUCH_SINK_RAMP * ST.antiHoverT,
                                                   G.TOUCH_VS, G.TOUCH_SINK_MAX))
                end
            end
            local verr = desVS - vs
            if altN > 150 and not mustBrake then
                ST.hoverRes = clamp(ST.hoverRes + T.HOVER_TRIM_KI * verr * rdt, -1, 1)
            elseif altN < 60 then
                ST.hoverRes = ST.hoverRes * (1 - clamp(rdt * 1.5, 0, 1))
            end
            local hov = math.max(GH.hover(altN) + ST.hoverRes, 0.5)
            -- feed-forward for the profile deceleration, fades out near the deck
            local ff = 0
            if desVS < -(G.TOUCH_VS + 0.3) then
                local fade = clamp((altN - G.TOUCH_CUT_ALT) / G.FF_FADE_ALT, 0, 1)
                fade = fade * clamp((desVS + G.STEER_VS) / 3, 0, 1)  -- no brake feed-forward while cruising at the cap
                ff = fade * G.LANDING_DECEL * T.MAX / (G.LANDING_BURN_MAX_DECEL + 11)
            end
            level = clamp((hov + ff) / cosT + T.VS_KP * verr, T.MIN, T.MAX)
            reason = ("suicide desVS=%.1f must=%s hov=%.1f"):format(desVS, tostring(mustBrake), hov)
            if phase == "TOUCHDOWN" and vs > 0.2 then
                -- climbing, drop below hover so it settles
                level = math.min(level, hov * 0.75)
                reason = reason .. "+noclimb"
            end
        end

        -- tumbling high up, no hard burn unless the speed has to be shed
        local mustSlow = tilt < A.TILT_FADE_END and speed > math.sqrt(2 * 2.5 * math.max(altN, 1))
        if tilt > A.TUMBLE_TILT and not mustSlow and altN > 30 then
            local cap = T.HOVER * 0.85
            if level > cap then
                level = cap
                reason = reason .. "+tumble-soft"
            end
        end
    end

    -- tilted before landing, no extra thrust unless braking
    if phase ~= "LANDING" and phase ~= "TOUCHDOWN" and tilt > A.TILT_SAFE_START then
        local braking = reason:find("brake") or reason:find("suicide") or reason:find("profile") or reason:find("steer")
        if not braking then
            if T.HOVER < level then reason = reason .. ("+tilt-ceiling(%.1f)"):format(T.HOVER) end
            level = math.min(level, T.HOVER)
        end
        if yawRateAbs > A.YAW_SAFE_START then
            local yawFrac = clamp((yawRateAbs - A.YAW_SAFE_START) / (A.YAW_LIMIT - A.YAW_SAFE_START), 0, 1)
            local ceiling = math.max(T.HOVER + (T.MAX - T.HOVER) * (1 - yawFrac), T.HOVER)
            if ceiling < level then reason = reason .. ("+yaw-ceiling(%.1f,yaw=%.1f)"):format(ceiling, yawRateAbs) end
            level = math.min(level, ceiling)
        end
    end

    if phase ~= "DESCENT" then ST.ignited = true end
    if not ST.ignited then
        if level >= T.IGNITE and reason ~= "ascent-coast" then ST.ignited = true
        else level = 0; smoothedThrust = 0 end
    end
    if ST.ignited then level = math.max(level, T.RUN_MIN) end

    if forceCeilingCut then
        level = T.MIN
        reason = reason .. "+ceiling-cut"
    end
    dbg.thrustReason = reason

    smoothedThrust = clamp(smoothedThrust + (level - smoothedThrust) * T.SMOOTH, T.MIN, T.MAX)

    -- thrust floor in the landing burn so the engines do not cut out above the deck
    local minThrust = T.MIN
    if (phase == "LANDING" or phase == "TOUCHDOWN") and not forceCeilingCut then
        if alt > G.LANDING_BURN_ALT then
            minThrust = T.MIN
        elseif alt > 10 then
            minThrust = T.FLOOR_ABOVE_GROUND
        elseif alt > 0 then
            minThrust = T.FLOOR_ABOVE_GROUND * 0.5
        end
    end
    if ST.ignited and not forceCeilingCut then minThrust = math.max(minThrust, T.RUN_MIN) end
    local out = clamp(smoothedThrust, minThrust, T.MAX)
    if not ST.ignited then out = 0 end
    if tilt > A.TILT_FADE_END and alt > 30 then
        out = math.min(out, T.HOVER * 0.8)
    end
    setThrottle(out)
    dbg.thrustOut = out
end

local perfT0 = nil
local function perfMark(key)
    if not C.flight.PERF_LOG then return end
    local now = os.epoch("utc")
    if perfT0 then dbg[key] = now - perfT0 end
    perfT0 = now
end

-- velocity from pose differences, saves one api call per loop
local VELP = nil
local function estimateVelocity(att)
    local p = att.pos
    if not (p.x and p.y and p.z) then return readVelocity() end
    local now = os.clock()
    local vel
    if VELP and now - VELP.t > 0.03 and now - VELP.t < 1.5 then
        local dt, k = now - VELP.t, 0.6
        vel = {
            x = VELP.vx + ((p.x - VELP.x) / dt - VELP.vx) * k,
            y = VELP.vy + ((p.y - VELP.y) / dt - VELP.vy) * k,
            z = VELP.vz + ((p.z - VELP.z) / dt - VELP.vz) * k,
        }
    else
        vel = readVelocity()
    end
    if vel then VELP = { t = now, x = p.x, y = p.y, z = p.z, vx = vel.x, vy = vel.y, vz = vel.z } end
    return vel
end

local telemetryWs = nil
local telemetryLastAttempt, telemetryTimer, telemetryDebugCount = 0, 0, 0
local prevVelX, prevVelY, prevVelZ = nil, nil, nil
local smoothG = 0
local lastAltM, lastSpeedMs = 0, 0

local function connectTelemetry()
    if not C.telemetry.ENABLE then return end
    local now = os.epoch("utc") / 1000
    if now - telemetryLastAttempt < C.telemetry.RECONNECT_INTERVAL then return end
    telemetryLastAttempt = now
    local url = "ws://" .. C.telemetry.RELAY_HOST .. C.telemetry.RELAY_PATH
    local ok, handle, err = pcall(http.websocket, url)
    if ok and handle and handle ~= false then
        telemetryWs = handle
        logLine("telemetry: connected to " .. url)
    else
        telemetryWs = nil
        logLine("telemetry: connect failed to " .. url .. " -- " .. tostring((not ok and handle) or err or "unknown error"))
    end
end

local function computeGForce(vel, dtNow)
    if not vel then return smoothG end
    if not prevVelX then
        prevVelX, prevVelY, prevVelZ = vel.x, vel.y, vel.z
        return smoothG
    end
    local ax = (vel.x - prevVelX) / dtNow
    local ay = (vel.y - prevVelY) / dtNow + C.guidance.GRAVITY
    local az = (vel.z - prevVelZ) / dtNow
    prevVelX, prevVelY, prevVelZ = vel.x, vel.y, vel.z
    local g = math.sqrt(ax*ax + ay*ay + az*az) / C.guidance.GRAVITY
    smoothG = smoothG + (g - smoothG) * 0.3
    return smoothG
end

local function sendTelemetry(dtNow)
    if not C.telemetry.ENABLE then return end
    if not telemetryWs then
        connectTelemetry()
        if not telemetryWs then return end
    end
    telemetryTimer = telemetryTimer + dtNow
    if telemetryTimer < C.telemetry.SEND_INTERVAL then return end
    telemetryTimer = 0
    local lit = (not enginesOff) and smoothedThrust > C.telemetry.LIT_THRESHOLD
    local engines = {}
    for i = 1, C.telemetry.ENGINE_COUNT do engines[i] = false end
    for _, idx in ipairs(C.telemetry.LANDING_ENGINES) do engines[idx] = lit end
    local payload = textutils.serializeJSON({
        engines = engines, gforce = smoothG, altitude = lastAltM, speed = lastSpeedMs,
    })
    local ok = telemetryWs and pcall(telemetryWs.send, payload)
    if not ok then
        pcall(telemetryWs.close)
        logLine("telemetry: send failed, will reconnect")
        telemetryWs = nil
    else
        telemetryDebugCount = telemetryDebugCount + 1
        if telemetryDebugCount % 20 == 1 then logLine("telemetry: sent " .. payload) end
    end
end

local function update()
    perfT0 = os.epoch("utc")
    local att = readAttitude()
    perfMark("t_pose")

    local vel = att and estimateVelocity(att)
    perfMark("t_vel")

    if not att then
        neutralRCS()
        smoothedThrust = smoothedThrust + (C.thrust.HOVER - smoothedThrust) * C.thrust.SMOOTH
        if poseSettled then setThrottle(clamp(smoothedThrust, C.thrust.FLOOR_ABOVE_GROUND, C.thrust.MAX))
        else smoothedThrust = 0; setThrottle(0) end
        dbg.note = "no-pose"
        return
    end
    dbg.note = nil

    local nowMs = os.clock() * 1000
    if ST.lastTickMs then rdt = clamp((nowMs - ST.lastTickMs) / 1000, 0.01, 1.0) end
    ST.lastTickMs = nowMs
    computeGForce(vel, rdt)

    -- let the pose settle before flying
    if not poseSettled then
        if att.posY then
            ST.poseSettleTimer = ST.poseSettleTimer + rdt
            if ST.poseSettleTimer >= 0.5 then
                poseSettled = true
                logLine(("computer online  alt=%.1f  (settled after %.2fs)"):format(
                    att.posY - C.nav.TARGET.y - C.nav.DECK_ALT, ST.poseSettleTimer))
            end
        end
        if not poseSettled then
            neutralRCS(); setThrottle(0); dbg.note = "waiting-pose"; return
        end
    end

    local alt = att.posY - C.nav.TARGET.y - C.nav.DECK_ALT
    local vs = vel and vel.y or 0
    local vHoriz = vel and len2(vel.x, vel.z) or 0
    ST.vH = vHoriz
    lastAltM = alt
    lastSpeedMs = vel and math.sqrt(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z) or vHoriz

    -- engines off on contact: altitude estimate at the deck, or nearly stopped close to it
    if phase == "LANDING" or phase == "TOUCHDOWN" then
        local TD = C.touchdown
        local touching = alt <= TD.CONTACT_ALT
            or (alt <= TD.STALL_ALT and math.abs(vs) < TD.STALL_VS)
        ST.contactTimer = touching and (ST.contactTimer + rdt) or 0
        local timedOut = phase == "TOUCHDOWN" and phaseTimer > TD.TIMEOUT and alt <= TD.STALL_ALT
        if ST.contactTimer >= TD.CONFIRM_TIME or timedOut then
            enginesOff = true
            shutdownAll()
            logLine(("ENGINES OFF -- landed  alt=%.1f  vs=%.1f  tilt=%.1f  pos=(%.1f,%.1f)  dist=%.1f"):format(
                alt, vs, att.tiltDeg, att.pos.x or 0, att.pos.z or 0,
                len2(C.nav.TARGET.x - (att.pos.x or 0), C.nav.TARGET.z - (att.pos.z or 0))))
            return
        end
    end

    if alt > C.thrust.CEILING then
        forceCeilingCut = true
        dbg.note = "ceiling-breach"
        logLine(("CEILING BREACH alt=%.0f > %.0f -- thrust forced to floor"):format(alt, C.thrust.CEILING))
    else
        forceCeilingCut = false
    end

    -- angular velocity in world frame, for yaw rate and tilt rate
    local angVel = readAngularVelocity()
    if angVel then
        local wx, wy, wz = rotateBodyToWorld(att.qq, angVel.x, angVel.y, angVel.z)
        angVel = { x=wx, y=wy, z=wz }
        yawRate = math.deg(angVel.y)
    elseif ST.prevHeading then
        yawRate = angleDiff(att.heading, ST.prevHeading) / rdt
    end
    ST.prevHeading = att.heading

    -- lean is the horizontal part of the up vector
    local wlx, wlz = att.up.x, att.up.z
    if ST.prevWLX == nil then ST.prevWLX, ST.prevWLZ = wlx, wlz end
    if angVel then
        local dux, _, duz = crossProduct(angVel.x, angVel.y, angVel.z, att.up.x, att.up.y, att.up.z)
        ST.wRateX = ST.wRateX + (dux - ST.wRateX) * C.attitude.RATE_SMOOTH
        ST.wRateZ = ST.wRateZ + (duz - ST.wRateZ) * C.attitude.RATE_SMOOTH
        dbg.rateSource = "ang"
    else
        local maxRate = C.attitude.MAX_RATE_RAW
        local rawRX = clamp((wlx - ST.prevWLX) / rdt, -maxRate, maxRate)
        local rawRZ = clamp((wlz - ST.prevWLZ) / rdt, -maxRate, maxRate)
        ST.wRateX = ST.wRateX + (rawRX - ST.wRateX) * C.attitude.RATE_SMOOTH
        ST.wRateZ = ST.wRateZ + (rawRZ - ST.wRateZ) * C.attitude.RATE_SMOOTH
        dbg.rateSource = "diff"
    end
    local ddx, ddz = (wlx - ST.prevWLX) / rdt, (wlz - ST.prevWLZ) / rdt
    dbg.dLeanFwd   = ddx*att.fwd.x   + ddz*att.fwd.z
    dbg.dLeanRight = ddx*att.right.x + ddz*att.right.z
    ST.prevWLX, ST.prevWLZ = wlx, wlz

    local leanFwd   = wlx*att.fwd.x   + wlz*att.fwd.z
    local leanRight = wlx*att.right.x + wlz*att.right.z
    local rateFwd   = ST.wRateX*att.fwd.x   + ST.wRateZ*att.fwd.z
    local rateRight = ST.wRateX*att.right.x + ST.wRateZ*att.right.z
    local angRateNow = len2(rateRight, rateFwd)
    dbg.angAccel = (angRateNow - prevAngRateNow) / math.max(rdt, 1e-6)
    prevAngRateNow = angRateNow

    -- legs go out when low and descending and stay out
    local legsWanted = (alt < C.legs.LEGS_ALT) and (vs < C.legs.LEGS_VS)
    if legsDeployed and alt < C.legs.LEGS_ALT + C.legs.HYSTERESIS then legsWanted = true end
    if (phase == "LANDING" or phase == "TOUCHDOWN") and alt < C.legs.FORCE_LANDING then legsWanted = true end
    setLegs(legsWanted)

    local tgtBear, tgtDist
    if att.pos.x and att.pos.z then
        local dx = C.nav.TARGET.x - att.pos.x
        local dz = C.nav.TARGET.z - att.pos.z
        tgtBear = math.deg(math.atan2(dx, dz))
        tgtDist = len2(dx, dz)
    end
    ST.tgtDist = tgtDist
    phaseTimer = phaseTimer + rdt

    -- entry burn, short brake early in the descent when falling too fast
    local G = C.guidance
    if phase == "DESCENT" and not ST.entryDone then
        local sp = -vs
        if not ST.entryBurn and alt <= G.ENTRY_ALT and alt > G.ENTRY_MIN_ALT and sp > G.ENTRY_VS + 8 then
            ST.entryBurn = true
            logLine(("ENTRY BURN ON  alt=%.0f vs=%.1f"):format(alt, vs))
        elseif ST.entryBurn and (sp <= G.ENTRY_VS or alt <= G.ENTRY_MIN_ALT) then
            ST.entryBurn, ST.entryDone = false, true
            logLine(("ENTRY BURN OFF alt=%.0f vs=%.1f"):format(alt, vs))
        end
    elseif phase ~= "DESCENT" then
        ST.entryBurn = false
    end

    -- phase transitions
    local spD = math.max(-vs, 0)
    local brakeAlt = spD * spD / (2 * G.LANDING_BURN_MAX_DECEL) * G.LANDING_BURN_MARGIN
    if phase == "DESCENT" and alt <= math.max(G.STABILIZE_ALT, brakeAlt * 1.15, vHoriz * vHoriz / (2 * G.LAT_DECEL) * 1.3) then
        phase = "APPROACH"
        phaseTimer = 0
        logLine(("PHASE: APPROACH  dist=%.0f  alt=%.0f  vs=%.1f"):format(tgtDist or -1, alt, vs))
    end
    if phase == "APPROACH" then
        local trigger = math.max(G.LANDING_BURN_ALT, brakeAlt)
        if alt <= trigger then
            phase = "LANDING"
            phaseTimer = 0
            logLine(("PHASE: LANDING  dist=%.0f  vH=%.1f  alt=%.1f  vs=%.1f  trigger=%.0f(brakeAlt=%.0f)"):format(
                tgtDist or -1, vHoriz, alt, vs, trigger, brakeAlt))
        end
    end
    if phase == "LANDING" and alt <= G.TOUCHDOWN_ALT then
        phase = "TOUCHDOWN"
        phaseTimer = 0
        logLine(("PHASE: TOUCHDOWN  alt=%.1f  dist=%.0f"):format(alt, tgtDist or -1))
    end

    -- navigation: pick a horizontal speed toward the pad and lean to track it
    local lx, lz = 0, 0
    local thrRatio = clamp(smoothedThrust / C.thrust.HOVER, 0, 1.8)
    local pvx = (vel and vel.x or 0) + G.PRED_LEAD * G.GRAVITY * thrRatio * att.up.x
    local pvz = (vel and vel.z or 0) + G.PRED_LEAD * G.GRAVITY * thrRatio * att.up.z
    -- in descent lean only once thrust is up, later phases lean early so the tilt is ready
    local navPhase = phase ~= "TOUCHDOWN" and alt > G.NAV_MIN_ALT
        and (phase ~= "DESCENT" or (ST.ignited and smoothedThrust >= GH.hover(alt) * 0.6))
    if navPhase and tgtBear and tgtDist > G.NAV_DEADZONE_DIST then
        local thrScale = clamp(C.thrust.HOVER / math.max(smoothedThrust, C.thrust.HOVER), 0.4, 1)
        local dx, dz = dirOf(tgtBear)
        local vAlong = pvx*dx + pvz*dz
        local px, pz = -dz, dx
        local vCross = pvx*px + pvz*pz
        local aEff, lag = G.NAV_A_EFF, G.NAV_LAG
        local dEff = math.max(tgtDist - G.NAV_DEADZONE_DIST, 0)
        local vDes = math.min(G.NAV_VMAX, aEff * (-lag + math.sqrt(lag * lag + 2 * dEff / aEff)))
        -- horizontal speed has to be killable before the ground, cap it by time-to-ground
        local tgo
        if phase == "APPROACH" or phase == "LANDING" then
            local hP = math.max(alt - G.TOUCH_CUT_ALT, 0)
            tgo = math.sqrt(2 * hP / G.LANDING_DECEL) + G.TGO_TAIL
        else
            tgo = math.max(alt - 2, 0) / math.max(-vs, 3)
        end
        local cap = G.NAV_A_TGO * math.max(tgo - lag, 0)
        local capFloor = math.min(vDes, G.NAV_CAP_FLOOR, 0.25 * dEff)
        vDes = math.min(vDes, math.max(cap, capFloor))
        local leanDeg = clamp(G.NAV_KP * thrScale * (vDes - vAlong), -G.NAV_LEAN_MAX, G.NAV_LEAN_MAX)
        if alt < G.NAV_LOW_ALT then
            -- low down only brake, accelerating tips the rocket
            leanDeg = clamp(leanDeg, -G.NAV_LOW_LEAN_MAX, vAlong < -0.5 and G.NAV_LOW_LEAN_MAX or 0)
        end
        local mag = math.sin(math.rad(leanDeg))
        lx, lz = dx*mag, dz*mag
        local navTag = leanDeg > 1 and "accel" or (leanDeg < -1 and "brake" or "hold")
        if navTag ~= ST.navMode then
            ST.navMode = navTag
            logLine(("NAV %s dist=%.0f vAlong=%.1f vDes=%.1f lean=%.1f alt=%.0f"):format(navTag, tgtDist, vAlong, vDes, leanDeg, alt))
        end
        -- crosstrack damping on the measured velocity; the predicted one contains the lean itself and fed it back inverted
        local vCrossMeas = vel and (vel.x*px + vel.z*pz) or vCross
        local cmag = clamp(-G.VEL_KP * thrScale * vCrossMeas / G.GRAVITY, -G.CROSS_LIM, G.CROSS_LIM)
        lx, lz = lx + px*cmag, lz + pz*cmag
    end

    if phase ~= "TOUCHDOWN" then
        local rampFrac = clamp(phaseTimer / G.LEAN_RAMP_TIME, 0, 1)
        lx, lz = lx * rampFrac, lz * rampFrac
        if vHoriz > G.MAX_SAFE_VH then
            -- too fast sideways, drop the part of the lean that speeds us up further
            local overFrac = clamp((vHoriz - G.MAX_SAFE_VH) / G.MAX_SAFE_VH, 0, 1)
            local vDirX, vDirZ = horizUnit(vel.x, vel.z)
            if vDirX then
                local along = lx*vDirX + lz*vDirZ
                if along > 0 then
                    lx, lz = lx - vDirX*along*overFrac, lz - vDirZ*along*overFrac
                end
            end
        end
    end

    -- near the pad or when tilted no navigation lean, only kill horizontal speed
    local nearPad = tgtDist and tgtDist > 0 and tgtDist < G.NAV_DEADZONE_DIST
    local tiltOk = att.tiltDeg <= G.NAV_MAX_TILT
    local navFade = clamp((G.NAV_MAX_TILT + 4 - att.tiltDeg) / 4, 0, 1)  -- smooth, a hard cut made a relay oscillation
    if nearPad or phase == "TOUCHDOWN" then
        lx, lz = 0, 0
    else
        lx, lz = lx * navFade, lz * navFade
    end
    local landingPh = phase == "LANDING" or phase == "TOUCHDOWN"
    if vel and (phase == "TOUCHDOWN" or nearPad or (landingPh and alt < C.rcs.LAND_LEVEL_ALT)) and tiltOk then
        local tx, tz = 0, 0
        if tgtBear and tgtDist > 1.5 then
            local bx, bz = dirOf(tgtBear)
            local fade = landingPh and clamp((alt - 15) / (C.rcs.LAND_LEVEL_ALT - 15), 0, 1) or 1
            local sp = math.min(0.25 * tgtDist, 2.5) * fade
            tx, tz = bx * sp, bz * sp
        end
        local ex, ez = tx - vel.x, tz - vel.z
        local em = len2(ex, ez)
        if em > 0.2 then
            local m = clamp(G.TOUCH_BRAKE_GAIN * em, 0, math.sin(math.rad(G.TOUCH_BRAKE_MAX)))
            lx, lz = ex / em * m, ez / em * m
        end
    end

    if phase == "LANDING" or phase == "TOUCHDOWN" then
        local lm = len2(lx, lz)
        if lm > G.LAND_LEAN_MAX then lx, lz = lx * G.LAND_LEAN_MAX / lm, lz * G.LAND_LEAN_MAX / lm end
    end

    -- slew limit on the commanded lean
    local dlx, dlz = lx - ST.prevLx, lz - ST.prevLz
    local dmag = len2(dlx, dlz)
    local maxStep = G.LEAN_SLEW_RATE * rdt
    if dmag > maxStep and dmag > 1e-9 then
        dlx, dlz = dlx * maxStep / dmag, dlz * maxStep / dmag
    end
    lx, lz = ST.prevLx + dlx, ST.prevLz + dlz
    ST.prevLx, ST.prevLz = lx, lz

    local desFwd   = lx*att.fwd.x   + lz*att.fwd.z
    local desRight = lx*att.right.x + lz*att.right.z

    local A = C.attitude
    local tiltSafeFrac = 1
    if att.tiltDeg > A.TILT_FADE_START then
        tiltSafeFrac = clamp(1 - (att.tiltDeg - A.TILT_FADE_START) / (A.TILT_FADE_END - A.TILT_FADE_START), 0, 1)
    end
    desFwd, desRight = desFwd * tiltSafeFrac, desRight * tiltSafeFrac

    -- rcs pid on the predicted lean (lean + rate * LEAD)
    local R = C.rcs
    local errRight = desRight - (leanRight + rateRight * R.LEAD)
    local errFwd   = desFwd   - (leanFwd   + rateFwd   * R.LEAD)
    local landing = phase == "LANDING" or phase == "TOUCHDOWN"
    local kpM = landing and R.LAND_KP_MULT or 1
    local kdM = landing and R.LAND_KD_MULT or 1
    local kiM = landing and R.LAND_KI_MULT or 1
    if att.tiltDeg < G.NAV_MAX_TILT then
        ST.iRight = clamp(ST.iRight + R.KI * kiM * errRight * rdt, -R.I_LIMIT, R.I_LIMIT)
        ST.iFwd   = clamp(ST.iFwd   + R.KI * kiM * errFwd   * rdt, -R.I_LIMIT, R.I_LIMIT)
    end
    -- engine torque scales with thrust, so the gains do too
    local gs = clamp(smoothedThrust / C.thrust.HOVER, R.GS_MIN, R.GS_MAX)
    dbg.rcsGs = gs
    local rawRight = clamp(R.KP * kpM * gs * errRight - R.KD * kdM * rateRight + ST.iRight * gs, -R.LIMIT, R.LIMIT)
    local rawFwd   = clamp(R.KP * kpM * gs * errFwd   - R.KD * kdM * rateFwd   + ST.iFwd   * gs, -R.LIMIT, R.LIMIT)
    local rcsRight, rcsFwd = slewRCS(rawRight, rawFwd, rdt)
    setRCS(rcsRight, rcsFwd)
    dbg.rcsRawFwd, dbg.rcsRawRight = rawFwd, rawRight
    dbg.rcsFwd, dbg.rcsRight = rcsFwd, rcsRight
    dbg.desFwd, dbg.desRight = desFwd, desRight
    dbg.tiltSafeFrac = tiltSafeFrac
    perfMark("t_rcs")

    controlThrust(vs, att.up.y, alt, att.tiltDeg, math.abs(yawRate))
    perfMark("t_thrust")

    dbg.alt, dbg.vs     = alt, vs
    dbg.tiltDeg         = att.tiltDeg
    dbg.heading         = att.heading
    dbg.yawRate         = yawRate
    dbg.tgtBear         = tgtBear or 0
    dbg.tgtDist         = tgtDist or -1
    dbg.posX, dbg.posZ  = att.pos.x or 0, att.pos.z or 0
    dbg.leanFwd, dbg.leanRight = leanFwd, leanRight
    dbg.rateFwd, dbg.rateRight = rateFwd, rateRight
    dbg.angRate         = angRateNow
    dbg.legs            = legsDeployed
    dbg.vHoriz          = vHoriz
end

-- every Nth tick is logged; while tilted every tick is, with the buffered ones before it
local logRing = { blocks = {}, bytes = 0, verbose = false }

local function logState()
    logCount = logCount + 1
    local hot = (dbg.tiltDeg or 0) > C.log.VERBOSE_TILT
    local scheduled = logCount % C.log.EVERY == 0

    local blk = {}
    local function add(s) blk[#blk + 1] = s end
    add(("t=%d ph=%s alt=%.1f vs=%.1f vH=%.1f tilt=%.1f pos=(%.1f,%.1f) dist=%.0f legs=%s rdt=%.3f"):format(
        logCount, phase, dbg.alt or 0, dbg.vs or 0, dbg.vHoriz or 0, dbg.tiltDeg or 0,
        dbg.posX or 0, dbg.posZ or 0, dbg.tgtDist or -1, tostring(dbg.legs), rdt))
    add(("   brg=%.1f hdg=%.1f yawRate=%.1f des=(%+.2f,%+.2f) act=(%+.2f,%+.2f) thr=%.1f%s"):format(
        dbg.tgtBear or 0, dbg.heading or 0, dbg.yawRate or 0,
        dbg.desFwd or 0, dbg.desRight or 0, dbg.leanFwd or 0, dbg.leanRight or 0,
        dbg.thrustOut or smoothedThrust,
        dbg.note and (" [" .. dbg.note .. "]") or ""))
    add(("   rate=(%+.2f,%+.2f) angRate=%.2f tiltSafeFrac=%.2f"):format(
        dbg.rateFwd or 0, dbg.rateRight or 0, dbg.angRate or 0, dbg.tiltSafeFrac or 0))
    add(("   diag: dLean/dt=(%+.2f,%+.2f) angAccel=%+.3f"):format(
        dbg.dLeanFwd or 0, dbg.dLeanRight or 0, dbg.angAccel or 0))
    add(("   rcsRaw=(%+.2f,%+.2f) rcs=(%+.2f,%+.2f) sat=%s"):format(
        dbg.rcsRawFwd or 0, dbg.rcsRawRight or 0, dbg.rcsFwd or 0, dbg.rcsRight or 0,
        tostring(math.abs(dbg.rcsFwd or 0) >= C.rcs.LIMIT * 0.99
              or math.abs(dbg.rcsRight or 0) >= C.rcs.LIMIT * 0.99)))
    add(("   thrustReason=%s gs=%.2f"):format(dbg.thrustReason or "?", dbg.rcsGs or 1))
    if C.flight.PERF_LOG then
        add(("   perf: pose=%dms vel=%dms rcs=%dms thrust=%dms flush=%dms rateSrc=%s"):format(
            dbg.t_pose or -1, dbg.t_vel or -1, dbg.t_rcs or -1, dbg.t_thrust or -1, dbg.t_flush or -1,
            dbg.rateSource or "?"))
    end

    local function flush(list, echo)
        for _, b in ipairs(list) do
            for _, line in ipairs(b) do
                if echo then print(line) end
                if logFile then logFile.writeLine(line); logRing.bytes = logRing.bytes + #line + 1 end
            end
        end
        if logFile then logFile.flush() end
    end

    local overBudget = logRing.bytes > C.log.BYTE_BUDGET
    if hot and not overBudget then
        if not logRing.verbose then
            logRing.verbose = true
            if logFile then logFile.writeLine("---- VERBOSE LOG ON (tilt) -- preceding buffered ticks follow ----") end
            flush(logRing.blocks, false)
            logRing.blocks = {}
        end
        flush({ blk }, scheduled)
    else
        logRing.verbose = false
        if scheduled then
            flush({ blk }, true)
            logRing.blocks = {}
        else
            logRing.blocks[#logRing.blocks + 1] = blk
            if #logRing.blocks > C.log.RING then table.remove(logRing.blocks, 1) end
        end
    end
end

logLine(("target %.0f,%.0f,%.0f"):format(C.nav.TARGET.x, C.nav.TARGET.y, C.nav.TARGET.z))
neutralRCS()
setThrottle(0)
setLegs(false)
flushLinks()
logLine("SHEPARD BOOSTER COMPUTER ONLINE -- starting in " .. phase)

local restTicks = 0
while true do
    if enginesOff then
        shutdownAll()
        pcall(flushLinks)
        local vel = readVelocity()
        computeGForce(vel, 1.0)
        if vel then lastSpeedMs = math.sqrt(vel.x*vel.x + vel.y*vel.y + vel.z*vel.z) end
        pcall(sendTelemetry, 1.0)
        -- once settled, log the real rest height to tune nav.DECK_ALT
        restTicks = restTicks + 1
        if restTicks == 3 then
            local a = readAttitude()
            if a and a.posY then
                logLine(("REST CHECK alt=%.2f  tilt=%.1f  (set DECK_ALT = %.2f to make this read 0)"):format(
                    a.posY - C.nav.TARGET.y - C.nav.DECK_ALT, a.tiltDeg,
                    a.posY - C.nav.TARGET.y))
            end
        end
        os.sleep(1)
    else
        local ok, err = pcall(function()
            update()
            flushLinks()
            perfMark("t_flush")
            logState()
        end)
        if not ok then
            local line = "[NS] ERROR: " .. tostring(err)
            logLine(line)
            neutralRCS()
            smoothedThrust = C.thrust.HOVER
            setThrottle(smoothedThrust)
            pcall(flushLinks)
            os.sleep(0.5)
        end
        pcall(sendTelemetry, rdt)
    end
end