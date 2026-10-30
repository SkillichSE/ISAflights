-- New Shepard flight computer

local PAD = require("pad")

local CONFIG = {
    nav = { TARGET = PAD.TARGET, LAUNCH = PAD.LAUNCH, DECK_ALT = PAD.DECK_ALT },
    pose = { UP_AXIS = "+Y", FORWARD_AXIS = "+Z", RIGHT_AXIS = "+X" },
    sign = { STEER_RIGHT = 1, STEER_FWD = -1 },
    rcs = {
        KP = 4.0, KD = 10.0, KI = 0.1, I_LIMIT = 1.0, LEAD = 0.3,
        GS_MIN = 0.7, GS_MAX = 1.6,
        LIMIT = 10, SLEW_RATE = 10, DEADZONE = 0.12,
        RATE_SMOOTH = 0.85, MAX_RATE_RAW = 6.0,
    },
    thrust = {
        HOVER = 9,
        MAX = 15,
        RAMP = 4,
    },
    flight = {
        COUNTDOWN = 5,
        RELEASE_DELAY = 2.5,  -- engine start to pad release
        RELEASE_PULSE = 0.5,
        APOGEE = 4600,        -- engine cut when the coast apogee reaches this (4000 was too low for the capsule, 5000 strands the booster)
        REACH_TIME = 90,      -- s, the coast has to get there within this (gravity is ~0 up high, a slow coast crawls)
        BURN_MAX = 120,       -- s, engine cut regardless if the prediction never fires
        PREDICT_EVERY = 0.25, -- s, how often the full arc (up and back down) is recomputed
        SEP_DELAY = 1.0,
        SEP_PULSE = 0.5,      -- springs push the capsule off, the link is only tapped
        HANDOFF_DELAY = 2.0,
        ABORT_TILT = 35,      -- deg, cuts the engine and drops the capsule
        PITCH_MAX = 8,        -- deg, peak lean toward the pad
        PITCH_START_ALT = 80, -- above the launch deck, vertical until then
        PITCH_RAMP_ALT = 500, -- lean builds smoothly over this height
        MISS_FULL = 1500,     -- predicted miss in m that still gets the full lean
        LEAN_SLEW = 0.03,
        STATUS_EVERY = 1.0,
        LANDING_PROGRAM = "shepard_landing.lua",
    },
    link = {
        gas_landing  = { "copycats:copycat_slab", "createpropulsion:creative_vector_thruster" },
        rcs_to_north = { "railways:slashed_locometal", "create:cyan_seat"           },
        rcs_to_south = { "create:cyan_seat",           "railways:slashed_locometal" },
        rcs_to_east  = { "railways:slashed_locometal", "railways:slashed_locometal" },
        rcs_to_west  = { "create:cyan_seat",           "create:cyan_seat"           },
        separation   = { "tfmg:aluminum_frame",        "railways:slashed_locometal" },
        release      = { "tfmg:rebar_concrete",        "tfmg:rebar_concrete"        },
    },
    log = { FILE = "shepard.log" },
}
local C = CONFIG

local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi else return v end end
local function round(v) return math.floor(v + 0.5) end
local function len2(x, z) return math.sqrt(x*x + z*z) end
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

local GTAB = {{0,11},{2000,11},{2017,10.9408},{2500,9.1707},{3000,7.3363},{4000,3.6688},{5000,0.0069}}
-- gravity past the last row, measured value at the end of the table; add rows if you measure more
local G_ABOVE = GTAB[#GTAB][2]
local PRED_STEP  = 25     -- m
local PRED_TOP   = 12000  -- m, a coast still going up here is treated as never coming back
local PRED_MAX_T = 1500   -- s

local function gravityAt(alt)
    if alt <= GTAB[1][1] then return GTAB[1][2] end
    for i = 2, #GTAB do
        local a, b = GTAB[i-1], GTAB[i]
        if alt <= b[1] then return a[2] + (b[2]-a[2]) * (alt-a[1]) / (b[1]-a[1]) end
    end
    return G_ABOVE
end

-- engine off from (alt, vs): seconds until it gets to `target` (nil if it stops short) and the apogee,
-- apogee is only exact when it stops short. Cheap, runs every tick and decides MECO
local function coastReach(alt, vs, target)
    if vs <= 0 then return nil, math.max(alt, 0) end
    local v2, h, t = vs * vs, math.max(alt, 0), 0
    while h < target do
        local gl = gravityAt(h + PRED_STEP / 2)
        local v2n = v2 - 2 * PRED_STEP * gl
        if v2n <= 0 then return nil, h + v2 / (2 * gl) end
        t = t + 2 * PRED_STEP / (math.sqrt(v2) + math.sqrt(v2n))
        v2, h = v2n, h + PRED_STEP
    end
    return t, h
end

-- engine off from (alt, vs): seconds until it is back on the deck, up to the apogee and down again
-- through the same table. nil when it does not come back within PRED_MAX_T. Heavier, runs a few times a second
local function coastImpact(alt, vs)
    local h, v2, t = math.max(alt, 0), vs * vs, 0
    if vs > 0 then
        while true do
            if h >= PRED_TOP then return nil end
            local gl = gravityAt(h + PRED_STEP / 2)
            local v2n = v2 - 2 * PRED_STEP * gl
            if v2n <= 0 then
                t = t + math.sqrt(v2) / gl
                h, v2 = h + v2 / (2 * gl), 0
                break
            end
            t = t + 2 * PRED_STEP / (math.sqrt(v2) + math.sqrt(v2n))
            v2, h = v2n, h + PRED_STEP
        end
    end
    while h > 0 do
        if t > PRED_MAX_T then return nil end
        local step = math.min(PRED_STEP, h)
        local v2n = v2 + 2 * step * gravityAt(h - step / 2)
        t = t + 2 * step / (math.sqrt(v2) + math.sqrt(v2n))
        v2, h = v2n, h - step
    end
    return t
end

local bridge = peripheral.find("redstone_link_bridge")
assert(bridge, "redstone_link_bridge not found")

local sendCache = {}
local pendingLinks, pendingOrder = {}, {}
local unpackFn = table.unpack or unpack

local function sendLink(pair, level)
    level = clamp(round(level), 0, 15)
    if sendCache[pair] == level then return end
    sendCache[pair] = level
    if pendingLinks[pair] == nil then pendingOrder[#pendingOrder + 1] = pair end
    pendingLinks[pair] = level
end

-- each bridge call costs a game tick, so changed links go out in parallel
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
        for i = 1, n do sendCache[order[i]] = nil end
        error(err, 0)
    end
end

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
    if type(pose.position) ~= "table" then return nil end
    local px, py, pz = tonumber(pose.position.x), tonumber(pose.position.y), tonumber(pose.position.z)
    if not (px and py and pz) then return nil end
    return {
        qq    = qq,
        up    = { x=ux, y=uy, z=uz },
        fwd   = { x=fhx, z=fhz },
        right = { x=rhx, z=rhz },
        tiltDeg = math.deg(math.acos(clamp(uy, -1, 1))),
        posY  = py,
        posX  = px,
        posZ  = pz,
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

local function readAngularVelocity()
    if type(sublevel) ~= "table" or type(sublevel.getAngularVelocity) ~= "function" then return nil end
    local ok, w = pcall(sublevel.getAngularVelocity)
    if ok and type(w) == "table" then
        return { x=tonumber(w.x) or 0, y=tonumber(w.y) or 0, z=tonumber(w.z) or 0 }
    end
    return nil
end

local logFile = fs.open(C.log.FILE, "a")
local function logLine(s)
    print(s)
    if logFile then logFile.writeLine(s); logFile.flush() end
end

local F, R, T = C.flight, C.rcs, C.thrust
local phase = "COUNTDOWN"
local ST = {
    thr = 0, phaseTimer = 0, statusTimer = 0, lastClock = os.clock(),
    iRight = 0, iFwd = 0, wRateX = 0, wRateZ = 0, prevWLX = nil, prevWLZ = nil,
    prevRcsRight = 0, prevRcsFwd = 0, prevLx = 0, prevLz = 0, predT = 99, predAge = 0, tImpact = nil, released = false, releaseClock = nil, abort = false, lastCountdown = nil,
}

local function setPhase(p, msg)
    phase = p
    ST.phaseTimer = 0
    logLine(("PHASE: %s  %s"):format(p, msg or ""))
end

local function update()
    local att = readAttitude()
    if not att then
        neutralRCS()
        return
    end

    local now = os.clock()
    local rdt = clamp(now - ST.lastClock, 0.01, 1.0)
    ST.lastClock = now
    ST.phaseTimer = ST.phaseTimer + rdt

    local vel = readVelocity()
    local alt = att.posY - C.nav.TARGET.y - C.nav.DECK_ALT
    local launchAlt = att.posY - C.nav.LAUNCH.y - C.nav.DECK_ALT
    local vs = vel and vel.y or 0

    local wlx, wlz = att.up.x, att.up.z
    if ST.prevWLX == nil then ST.prevWLX, ST.prevWLZ = wlx, wlz end
    local angVel = readAngularVelocity()
    if angVel then
        local wx, wy, wz = rotateBodyToWorld(att.qq, angVel.x, angVel.y, angVel.z)
        local dux, _, duz = crossProduct(wx, wy, wz, att.up.x, att.up.y, att.up.z)
        ST.wRateX = ST.wRateX + (dux - ST.wRateX) * R.RATE_SMOOTH
        ST.wRateZ = ST.wRateZ + (duz - ST.wRateZ) * R.RATE_SMOOTH
    else
        local m = R.MAX_RATE_RAW
        local rx = clamp((wlx - ST.prevWLX) / rdt, -m, m)
        local rz = clamp((wlz - ST.prevWLZ) / rdt, -m, m)
        ST.wRateX = ST.wRateX + (rx - ST.wRateX) * R.RATE_SMOOTH
        ST.wRateZ = ST.wRateZ + (rz - ST.wRateZ) * R.RATE_SMOOTH
    end
    ST.prevWLX, ST.prevWLZ = wlx, wlz

    local leanFwd   = wlx*att.fwd.x   + wlz*att.fwd.z
    local leanRight = wlx*att.right.x + wlz*att.right.z
    local rateFwd   = ST.wRateX*att.fwd.x   + ST.wRateZ*att.fwd.z
    local rateRight = ST.wRateX*att.right.x + ST.wRateZ*att.right.z

    local tReach = coastReach(alt, vs, F.APOGEE)
    local _, apogee = coastReach(alt, vs, PRED_TOP)
    -- where it would land if the engine cut now; the arc is long, so time to the deck comes from the table
    -- and is refreshed a few times a second, in between it just counts down
    ST.predT, ST.predAge = ST.predT + rdt, ST.predAge + rdt
    if vel and ST.predT >= F.PREDICT_EVERY then
        ST.predT, ST.predAge = 0, 0
        ST.tImpact = coastImpact(alt, vs)
    end
    local miss, missX, missZ = nil, 0, 0
    if vel and ST.tImpact then
        local tLeft = math.max(ST.tImpact - ST.predAge, 0)
        missX = C.nav.TARGET.x - (att.posX + vel.x * tLeft)
        missZ = C.nav.TARGET.z - (att.posZ + vel.z * tLeft)
        miss = len2(missX, missZ)
    end
    if phase == "COUNTDOWN" then
        local left = math.ceil(F.COUNTDOWN - ST.phaseTimer)
        if left ~= ST.lastCountdown and left > 0 then
            ST.lastCountdown = left
            logLine(("T-%d"):format(left))
        end
        if ST.phaseTimer >= F.COUNTDOWN then setPhase("ASCENT", "liftoff") end
    elseif phase == "ASCENT" then
        if att.tiltDeg > F.ABORT_TILT then
            ST.abort = true
            setPhase("COAST", ("ABORT tilt=%.1f alt=%.0f"):format(att.tiltDeg, alt))
        elseif apogee >= F.APOGEE or alt >= F.APOGEE or ST.phaseTimer >= F.BURN_MAX then
            setPhase("COAST", ("MECO alt=%.0f vs=%.1f reach=%s miss=%.0f"):format(
                alt, vs, tReach and ("%.0fs"):format(tReach) or "--", miss or -1))
        end
    elseif phase == "COAST" then
        if ST.phaseTimer >= (ST.abort and 0 or F.SEP_DELAY) then
            sendLink(C.link.separation, 15)
            ST.sepClock = now
            setPhase("SEPARATION", ("capsule released alt=%.0f vs=%.1f"):format(alt, vs))
        end
    elseif phase == "SEPARATION" then
        if ST.phaseTimer >= F.HANDOFF_DELAY then
            setPhase("HANDOFF", ("alt=%.0f vs=%.1f"):format(alt, vs))
        end
    end

    if ST.sepClock and now - ST.sepClock >= F.SEP_PULSE then
        ST.sepClock = nil
        sendLink(C.link.separation, 0)
    end

    if phase == "ASCENT" and not ST.released and ST.phaseTimer >= F.RELEASE_DELAY then
        ST.released, ST.releaseClock = true, now
        sendLink(C.link.release, 15)
        logLine(("PAD RELEASE  thr=%.1f"):format(ST.thr))
    elseif ST.releaseClock and now - ST.releaseClock >= F.RELEASE_PULSE then
        ST.releaseClock = nil
        sendLink(C.link.release, 0)
    end

    local target = (phase == "ASCENT") and T.MAX or 0
    if target > ST.thr then
        ST.thr = math.min(target, ST.thr + T.RAMP * rdt)
    else
        ST.thr = target
    end
    setThrottle(ST.thr)

    local lx, lz = 0, 0
    if phase == "ASCENT" and launchAlt > F.PITCH_START_ALT then
        local ux, uz = horizUnit(C.nav.TARGET.x - att.posX, C.nav.TARGET.z - att.posZ)
        if ux then
            local x = clamp((launchAlt - F.PITCH_START_ALT) / F.PITCH_RAMP_ALT, 0, 1)
            local ramp = x * x * (3 - 2 * x)
            local taper = miss and clamp(miss / F.MISS_FULL, 0, 1) or 0
            local mag = math.sin(math.rad(F.PITCH_MAX * ramp * taper))
            lx, lz = ux * mag, uz * mag
        end
    end
    local dlx, dlz = lx - ST.prevLx, lz - ST.prevLz
    local dm, step = len2(dlx, dlz), F.LEAN_SLEW * rdt
    if dm > step and dm > 1e-9 then dlx, dlz = dlx * step / dm, dlz * step / dm end
    lx, lz = ST.prevLx + dlx, ST.prevLz + dlz
    ST.prevLx, ST.prevLz = lx, lz
    local desFwd   = lx*att.fwd.x   + lz*att.fwd.z
    local desRight = lx*att.right.x + lz*att.right.z

    local errRight = desRight - (leanRight + rateRight * R.LEAD)
    local errFwd   = desFwd   - (leanFwd   + rateFwd   * R.LEAD)
    if phase ~= "COUNTDOWN" then
        ST.iRight = clamp(ST.iRight + R.KI * errRight * rdt, -R.I_LIMIT, R.I_LIMIT)
        ST.iFwd   = clamp(ST.iFwd   + R.KI * errFwd   * rdt, -R.I_LIMIT, R.I_LIMIT)
    end
    -- engine torque scales with thrust, so the gains do too
    local gs = clamp(ST.thr / T.HOVER, R.GS_MIN, R.GS_MAX)
    local rawRight = clamp(R.KP * gs * errRight - R.KD * rateRight + ST.iRight * gs, -R.LIMIT, R.LIMIT)
    local rawFwd   = clamp(R.KP * gs * errFwd   - R.KD * rateFwd   + ST.iFwd   * gs, -R.LIMIT, R.LIMIT)
    local maxStep = R.SLEW_RATE * rdt
    ST.prevRcsRight = ST.prevRcsRight + clamp(rawRight - ST.prevRcsRight, -maxStep, maxStep)
    ST.prevRcsFwd   = ST.prevRcsFwd   + clamp(rawFwd   - ST.prevRcsFwd,   -maxStep, maxStep)
    setRCS(ST.prevRcsRight, ST.prevRcsFwd)

    ST.statusTimer = ST.statusTimer + rdt
    if ST.statusTimer >= F.STATUS_EVERY and phase ~= "COUNTDOWN" then
        ST.statusTimer = 0
        logLine(("%s alt=%.0f vs=%.1f vH=%.1f tilt=%.1f thr=%.1f reach=%s apogee=%.0f miss=%.0f"):format(
            phase, alt, vs, vel and len2(vel.x, vel.z) or 0, att.tiltDeg, ST.thr,
            tReach and ("%.0fs"):format(tReach) or "--", apogee, miss or -1))
    end
end

-- start clean, capsule locked
sendLink(C.link.separation, 0)
sendLink(C.link.release, 0)
neutralRCS()
setThrottle(0)
flushLinks()
logLine(("NEW SHEPARD FLIGHT COMPUTER ONLINE  sable=%s  target alt=%d"):format(
    tostring(hasSable()), F.APOGEE))

while phase ~= "HANDOFF" do
    local ok, err = pcall(function()
        update()
        flushLinks()
    end)
    if not ok then
        logLine("ERROR: " .. tostring(err))
        ST.thr = 0
        neutralRCS()
        setThrottle(0)
        pcall(flushLinks)
        os.sleep(0.5)
    end
    os.sleep(0)
end

sendLink(C.link.separation, 0)
neutralRCS()
setThrottle(0)
pcall(flushLinks)
if logFile then logFile.close() end
shell.run(F.LANDING_PROGRAM)