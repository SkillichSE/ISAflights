-- Starship landing autopilot: catch on the tower arms (TARGET from calib.lua, CONFIG pad as fallback)
local MODE = "arms"
local CONFIG = {
  TARGET = { x = -3279, y = 69, z = 6378 },
  DECK_ALT = 24.8,   -- feet are this far BELOW the pose origin along body-up; alt = height of the feet above TARGET.y
  THRUST_MULT = 8.2,
  ADAPT = true, ADAPT_K = 0.03, ADAPT_EXP_MIN = 0.5, KT_MIN = 4.0, KT_MAX = 16,
  DRAG_K = 0.0004,
  KP = 0.6, KD = 1.8, KFV = 0.6, RATE_SMOOTH = 0.7,
  ATT_KI = 0.20, ATT_KI_C = 0.30, ATT_IMAX = 0.15, ATT_I_ERR = 0.25,
  GIM_SHARE = 0.9, GIM_ON = true,

  VEC_MIN = 1,
  TRIM_KI = 0.25, TRIM_LIM = 2,
  A_RISE = 40, BURN_LAG = 2.0,

  TOUCH_VS = 1.0, MAX_DESC = 200,
  HOLD_ALT = 0, HOLD_RATE = 6.0, ML_NEAR = 0.11,
  HOLD_MAX = 60, COMMIT_ALT = 2, COMMIT_BODY = 78,
  BRAKE_FRAC = 1.3, BRAKE_LAG = 2.0,
  BIAS_KI = 0.8, BIAS_MAX = 1.0,
  CATCH_XZ = 2, CATCH_VH = 1.2, EXIT_XZ = 4, EXIT_VH = 2.5, CATCH_TILT = 3,
  CUT_ALT = 0.5, MISS_XZ = 6.5,
  THRUST_RAMP = 2.0, REST_T = 2.0, REST_VS = 0.05, REST_G = 0.95,
  STILL_ALT = 1.5, STILL_ALT_HI = 8, STILL_VS = 0.35, STILL_T = 1.0,
  IMPACT_ACC = 120, IMPACT_ALT = 35,
  EG_TMIN = 6, NAV_RAMP = 0.5,
  ML_BASE = 0.04, ML_MIN = 0.04, MAX_LEAN = 0.09, LEAN_SLEW = 0.10,
  PROF_TAU = 9, VS_KP_TR = 1.2, TRACK_FLOOR = 0.9, A_SLEW_TR = 6, A_SLEW_UP = 30,
  GATE_ALT = 105, ML_0 = 0.02, ML_K = 0.012, ML_V = 0.025,
  CONST_ON = true, CT_VEC = 12, CT_ON_MARGIN = 0, CT_OFF_MARGIN = 40, CT_HAND_VS = 16, CT_END = 60, CT_LAG = 0.35,
  MAX_CLIMB = 2,
  GLIDE_NEAR = 0, NEAR_R = 40, TRACK_TG = 6,
  GLIDE_SLOPE = 0, GLIDE_R0 = 3,
  TILT_SAFE = 15, TILT_THR = 15, TILT_THR_W = 20,
  GLIDE_VS = 30, GLIDE_GATE = 700, GLIDE_KP = 1.5, GLIDE_LEAN = 0.16, GLIDE_NAV_KP = 0.35, GLIDE_LAG = 1.5, GLIDE_TMIN = 5, GLIDE_VW_RATE = 5,
  REACH_ON = true, REACH_FRAC = 0.8, REACH_T_BRAKE = 4.0, REACH_MARGIN = 15, GLIDE_VS_MIN = 26,
  GLIDE_LEAD = 1.0,
  GLIDE_LOW_ALT = 150, GLIDE_LEAN_LOW = 0.05, GLIDE_LOW_R = 10, GLIDE_LOW_V = 2.5,
  NAV_MAX = 15, NAV_PK = 0.65, NAV_DEAD = 0.6, NAV_WARN = 600,
  LOG_BUDGET = 600000, STALE_LOOPS = 15, STALE_ABORT = 80,
  FLOOR_EV0 = 1.0, FLOOR_EV_K = 0.15, FLOOR_MIN_K = 0.4, FLOOR_RELAX_ALT = 25,
  A_FLOOR = 0.6, A_FALL = 30, FLOOR_ALT = 200,

  ROLL_ON = true,
  ROLL_HOLD = false,
  ROLL_HDG = nil,
  ROLL_OFFSET = 0,
  ROLL_TRIM = 0,
  HDG_AXIS = "R", HDG_SIGN = 1,
  ROLL_SIGN = 1,
  ROLL_KP = 0.6, ROLL_KD = 0.9, ROLL_K = 90, ROLL_MAX = 10, ROLL_DEAD = 0.4, ROLL_MIN = 0.4, ROLL_KI = 0.3, ROLL_IMAX = 0.03,
  ROLL_ALT_MAX = 1200, ROLL_ALT_MIN = 0.3, ROLL_TILT_MAX = 20,
  KDY = 1.0,

  LOW_ALT = 30, ML_LOW = 0.05,
  BODY_FADE = 150, CP_LOW = 1, CP_K = 1, POS_ROT_ALT = 30,
  CLOSE_V0 = 0.8, CLOSE_VK = 0.25, CLOSE_KB = 1.5,
  A_CAP_G = 1.35, A_CAP_ALT = 250,
  A_PROF = 2.5, PROF_TAU_LOW = 3,
  GLIDE_TAPER_T = 8.0, GLIDE_TAPER_MIN = 0.25,
  GLIDE_FF = 1.0,
  GLIDE_BIAS_KI = 0.10, GLIDE_BIAS_R = 60, GLIDE_BIAS_VMAX = 1.5,
  DFF_MAX = 0.05,
  GROUND_ALT = 15, GROUND_CAP_G = 1.05, TRIM_GROUND = 0.2,
  ROLL_MAX_ARMS = 4,
  ARMS_ON = true, ARMS_CLOSE = 15, ARMS_OPEN = 0, ARMS_PULSE_T = 0.3,
  CLAMP_ALT = 0.5, CLAMP_ARM_ALT = 34, CLAMP_ARM_XZ = 3, CLAMP_ARM_V = 2.5,  CLAMP_START_XZ = 3.5, CLAMP_START_V = 2.5, CLAMP_START_TILT = 10, CLAMP_T = 9, CLAMP_LEAD = 8,
  FLAPS_ON = true, FLAPS_LEVEL = 15,
  FLAPS_ALT = 120,
  FLAPS_PULSE = true,
  FLAPS_PULSE_T = 0.4,
  AIM_X = 0, AIM_Z = 0,
  SAFE_OFFS = 30, SAFE_ALT_FULL = 600, SAFE_ALT_ZERO = 350,
  TOWER_BOOST = 1.5,
  TB_R = 10, TB_ALT = 120,
  CRUISE_ON = true, CRUISE_LEAN = 0.45, CRUISE_BRAKE = 0.8, CRUISE_VMAX = 30, CRUISE_COAST = 0.12,
  CRUISE_ALT_MIN = 60, CRUISE_DIST_MIN = 1, CRUISE_VK = 0.05, CRUISE_ACC = 2.0, CRUISE_KPOS = 0.12, CRUISE_LEAD = 1.5, CRUISE_ALAG = 0.5, CRUISE_HANDOFF_V = 5, CRUISE_SLEW = 0.6, CRUISE_XT_KP = 0.04,
  CRUISE_TAPER_V = 14, CRUISE_TAPER_MIN = 0.1,
  POST_CRUISE_T = 4,
  TOWER_ON = true, TOWER = { x = -2899, z = 6248 }, TOWER_R = 14, TOWER_CLEAR_ALT = 80,
  FLIP_AH = 9,
  BELLY_ON = true, BELLY_TILT = 70, FLIP_ALT = 900, FLIP_STOP_K = 1.5, FLIP_BASE = 120, FLIP_DROP = 450, FLIP_VH = 20,
  ARMS_MAX_XZ = 3.5, ARMS_FORCE_ALT = 9, ARMS_FORCE_V = 2, ARMS_FORCE_XZ = 2.5,
  EBRAKE_V = 4, EBRAKE_K = 1.3, EBRAKE_MAX = 0.2, EBRAKE_SLEW = 0.4, EBRAKE_ALT = 25, EBRAKE_MIN_DIST = 20,
  ATT_MIN_ERR = 0.03, ATT_MIN_T = 0.08, ATT_MIN_ALT = 25,
  -- SIDE ENTRY: above the arms the aim is ENTRY_OFFS m outside them, below (ARM_TOP-ARM_THICK) it slides to the pad
  ENTRY_ON = true,
  ENTRY_OFFS = 14,
  ENTRY_ARM_TOP = 44,
  ENTRY_ARM_THICK = 8,
  ENTRY_ALT_END = 5,
  -- FAST ENTRY: vertical = stopping curve to the glide-line floor (sqrt profile), not a fixed 5 m/s crawl
  ENTRY_VS = 30,        -- hard cap of descent speed during entry
  ENTRY_VS_IN = 5.5,      -- cap below ARM_TOP+8
  ENTRY_AF = 2.2,       -- assumed net decel of the stop curve to floor/ground (m/s^2, real capacity ~8)
  ENTRY_KF = 1.2,       -- linear part of the curve near the floor (1/s)
  ENTRY_KG = 0.3,       -- ground cap: v <= vt + KG*alt
  ENTRY_VFF_MAX = 4,    -- feed-forward of descent along the glide line
  ENTRY_CLIMB = 0,
  ENTRY_CREEP = 2.5,
  ENTRY_AF_ARM = 3.0,
  ENTRY_GO_MARGIN = 1.5, -- aim switches from the stand-off point to the pad when alt <= ARM_BOT + this
  ENTRY_VMAX_IN = 2.2,
  -- glide line alt(d) = ARM_TOP-ARM_THICK + (d-ENTRY_OFFS)*ENTRY_SLOPE
  ENTRY_SLOPE = 0.6,
  ENTRY_FAR_ALT = 70,
  ENTRY_TGK = 10,
  ENTRY_ML = 0.15, ENTRY_ML_IN = 0.07, ENTRY_ML_ALT = 260, ENTRY_SLEW = 0.25, ENTRY_SLEW_IN = 0.3, ENTRY_AMT = 0.02, ENTRY_AERR = 0.04,
  ENTRY_VMAX = 8, ENTRY_K = 0.3, ENTRY_KV = 0.8, ENTRY_K_IN = 0.35, ENTRY_KV_IN = 0.7, ENTRY_ALAG = 0.4, ENTRY_ABR = 1.2, ENTRY_LAG = 1.5, ENTRY_VDESC = 6, ENTRY_IN = 2,
  LEAN_EFF = 1.0,
  COM_UP = 12.8, COM_K = 0.516,   -- fitted from the log: v_pod = v_com + 12.8 * pitch_rate, feet = pod + 24.8 * pitch_rate
  ENTRY_SLIDE_V = 1000,  -- no slide: at go-in the aim is the pad itself (the slide made the ship back out and hang)
  ENTRY_ABS_ABR = 0.6,   -- assumed real braking (m/s^2) for the absolute speed cap near the pad
  ENTRY_ABS_LAG = 1.5,   -- s, attitude lag lead for that cap
  ENTRY_LAT_K = 0.6, ENTRY_LAT_V = 1.2, ENTRY_LAT_OK = 0.7, ENTRY_LAT_W = 1.3,  -- lateral hold on the arms axis
  LOW_LEAN_ALT = 20, LOW_LEAN = 0.10,
  ENTRY_VM_G0 = 0.8, ENTRY_VM_GK = 0.25,
  LOG = "landing_sh.log",
  -- ONE MANEUVER: belly fall -> one flip-and-burn that accelerates to the tower and brakes over the entry point.
  -- FAST_ON = false returns the old flip + cruise.
  FAST_ON = true,
  FAST_GATE = 135,     -- hand over to the old landing burn here
  FAST_AB = 4,        -- planned horizontal accel/brake, m/s^2
  FAST_VMAX = 25,      -- max horizontal speed
  FAST_TILT = 25,      -- max lean, deg
  FAST_SLEW = 0.25,     -- lean rate, rad/s
  FAST_KV = 1.4, FAST_KP = 0.8,
  FAST_VS = 24,        -- descent speed at the gate
  FAST_AV = 7,         -- planned vertical braking
  FAST_AVMAX = 10,
  FAST_LAG = 1.0,      -- s, time lost on tilting
  FAST_FLIP_T = 2.0,   -- s, flip lead
  FAST_MARGIN = 20,    -- m, bigger = flip earlier
  FAST_TAPER = 80,     -- m above the gate where the lean starts to shrink
  -- WAIT (land mode): do not descend faster than the horizontal distance can be covered
  WAIT_ON = true,
  WAIT_A = 1.6,          -- assumed horizontal accel/brake, m/s^2
  WAIT_LAG = 2.0,        -- s, attitude response
  WAIT_CRUISE_ALT = 100, -- cruise: altitude that must be left when we arrive
  WAIT_CRUISE_VS = 6,    -- cruise: never ask for less descent speed than this
  WAIT_ALT = 30,         -- burn: hover here until over the pad
  WAIT_R = 3, WAIT_V = 1.5, -- over the pad = closer than WAIT_R and slower than WAIT_V
  WAIT_COMMIT = 6,       -- below this altitude just land
  WAIT_MAX = 20,         -- s of limiting in the burn, then give up and land (fuel)
}
local C = CONFIG
-- simulator-tuned values override CONFIG (delete this block to revert)
local TUNED = {
  BIAS_KI = 0.2036,
  BRAKE_LAG = 2.2723,
  CLOSE_VK = 0.1298,
  CRUISE_ACC = 1.344,
  CRUISE_ALAG = 1.1066,
  CRUISE_KPOS = 0.1567,
  CRUISE_LEAD = 2.2342,
  CRUISE_LEAN = 0.5416,
  CRUISE_SLEW = 0.614,
  CRUISE_VK = 0.05,
  CT_END = 90,   -- was 120.865: hand off lower, the new entry no longer needs 120 m to crawl in
  FLIP_AH = 9.1928,
  FLIP_BASE = 103.895,
  GLIDE_VS = 26,   -- was 18.29 (tuner): 30+ s of powered hover-descent burned the fuel
  LEAN_SLEW = 0.1,
  MAX_LEAN = 0.1867,
  ML_BASE = 0.0305,
  ML_K = 0.0053,
  ML_LOW = 0.1019,
  SAFE_ALT_FULL = 745.561,
  SAFE_ALT_ZERO = 421.586,
  SAFE_OFFS = 30,
}
for k, v in pairs(TUNED) do C[k] = v end
local calibLoaded = false
if fs.exists("calib.lua") then
  local ok, cal = pcall(dofile, "calib.lua")
  if ok and type(cal) == "table" and type(cal.TARGET) == "table"
     and tonumber(cal.TARGET.x) and tonumber(cal.TARGET.y) and tonumber(cal.TARGET.z) then
    C.TARGET = { x = cal.TARGET.x, y = cal.TARGET.y, z = cal.TARGET.z }
    calibLoaded = true
    if type(cal.ARMS_DIR) == "table" and tonumber(cal.ARMS_DIR.x) and tonumber(cal.ARMS_DIR.z) then
      C.ARMS_DIR = { x = cal.ARMS_DIR.x, z = cal.ARMS_DIR.z }
    end
    if tonumber(cal.ROLL_OFFSET) then C.ROLL_OFFSET = cal.ROLL_OFFSET end
  end
end
if MODE == "land" then
  C.ARMS_ON = false
  C.ARMS_DIR = nil
  C.ENTRY_ARM_TOP = 8
  C.ENTRY_ARM_THICK = 8
  C.ENTRY_ALT_END = 0
end
print(("target %.1f %.1f %.1f (%s)"):format(C.TARGET.x, C.TARGET.y, C.TARGET.z, calibLoaded and "calib.lua" or "CONFIG, no calib.lua!"))
local G = {
  VEC = 0.1499,
  TOP_F = 0.0096, BOT_F = 0.0058, YAW_R = 0.0133, YAW_L = 0.0144,
  ZAV_L = 0.0048, ZAV_R = 0.0057,
  GIM_N = 0.0054, GIM_S = 0.0021, GIM_W = 0.0051, GIM_E = 0.0039, GIM_REF_VEC = 8,
}
local L = {
  rcs_tl = { "computercraft:printed_page", "computercraft:printed_page" },
  rcs_tr = { "create_connected:shear_pin", "create_connected:shear_pin" },
  rcs_bl = { "computercraft:speaker", "computercraft:speaker" },
  rcs_br = { "computercraft:printer", "computercraft:printer" },
  zav_l = { "minecraft:gold_ingot", "minecraft:gold_ingot" },
  zav_r = { "minecraft:nautilus_shell", "minecraft:nautilus_shell" },
  vac = { "minecraft:armadillo_scute", "minecraft:armadillo_scute" },
  vec = { "minecraft:bone_meal", "minecraft:bone_meal" },
  gim_n = { "createpropulsion:oxidizer_bucket", "createpropulsion:oxidizer_bucket" },
  gim_s = { "simulated:rope_coupling", "simulated:rope_coupling" },
  gim_w = { "createpropulsion:solid_burner", "createpropulsion:solid_burner" },
  gim_e = { "createpropulsion:tempered_wing", "createpropulsion:tempered_wing" },
}

local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end
local unpackFn = table.unpack or unpack
local function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi end return v end
local function pos(v) return v > 0 and v or 0 end
local GT = {{0,11},{2000,11},{2017,10.9408},{2500,9.1707},{3000,7.3363},{4000,3.6688},{5000,0.0069}}
local function gAt(alt)
  if alt <= GT[1][1] then return GT[1][2] end
  for i = 2, #GT do
    local a, b = GT[i-1], GT[i]
    if alt <= b[1] then return a[2] + (b[2]-a[2]) * (alt-a[1]) / (b[1]-a[1]) end
  end
  return 0
end

local bridge = peripheral.find("redstone_link_bridge")
assert(bridge, "redstone_link_bridge not found")
assert(type(sublevel) == "table" and sublevel.getLogicalPose, "sublevel API not found")

local cache, pending, order, acc = {}, {}, {}, {}
local function out(key, v)
  local a = (acc[key] or 0) + clamp(v, 0, 15)
  local o = clamp(math.floor(a + 0.5), 0, 15)
  acc[key] = clamp(a - o, -1, 1)
  if cache[key] ~= o then
    cache[key] = o
    if pending[key] == nil then order[#order + 1] = key end
    pending[key] = o
  end
end
local function flush()
  local n = #order
  if n == 0 then return end
  local ord, lv = order, pending
  order, pending = {}, {}
  local fns = {}
  for i = 1, n do
    local k = ord[i]
    fns[i] = function() bridge.sendLinkSignal(L[k][1], L[k][2], lv[k]) end
  end
  if n == 1 then fns[1]() else parallel.waitForAll(unpackFn(fns)) end
end
local function allZero()
  for k in pairs(L) do acc[k] = 0; out(k, 0) end
  flush()
end

local function quat(q)
  local x, y, z, w
  if type(q.v) == "table" then x, y, z, w = q.v.x, q.v.y, q.v.z, q.a else x, y, z, w = q.x, q.y, q.z, q.w end
  x, y, z, w = tonumber(x), tonumber(y), tonumber(z), tonumber(w)
  if not (x and y and z and w) then return nil end
  local l = math.sqrt(x*x + y*y + z*z + w*w)
  if l < 1e-6 then return nil end
  return x/l, y/l, z/l, w/l
end
local function rot(qx, qy, qz, qw, a, b, c)
  local tx, ty, tz = 2*(qy*c - qz*b), 2*(qz*a - qx*c), 2*(qx*b - qy*a)
  return a + qw*tx + (qy*tz - qz*ty), b + qw*ty + (qz*tx - qx*tz), c + qw*tz + (qx*ty - qy*tx)
end
local function read()
  local okp, pose, okv, v, okw, w
  parallel.waitForAll(
    function() okp, pose = pcall(sublevel.getLogicalPose) end,
    function() okv, v = pcall(sublevel.getLinearVelocity) end,
    function() okw, w = pcall(sublevel.getAngularVelocity) end)
  if not (okp and okv and okw and type(pose) == "table" and pose.orientation and pose.position) then return nil end
  local qx, qy, qz, qw = quat(pose.orientation)
  if not qx then return nil end
  local ux, uy, uz = rot(qx, qy, qz, qw, 0, 1, 0)
  local fx, fy, fz = rot(qx, qy, qz, qw, 0, 0, 1)
  local rx, ry, rz = rot(qx, qy, qz, qw, 1, 0, 0)
  local fl, rl = math.sqrt(fx*fx + fz*fz), math.sqrt(rx*rx + rz*rz)
  if fl < 1e-3 or rl < 1e-3 then return nil end
  local wwx, wwy, wwz = rot(qx, qy, qz, qw, w.x, w.y, w.z)
  return {
    px = pose.position.x, py = pose.position.y, pz = pose.position.z,
    vx = v.x, vy = v.y, vz = v.z,
    wR = w.x, wU = w.y, wF = w.z,
    wwx = wwx, wwy = wwy, wwz = wwz,
    ux = ux, uy = uy, uz = uz,
    fx = fx/fl, fz = fz/fl, rx = rx/rl, rz = rz/rl, fy = fy, ry = ry,
    tilt = math.deg(math.acos(clamp(uy, -1, 1))),
  }
end

local function attitude(tF, tR, lc, lw, vecLevel, kT)
  local gs = vecLevel / G.GIM_REF_VEC * kT
  local sh = C.GIM_ON and C.GIM_SHARE * clamp((vecLevel - 1) / 5, 0, 1) or 0
  local rF, rR = tF * (1 - sh), tR * (1 - sh)
  local gF, gR = tF * sh, tR * sh
  local top, bot = pos(-rF) / G.TOP_F, pos(rF) / G.BOT_F
  out("rcs_tl", top / 2 + lc); out("rcs_tr", top / 2 + lw)
  out("rcs_bl", bot / 2 + lc); out("rcs_br", bot / 2 + lw)
  out("zav_l", pos(rR) / G.ZAV_L); out("zav_r", pos(-rR) / G.ZAV_R)
  if vecLevel > 0 and C.GIM_ON then
    out("gim_n", pos(gF) / (G.GIM_N * gs)); out("gim_s", pos(-gF) / (G.GIM_S * gs))
    out("gim_w", pos(gR) / (G.GIM_W * gs)); out("gim_e", pos(-gR) / (G.GIM_E * gs))
  else
    out("gim_n", 0); out("gim_s", 0); out("gim_w", 0); out("gim_e", 0)
  end
end

local logf = fs.open(C.LOG, "w")
local logBytes = 0
local function log(s)
  if logf and logBytes < C.LOG_BUDGET then logf.writeLine(s); logBytes = logBytes + #s + 1 end
end
print(("kT0=%.1f aMax0=%.1f"):format(C.THRUST_MULT, G.VEC * 15 * C.THRUST_MULT))
log(("start landing_sh v3 kT0=%.2f drag=%.5f ct_vec=%d belly_tilt=%d roll_hold=%s roll_sign=%d roll_off=%.1f trim=%.1f arms=%s"):format(C.THRUST_MULT, C.DRAG_K, C.CT_VEC, C.BELLY_TILT, tostring(C.ROLL_HOLD), C.ROLL_SIGN, C.ROLL_OFFSET, C.ROLL_TRIM, C.ARMS_DIR and "yes" or "no"))
print("Started, Ctrl+T aborts")

local function vecFor(aDes, kT)
  if aDes <= 0.5 then return 0 end
  return clamp(aDes / (G.VEC * kT), C.VEC_MIN, 15)
end

local ARMS = { "railways:light_gray_locometal_pillar", "railways:light_gray_locometal_pillar" }
local function setArms(level)
  if not C.ARMS_ON then return end
  local ok, e = pcall(bridge.sendLinkSignal, ARMS[1], ARMS[2], level)
  if not ok then print("arms signal error: " .. tostring(e)) end
end
local clampT0, clampEnd = nil, nil
local armsOffAt = nil
-- single pulse: send CLOSE once, then drop the signal to 0 after ARMS_PULSE_T
local function armsTick()
  if armsOffAt and os.clock() >= armsOffAt then
    setArms(C.ARMS_OPEN); armsOffAt = nil
    log("ARMS PULSE end (signal 0)")
  end
end
local function startClamp()
  if C.ARMS_ON and not clampT0 then
    clampT0 = os.clock()
    setArms(C.ARMS_CLOSE)
    armsOffAt = clampT0 + C.ARMS_PULSE_T
    log(("ARMS PULSE sent t=%.2f"):format(clampT0)); print("arms pulse sent")
  end
end
local function releaseArms(now) armsTick() end
setArms(C.ARMS_OPEN)

local function rampDown(a0, kT)
  for k in pairs(L) do if k ~= "vec" then acc[k] = 0; out(k, 0) end end
  local t0 = os.clock()
  while true do
    local el = os.clock() - t0
    releaseArms(os.clock())
    if el >= C.THRUST_RAMP then break end
    out("vec", vecFor(a0 * (1 - el / C.THRUST_RAMP), kT)); flush()
    sleep(0.05)
  end
  log("RAMP DONE"); print("engines off: thrust ramped down"); allZero()
end
local function endFlight(reason, d, a0, kT)
  log(("END(%s) dist=%.2f a0=%.1f%s"):format(reason, d, a0, d > C.MISS_XZ and " OFF-PAD" or ""))
  print(("landed (%s), %.1f m from the pad centre"):format(reason, d))
  clampEnd = os.clock()
  if d <= C.ARMS_MAX_XZ then
    startClamp(); print("arms closed (" .. reason .. ")")
  elseif clampT0 then
    log("ARMS pulse was already sent (miss)")
  end
  rampDown(a0, kT)
end

local FLAPS = { "dndecor:black_velvet_block", "minecraft:jungle_trapdoor" }
local flapsDone, flapsOffAt = false, nil
if C.FLAPS_ON then pcall(bridge.sendLinkSignal, FLAPS[1], FLAPS[2], 0) end
local function closeFlaps()
  if flapsDone or not C.FLAPS_ON then return end
  flapsDone = true
  local ok, e = pcall(bridge.sendLinkSignal, FLAPS[1], FLAPS[2], C.FLAPS_LEVEL)
  if not ok then log("FLAPS signal error: " .. tostring(e)); print("flaps signal error: " .. tostring(e)) end
  if C.FLAPS_PULSE then flapsOffAt = os.clock() + C.FLAPS_PULSE_T end
  log("FLAPS closed (link level " .. C.FLAPS_LEVEL .. ")")
  print("flaps: closing")
end
local function flapsTick()
  if flapsOffAt and os.clock() >= flapsOffAt then
    flapsOffAt = nil
    pcall(bridge.sendLinkSignal, FLAPS[1], FLAPS[2], 0)
  end
end

-- entry horizontal accel command. Kept outside run() (Lua limit: 200 locals per function).
-- ABSOLUTE speed cap toward the pad centre: the aim slides ahead of us, so the relative profile alone let us
-- carry 4-5 m/s past the pad and hit the inner side of the arms. Never go faster than we can stop at the pad.
local function entryAccel(inside, kv, ux_, uz_, vm, evx, evz, aimVx, aimVz, aff, ramp, cx, cz, rvx, rvz)
  local tvx, tvz = ux_ * vm, uz_ * vm   -- wanted velocity relative to the (sliding) aim
  if inside then
    local ppx, ppz = C.TARGET.x + C.AIM_X - cx, C.TARGET.z + C.AIM_Z - cz
    local pd = math.sqrt(ppx * ppx + ppz * ppz)
    if pd > 0.3 then
      local upx, upz = ppx / pd, ppz / pd
      local vabs = rvx * upx + rvz * upz
      local dP = math.max(pd - math.max(vabs, 0) * C.ENTRY_ABS_LAG, 0)
      local vcap = math.sqrt(2 * C.ENTRY_ABS_ABR * dP) + 0.2
      local vdx, vdz = tvx + aimVx, tvz + aimVz
      local comp = vdx * upx + vdz * upz
      if comp > vcap then
        vdx, vdz = vdx - upx * (comp - vcap), vdz - upz * (comp - vcap)
        tvx, tvz = vdx - aimVx, vdz - aimVz
      end
    end
  end
  if inside and C.ARMS_DIR then
    -- stay on the arms axis: the arms are narrow (~2 m), a 1.8 m lateral offset hit the side of the arms.
    -- Lateral speed is commanded directly and the way IN is slowed while the lateral error is large.
    local ax_, az_ = -C.ARMS_DIR.x, -C.ARMS_DIR.z   -- axis pointing away from the pad
    local lx_, lz_ = -az_, ax_
    local lat = (cx - C.TARGET.x - C.AIM_X) * lx_ + (cz - C.TARGET.z - C.AIM_Z) * lz_
    local tva = tvx * ax_ + tvz * az_
    local tvl = -clamp(C.ENTRY_LAT_K * lat, -C.ENTRY_LAT_V, C.ENTRY_LAT_V)
    if tva < 0 then tva = tva * clamp(1 - (math.abs(lat) - C.ENTRY_LAT_OK) / C.ENTRY_LAT_W, 0.15, 1) end
    tvx, tvz = tva * ax_ + tvl * lx_, tva * az_ + tvl * lz_
  end
  return (kv * (tvx - evx) - ux_ * aff) * ramp, (kv * (tvz - evz) - uz_ * aff) * ramp
end

-- time needed to get over the pad and stop (vcl > 0 = closing). Outside run() because of the locals limit.
local function timeToPad(dist, vcl, v)
  local t = math.max(2 * math.sqrt(dist / C.WAIT_A) - pos(vcl) / C.WAIT_A, 0) + pos(-vcl) / C.WAIT_A
  return C.WAIT_LAG + math.max(t, v / C.WAIT_A)
end

-- one-maneuver guidance (outside run() because of the locals limit)
local function fastState(s, fvx, fvz)
  local px, pz = C.TARGET.x + C.AIM_X, C.TARGET.z + C.AIM_Z
  if C.ARMS_DIR and C.ENTRY_ON then
    px, pz = px - C.ARMS_DIR.x * (C.ENTRY_OFFS + 0.5), pz - C.ARMS_DIR.z * (C.ENTRY_OFFS + 0.5)
  end
  local dx, dz = px - (s.px + C.COM_UP * s.ux), pz - (s.pz + C.COM_UP * s.uz)
  local d = math.sqrt(dx * dx + dz * dz)
  local ux, uz = 0, 0
  if d > 0.3 then ux, uz = dx / d, dz / d end
  return d, ux, uz, s.vx + (s.vx - fvx) * C.COM_K, s.vz + (s.vz - fvz) * C.COM_K
end
local function fastTrigger(s, alt, vs, g, fvx, fvz)
  local d, ux, uz, vx, vz = fastState(s, fvx, fvz)
  local vc = vx * ux + vz * uz
  local a, vm, L = C.FAST_AB, C.FAST_VMAX, C.FAST_FLIP_T
  local t = d < vm * vm / a and 2 * math.sqrt(d / a) or d / vm + vm / a
  t = pos(t - pos(vc) / a) + C.FAST_LAG
  local pvs = vs - (g + C.DRAG_K * vs * math.abs(vs)) * L
  local ph = alt - C.FAST_GATE + (vs + pvs) / 2 * L
  local need = math.max((C.FAST_VS - pvs) / 2 * t, (pvs * pvs - C.FAST_VS ^ 2) / (2 * C.FAST_AV))
  return ph <= need + C.FAST_MARGIN, d, t
end
-- returns the wanted lean (world x, z, radians) and the wanted thrust along body-up
local function fastGuide(s, alt, vs, g, fvx, fvz)
  local d, ux, uz, vx, vz = fastState(s, fvx, fvz)
  local h = math.max(alt - C.FAST_GATE, 0)
  local a, c = C.FAST_AB, C.FAST_AB / C.FAST_KP
  local vc = vx * ux + vz * uz
  local t = math.max(d < 200 and 2 * math.sqrt(d / a) or d / C.FAST_VMAX + C.FAST_VMAX / a, 1)
  local ays = vs < -C.FAST_VS and (vs * vs - C.FAST_VS ^ 2) / (2 * math.max(h, 10)) or 0
  local vwant = math.min(math.max(C.FAST_VS, 2 * h / t - C.FAST_VS), 90)
  local av = (-vwant - vs) * 0.8
  if ays > 0 then av = math.max(ays, av) end   -- ays = 0 must not block a commanded descent
  local ay = clamp(av, -6, C.FAST_AVMAX)
  local fy = math.max(ay + g + C.DRAG_K * vs * math.abs(vs), 4)
  local db = pos(d - pos(vc) * C.FAST_LAG * 0.5)
  local vcmd = math.min(C.FAST_VMAX, math.sqrt(2 * a * db + c * c) - c)
  local up = math.max(s.uy, 0.5)
  local pvx, pvz = vx + 0.6 * g * s.ux / up, vz + 0.6 * g * s.uz / up
  local ax, az = C.FAST_KV * (ux * vcmd - pvx), C.FAST_KV * (uz * vcmd - pvz)
  if vcmd < C.FAST_VMAX - 0.1 and vc > 1 and vc > 0.7 * vcmd then
    local ff = a * vcmd / (vcmd + c)
    ax, az = ax - ux * ff, az - uz * ff
  end
  local m = math.sqrt(ax * ax + az * az)
  local lean = math.min(atan2(m, fy), math.rad(C.FAST_TILT) * clamp(h / C.FAST_TAPER, 0.25, 1))
  local wx, wz = 0, 0
  if m > 1e-3 then wx, wz = ax / m * lean, az / m * lean end
  -- never drop the thrust because of a wrong lean: it has to hold the vertical speed, and without thrust the gimbal cannot turn the ship back
  return wx, wz, math.max(ax * s.ux + fy * s.uy + az * s.uz, 0.9 * fy / math.max(s.uy, 0.6), 7.5)
end

local function run()
  local fastGo, fastDone = false, not C.FAST_ON
  local waitT, waitLogged = 0, false
  local burn, trim, burnT0 = false, 0, 0
  local kT = C.THRUST_MULT
  local rF, rR, last = 0, 0, os.clock()
  local pdF, pdR, pA = 0, 0, 0
  local pvs, puy
  local n, stale, lastSig = 0, 0, nil
  local first, still, rest = true, 0, 0
  local iF, iR = 0, 0
  local aligned, holdS, holdUsed = false, C.HOLD_ALT, 0
  local pdesVS = 0
  local glide = false
  local gvw = 0
  local rollHead = 0
  local staleLogged = false
  local ctReg = false
  local rollI = 0
  local biasX, biasZ = 0, 0
  local cruiseDone, cruiseBrk = not C.CRUISE_ON, false
  local cruiseEndT, towerHold, towerLogged = nil, false, false
  local cruiseA = { ax = 0, az = 0 }
  local entryA = { ax = 0, az = 0 }
  local bellyF, bellyR, bellyEnded = nil, nil, false
  local entryLogged, entryIn, entryGo = false, false, false
  local sfCur = nil
  local fMin = math.huge
  while true do
    local s = read()
    if not s then allZero(); sleep(0.05)
    else
      local now = os.clock(); local dt = clamp(now - last, 0.02, 0.5); last = now
      flapsTick(); armsTick()
      local fd = -C.DECK_ALT
      local rx_, ry_, rz_ = fd * s.ux, fd * s.uy, fd * s.uz
      local finX, finY, finZ = s.px + rx_, s.py + ry_, s.pz + rz_
      local fvx = s.vx + (s.wwy * rz_ - s.wwz * ry_)
      local fvz = s.vz + (s.wwx * ry_ - s.wwy * rx_)
      local alt = finY - C.TARGET.y
      local altc = math.max(alt, 0)
      if alt < C.FLAPS_ALT or (burn and s.tilt < 30) then closeFlaps() end
      local kcp
      if altc < C.POS_ROT_ALT then kcp = C.CP_LOW - (C.CP_LOW - C.CP_K) * altc / C.POS_ROT_ALT
      else kcp = C.CP_K * clamp((C.BODY_FADE - altc) / (C.BODY_FADE - C.POS_ROT_ALT), 0, 1) end
      if C.ENTRY_ON and burn then kcp = clamp((12 - altc) / 7, 0, 1) end
      local comMode = C.ENTRY_ON and burn
      local cOff = comMode and C.COM_UP or fd * kcp
      local cx, cz = s.px + cOff * s.ux, s.pz + cOff * s.uz
      local vcom = math.sqrt(s.vx * s.vx + s.vz * s.vz)
      local nvx, nvz = s.vx + (fvx - s.vx) * kcp * C.KFV, s.vz + (fvz - s.vz) * kcp * C.KFV
      if comMode then
        -- the centre of mass is COM_UP m ABOVE the pose origin: its velocity is the pod velocity minus the rotation term
        nvx, nvz = s.vx + (s.vx - fvx) * C.COM_K, s.vz + (s.vz - fvz) * C.COM_K
        vcom = math.sqrt(nvx * nvx + nvz * nvz)
      end
      local vs = s.vy
      local g = gAt(alt)
      local sx, sz = 0, 0
      local aimVx, aimVz = 0, 0
      local avx, avz = 0, 0
      local entryAIn = C.ENTRY_ARM_TOP - C.ENTRY_ARM_THICK
      if C.ARMS_DIR then
        local sf = 0
        if C.SAFE_OFFS > 0 then sf = C.SAFE_OFFS * clamp((alt - C.SAFE_ALT_ZERO) / (C.SAFE_ALT_FULL - C.SAFE_ALT_ZERO), 0, 1) end
        if C.ENTRY_ON and not burn then
          -- same stand-off point before and after the burn: no 50 m jump of the aim at ignition
          sf = math.max(sf, C.ENTRY_OFFS + 0.5)
        elseif C.ENTRY_ON then
          if alt <= entryAIn + C.ENTRY_GO_MARGIN then
            if not entryGo then
              entryGo = true
              log(("ENTRY go-in alt=%.1f vs=%.1f tilt=%.1f vc=%.1f"):format(alt, vs, s.tilt, vcom))
            end
          elseif alt > entryAIn + 15 then entryGo = false end
          if not entryGo then sf = math.max(sf, C.ENTRY_OFFS + 0.5) end
        end
        if sfCur == nil or not (burn and C.ENTRY_ON) then sfCur = sf end
        local sfPrev = sfCur
        sfCur = sfCur + clamp(sf - sfCur, -C.ENTRY_SLIDE_V * dt, C.ENTRY_SLIDE_V * dt)
        aimVx, aimVz = -C.ARMS_DIR.x * (sfCur - sfPrev) / dt, -C.ARMS_DIR.z * (sfCur - sfPrev) / dt
        -- the aim now jumps straight to the pad at go-in (no slide): that step is not a real aim velocity
        if math.abs(sfCur - sfPrev) > 8 * dt then aimVx, aimVz = 0, 0 end
        sf = sfCur
        sx, sz = -C.ARMS_DIR.x * sf, -C.ARMS_DIR.z * sf
      end
      local rvx, rvz = nvx, nvz
      local dx, dz = C.TARGET.x + C.AIM_X + sx - cx, C.TARGET.z + C.AIM_Z + sz - cz
      local dist = math.sqrt(dx*dx + dz*dz)
      local dpad = math.sqrt((C.TARGET.x + C.AIM_X - cx)^2 + (C.TARGET.z + C.AIM_Z - cz)^2)
      local tdist = math.sqrt((C.TARGET.x - finX)^2 + (C.TARGET.z - finZ)^2)
      local outOff = C.ARMS_DIR and -((finX - C.TARGET.x) * C.ARMS_DIR.x + (finZ - C.TARGET.z) * C.ARMS_DIR.z) or 0
      local vhor = math.sqrt(fvx*fvx + fvz*fvz)
      local tb = 1
      if C.ARMS_DIR and alt < C.TB_ALT and not C.ENTRY_ON then tb = 1 + C.TOWER_BOOST * clamp(pos(-(dx * C.ARMS_DIR.x + dz * C.ARMS_DIR.z)) / 2, 0, 1) * clamp((C.TB_R - dist) / 3, 0, 1) end
      local towerLim = nil
      towerHold = false
      if C.TOWER_ON and C.TOWER then
        local sdx, sdz = C.TARGET.x - finX, C.TARGET.z - finZ
        local l2 = sdx*sdx + sdz*sdz
        local tx, tz = C.TOWER.x - finX, C.TOWER.z - finZ
        local dT = math.sqrt(tx*tx + tz*tz)
        local tt = l2 > 1e-6 and clamp((tx*sdx + tz*sdz) / l2, 0, 1) or 0
        local qx_, qz_ = tt * sdx, tt * sdz
        local pathD = math.sqrt((tx - qx_)^2 + (tz - qz_)^2)
        if pathD < C.TOWER_R then
          towerHold = true
          local sp = math.max(vhor, 4)
          local tK = math.max(dT - C.TOWER_R, 0) / sp
          if dT <= C.TOWER_R then
            towerLim = alt < C.TOWER_CLEAR_ALT + 5 and -3 or 0
          else
            towerLim = clamp((alt - C.TOWER_CLEAR_ALT) / math.max(tK, 1), -3, 1000)
          end
          if not towerLogged then
            towerLogged = true
            log(("TOWER keep-out active alt=%.0f dT=%.0f pathD=%.1f lim=%.1f"):format(alt, dT, pathD, towerLim))
          end
        end
      end
      if first then
        first = false
        do
          local lx0, lz0
          if C.HDG_AXIS == "F" then lx0, lz0 = s.fx, s.fz else lx0, lz0 = s.rx, s.rz end
          rollHead = atan2(lz0 * C.HDG_SIGN, lx0 * C.HDG_SIGN)
        end
        log(("INIT alt=%.1f dist=%.1f pos=%.1f,%.1f,%.1f target=%.1f,%.1f,%.1f calib=%s"):format(alt, dist, s.px, s.py, s.pz, C.TARGET.x, C.TARGET.y, C.TARGET.z, calibLoaded and "yes" or "no"))
        print(("alt %.0f m, distance to the pad %.0f m"):format(alt, dist))
        if dist > C.NAV_WARN then print(("WARNING: pad is %.0f m away"):format(dist)) end
      end
      if not cruiseDone then
        local ux0, uz0 = 0, 0
        if dist > 0.5 then ux0, uz0 = dx / dist, dz / dist end
        local vcl0 = nvx * ux0 + nvz * uz0
        local vtot0 = math.sqrt(nvx * nvx + nvz * nvz)
        if burn or alt < C.CRUISE_ALT_MIN then
          cruiseDone = true
          cruiseEndT = now
          log(("CRUISE done alt=%.0f dist=%.0f vcl=%.1f tilt=%.1f"):format(alt, dist, vcl0, s.tilt))
        end
      end
      local th = math.rad(s.tilt)
      local sn = math.sin(th)
      local kA = (sn > 1e-3) and th / sn or 0
      local leanF, leanR = -s.fy * kA, -s.ry * kA
      if sn <= 1e-3 and s.uy < 0 then leanF = th end
      rF = rF + (s.wR - rF) * C.RATE_SMOOTH
      rR = rR + (-s.wF - rR) * C.RATE_SMOOTH

      if burn and pvs and pvs < -2 and dt < 0.3 and (vs - pvs) / dt > C.IMPACT_ACC and alt < C.IMPACT_ALT and (math.abs(s.vx) + math.abs(s.vy) + math.abs(s.vz)) > 1e-3 then
        log(("LANDED(impact) alt=%.2f pvs=%.1f vs=%.1f tilt=%.1f dist=%.2f"):format(alt, pvs, vs, s.tilt, tdist))
        return endFlight("impact", tdist, pA, kT)
      end
      if burn and math.abs(vs) < C.STILL_VS and (alt < C.STILL_ALT or (alt < C.STILL_ALT_HI and pdesVS < -1.5)) then still = still + dt else still = 0 end
      if still > C.STILL_T then
        log(("LANDED(still) alt=%.2f tilt=%.1f dist=%.2f"):format(alt, s.tilt, tdist))
        return endFlight("still", tdist, pA, kT)
      end

      local thrA = G.VEC * (cache.vec or 0) * kT * s.uy
      if burn and alt < C.STILL_ALT_HI and math.abs(vs) < C.REST_VS and thrA < C.REST_G * g then rest = rest + dt else rest = 0 end
      if rest > C.REST_T then
        log(("LANDED(rest) alt=%.2f tilt=%.1f dist=%.2f thr=%.1f"):format(alt, s.tilt, tdist, thrA))
        return endFlight("rest", tdist, pA, kT)
      end

      if C.ADAPT and (burn or glide) and s.tilt < 20 and pvs and dt < 0.3 and stale == 0 and rest == 0 and math.abs(vs - pvs) > 1e-4 then
        local expected = G.VEC * (cache.vec or 0) * puy
        if expected > C.ADAPT_EXP_MIN then
          local meas = (vs - pvs) / dt + g + C.DRAG_K * vs * math.abs(vs)
          kT = clamp(kT + C.ADAPT_K * (clamp(meas / expected, 1, 20) - kT), C.KT_MIN, C.KT_MAX)
        end
      end
      pvs, puy = vs, s.uy

      local aMax = G.VEC * 15 * kT
      local stop = 0
      if vs < 0 then
        local vL = math.max(-vs - C.TOUCH_VS, 0)
        stop = C.A_PROF > 0 and (vL * vL / (2 * C.A_PROF) + vL * C.BURN_LAG * 0.5) or vL * (C.PROF_TAU + C.BURN_LAG * 0.5)
        if C.CONST_ON then
          local aNet = math.max(G.VEC * C.CT_VEC * kT - g, 0.5)
          local vh = C.CT_HAND_VS > 0 and C.CT_HAND_VS or C.TOUCH_VS
          stop = C.CT_END + math.max(vs * vs - vh * vh, 0) / (2 * aNet) + (-vs) * C.CT_LAG
        end
      end
      if not fastDone and not fastGo then
        local go, fd_, ft_ = fastTrigger(s, alt, vs, g, fvx, fvz)
        if go then
          fastGo = true
          log(("FAST flip alt=%.0f vs=%.1f d=%.0f t=%.1f"):format(alt, vs, fd_, ft_))
        end
      end
      if fastGo and not fastDone and alt <= C.FAST_GATE then
        fastDone, cruiseDone, glide = true, true, false
        burn = true; burnT0 = now - C.NAV_RAMP
        log(("BURN alt=%.1f vs=%.1f kT=%.2f dist=%.1f vc=%.2f tilt=%.1f"):format(alt, vs, kT, dist, vcom, s.tilt))
      end
      if fastDone and not burn and (cruiseDone or vs > -C.GLIDE_VS * 1.6 or alt < stop * 0.6) and alt < stop + (C.CONST_ON and 0 or C.GATE_ALT) + C.GLIDE_SLOPE * dist + C.GLIDE_NEAR * math.min(dist, C.NEAR_R) then
        burn = true; burnT0 = now; glide = false
        pdF, pdR = pdF * 0.45, pdR * 0.45
        log(("BURN alt=%.1f vs=%.1f kT=%.2f dist=%.1f"):format(alt, vs, kT, dist))
        if dist > 3 or vcom > 1.5 then log(("BURN OFF-TARGET dist=%.1f vc=%.2f tilt=%.1f"):format(dist, vcom, s.tilt)) end
      end
      if burn and alt <= C.CLAMP_ARM_ALT and vhor < 3 and ((tdist < C.CLAMP_START_XZ and vcom < C.CLAMP_START_V and s.tilt < C.CLAMP_START_TILT) or (alt < C.ARMS_FORCE_ALT and tdist < C.ARMS_FORCE_XZ and s.tilt < 8 and vcom < C.ARMS_FORCE_V)) then startClamp() end
      if burn and alt <= C.CLAMP_ARM_ALT and tdist < C.CLAMP_ARM_XZ and vcom < C.CLAMP_ARM_V and s.tilt < C.CLAMP_START_TILT then startClamp() end
      if burn and alt <= C.CUT_ALT and not (clampT0 and now - clampT0 < C.CLAMP_T and alt > -1.5) then
        log(("CUTOFF alt=%.2f vs=%.2f tilt=%.1f dist=%.2f vh=%.2f%s"):format(alt, vs, s.tilt, tdist, vhor, tdist > C.MISS_XZ and " OFF-PAD" or ""))
        return endFlight("cutoff", tdist, pA, kT)
      end

      local desF, desR, dF, dR = 0, 0, 0, 0
      local vec, aDes, desVS, hLog = 0, 0, 0, 0
      local cr = false
      local fnl = 0
      local flipAlt = math.max(C.FLIP_ALT, stop * C.FLIP_STOP_K, C.FLIP_BASE + C.FLIP_DROP + math.min(dist / C.FLIP_VH * C.GLIDE_VS, 200))
      local belly = C.BELLY_ON and not burn and not bellyEnded and alt > flipAlt
      if not fastDone then belly = C.BELLY_ON and not burn and not fastGo end
      if bellyF and not belly and not bellyEnded then
        bellyEnded = true
        log(("FLIP start alt=%.0f vs=%.1f dist=%.0f tilt=%.1f vc=%.1f"):format(alt, vs, dist, s.tilt, vcom))
      end
      if belly then
        if not bellyF then
          local m = math.sqrt(leanF * leanF + leanR * leanR)
          local k = (m > 0.05) and (math.rad(C.BELLY_TILT) / m) or 0
          if m <= 0.05 then bellyF, bellyR = 0, 0 else bellyF, bellyR = leanF * k, leanR * k end
          log(("BELLY hold alt=%.0f tilt=%.1f -> %.0f dist=%.0f"):format(alt, s.tilt, C.BELLY_TILT, dist))
        end
        desF, desR = bellyF, bellyR
        dF, dR = 0, 0
        aDes = 0; vec = 0
      elseif burn then
        if aligned then
          if alt > C.COMMIT_BODY and (dist > C.EXIT_XZ or vcom > C.EXIT_VH or s.tilt > C.CATCH_TILT * 2) then aligned = false end
        elseif dist < C.CATCH_XZ and vcom < C.CATCH_VH and s.tilt < C.CATCH_TILT then aligned = true end
        local funnel = (alt < C.COMMIT_ALT or holdUsed > C.HOLD_MAX) and 0 or (C.GLIDE_SLOPE * pos(dist - C.GLIDE_R0) + C.GLIDE_NEAR * clamp(dist - C.GLIDE_R0, 0, C.NEAR_R))
        local entrySl = 0
        if C.ENTRY_ON and alt >= C.COMMIT_ALT and holdUsed <= C.HOLD_MAX then
          local fd = dpad
          fd = dpad + 3 * pos(-outOff - 1)
          if fd >= C.ENTRY_OFFS then
            funnel = entryAIn + (fd - C.ENTRY_OFFS) * C.ENTRY_SLOPE; entrySl = C.ENTRY_SLOPE
          else
            entrySl = (entryAIn - C.ENTRY_ALT_END) / (C.ENTRY_OFFS - C.ENTRY_IN)
            local fin = clamp((fd - 0.5) / (C.ENTRY_IN - 0.5), 0, 1)
            funnel = C.ENTRY_ALT_END * fin + entrySl * pos(fd - C.ENTRY_IN)
          end
        end
        -- do not sink below the bottom of the arms before go-in (the ship used to slip inside the stand-off and drop)
        if C.ENTRY_ON and not entryGo then funnel = math.max(funnel, entryAIn) end
        if C.ENTRY_ON and alt < entryAIn + 3 then fMin = math.min(fMin, funnel); funnel = fMin else fMin = math.huge end
        fnl = funnel
        if alt < C.HOLD_ALT + funnel + 3 and holdS > 0 then holdUsed = holdUsed + dt end
        local holdT = (aligned or alt < C.COMMIT_ALT or holdUsed > C.HOLD_MAX) and 0 or C.HOLD_ALT
        holdS = holdS + clamp(holdT - holdS, -C.HOLD_RATE * dt, 40 * dt)
        local h = alt - (holdS + funnel)
        hLog = h
        local vt = math.max(C.HOLD_ALT > 0 and C.TOUCH_VS * (1 - holdS / C.HOLD_ALT) or C.TOUCH_VS, 0)
        local closing = dist > 0.5 and math.max((dx * rvx + dz * rvz) / dist, 0) or 0
        local sEff = entrySl > 0 and entrySl or C.GLIDE_SLOPE + ((dist > C.GLIDE_R0 and dist < C.GLIDE_R0 + C.NEAR_R) and C.GLIDE_NEAR or 0)
        local vff = funnel > 0 and sEff * closing or 0
        if C.ENTRY_ON then vff = math.min(vff, C.ENTRY_VFF_MAX) end
        local vProf = vt + (C.A_PROF > 0 and math.min(math.sqrt(2 * C.A_PROF * math.max(h, 0)), math.max(h, 0) / C.PROF_TAU_LOW) or math.max(h, 0) / C.PROF_TAU)
        if C.ENTRY_ON then
          -- stopping curve to the glide-line floor: fast while there is room, brakes only at the end
          local hh = math.max(h, 0)
          vProf = vt + math.min(math.sqrt(2 * C.ENTRY_AF * hh), C.ENTRY_KF * hh)
          local vtot = math.min(vProf + vff, C.ENTRY_VS)
          vtot = math.min(vtot, C.ENTRY_VS_IN + math.sqrt(2 * C.ENTRY_AF_ARM * pos(alt - (C.ENTRY_ARM_TOP + 8))))
          -- ground cap: soft touchdown for the arms
          local altp = math.max(alt, 0)
          vtot = math.min(vtot, vt + math.min(math.sqrt(2 * C.ENTRY_AF * altp), C.ENTRY_KG * altp))
          vProf = math.max(vtot - vff, 0)
          if not entryLogged and alt < C.ENTRY_ARM_TOP then
            entryLogged = true
            log(("ENTRY arm-top alt=%.1f out=%.1f tdist=%.1f vs=%.1f"):format(alt, outOff, tdist, vs))
          end
          if not entryIn and alt < entryAIn then
            entryIn = true
            log(("ENTRY flaps-below-arms, moving in alt=%.1f out=%.1f tdist=%.1f vs=%.1f"):format(alt, outOff, tdist, vs))
          end
        end
        if h >= 0 then desVS = -math.min(C.MAX_DESC, vProf + vff) elseif C.ENTRY_ON then desVS = -((alt > C.CUT_ALT + 1) and C.ENTRY_CREEP or 0.3) - vff else desVS = math.min(C.MAX_CLIMB, -0.5 * h) - vff end
        -- inside the ring at arm height: no sinking onto the arms (no climb: it limit-cycled at ARM_TOP+2)
        if C.ENTRY_ON and C.ARMS_DIR and alt > entryAIn + 1.5 and alt < C.ENTRY_ARM_TOP + 8 and dpad < C.ENTRY_OFFS - 9 then desVS = math.max(desVS, -0.5) end
        -- not inside the arms yet: slow the descent so there is time to slide in
        if C.ENTRY_ON and C.ARMS_DIR and entryGo and dpad > 2.5 then
          desVS = math.max(desVS, -math.max(pos(alt - 8) / (dpad / 1.6 + 1), 0.3))
        end
        -- far from the pad or still sliding: slow the descent, hover at WAIT_ALT if needed
        if C.WAIT_ON and MODE == "land" and alt > C.WAIT_COMMIT and waitT < C.WAIT_MAX
           and (dist > C.WAIT_R or vcom > C.WAIT_V) then
          local vcl = dist > 0.5 and (dx * rvx + dz * rvz) / dist or 0
          local vLim = pos(alt - C.WAIT_ALT) / timeToPad(dist, vcl, vcom)
          if -desVS > vLim then
            desVS = -vLim
            waitT = waitT + dt
            if not waitLogged then
              waitLogged = true
              log(("WAIT start alt=%.1f dist=%.1f vc=%.2f"):format(alt, dist, vcom))
            end
          end
        end
        local ev = desVS - vs
        local floorK = 1
        if ev < -C.FLOOR_EV0 and alt > C.FLOOR_RELAX_ALT then floorK = clamp(1 + (ev + C.FLOOR_EV0) * C.FLOOR_EV_K, C.FLOOR_MIN_K, 1) end
        if math.abs(ev) < 5 then trim = clamp(trim + C.TRIM_KI * ev * dt, -C.TRIM_LIM, C.TRIM_LIM) end
        aDes = clamp(math.max(g + trim + C.VS_KP_TR * ev, 0) / math.max(s.uy, 0.5), 0, aMax * 0.95)
        if s.uy < 0.2 then aDes = 0 end
        if s.uy >= 0.2 then
          aDes = math.max(aDes, C.TRACK_FLOOR * floorK * g / math.max(s.uy, 0.5))
          if pA > 0 then aDes = clamp(aDes, pA - C.A_SLEW_TR * dt, pA + C.A_SLEW_UP * dt) end
          aDes = math.min(aDes, aMax * 0.95)
        end
        if s.tilt > C.TILT_THR and alt > 200 then aDes = aDes * clamp(1 - (s.tilt - C.TILT_THR) / C.TILT_THR_W, 0.15, 1) end
        if alt <= C.FLOOR_ALT and s.uy >= 0.2 then
          aDes = math.max(aDes, C.A_FLOOR * floorK * g / math.max(s.uy, 0.5), pA - C.A_FALL * dt)
          aDes = math.min(aDes, aMax * 0.95)
        end
        aDes = math.min(aDes, pA + C.A_RISE * dt)
        if alt < C.A_CAP_ALT and ev < 1 and s.uy >= 0.2 then aDes = math.min(aDes, C.A_CAP_G * g / math.max(s.uy, 0.5)) end
        if alt < C.GROUND_ALT then
          trim = math.min(trim, C.TRIM_GROUND)
          if ev < 0.5 and s.uy >= 0.2 then aDes = math.min(aDes, C.GROUND_CAP_G * g / math.max(s.uy, 0.5)) end
        end

        local ml = clamp(C.ML_BASE + 0.0004 * alt, C.ML_MIN, C.MAX_LEAN)
        local qd = math.sqrt((dx - rvx * C.BRAKE_LAG)^2 + (dz - rvz * C.BRAKE_LAG)^2)
        ml = math.min(ml, C.ML_0 + C.ML_K * math.max(dist, qd) + C.ML_V * vcom)
        if aligned or alt < C.COMMIT_ALT + 4 then ml = math.min(ml, C.ML_NEAR) end
        if alt < C.LOW_ALT then ml = math.min(ml, C.ML_LOW) end
        ml = math.min(ml * tb, C.MAX_LEAN)
        if C.ENTRY_ON and alt < C.ENTRY_ML_ALT and alt > C.ENTRY_ALT_END and dist > 4 then ml = C.ENTRY_ML end
        if C.ENTRY_ON and alt < entryAIn + 12 and alt > C.ENTRY_ALT_END then ml = math.max(ml, C.ENTRY_ML_IN * clamp((math.max(dist, qd) + vcom) / 8, 0, 1)) end
        if C.ENTRY_ON and alt < C.LOW_LEAN_ALT then ml = math.min(ml, C.LOW_LEAN * clamp(altc / 10, 0.5, 1)) end
        local pdx, pdz = dx - rvx * C.BRAKE_LAG, dz - rvz * C.BRAKE_LAG
        local pdist = math.sqrt(pdx*pdx + pdz*pdz)
        local aref = math.max(aDes, g)
        local emerg = false
        local mlNorm = ml
        if not C.ENTRY_ON and closing > C.EBRAKE_V and alt > C.EBRAKE_ALT and dist > C.EBRAKE_MIN_DIST then
          local need = closing * closing / (2 * math.max(dist - 2, 3)) / aref
          if need * C.EBRAKE_K > ml then
            ml = math.min(need * C.EBRAKE_K, C.EBRAKE_MAX); emerg = true
          end
        end
        local tg = clamp(2 * math.max(h, 0.1) / (math.abs(vs) + C.TOUCH_VS), C.EG_TMIN, 120)
        tg = math.min(tg, math.max(C.TRACK_TG, 3 + dist / (C.ENTRY_ON and C.ENTRY_TGK or 4)))
        tg = math.min(math.max(tg, C.BRAKE_FRAC * 2 * math.sqrt(math.max(dist, pdist) / math.max(ml * aref, 0.5))), 120)
        local ramp = clamp((now - burnT0) / C.NAV_RAMP, 0, 1)
        local ax = (6 * pdx / (tg * tg) - 5.5 * rvx / tg) * ramp
        local az = (6 * pdz / (tg * tg) - 5.5 * rvz / tg) * ramp
        if C.ENTRY_ON then
          local ux_, uz_ = 0, 0
          if dist > 0.3 then ux_, uz_ = dx / dist, dz / dist end
          -- velocity relative to the (sliding) aim, with lead from the measured accel: no more braking against a moving aim
          if entryA.px and dt > 0 then
            entryA.ax = entryA.ax + (clamp((nvx - entryA.px) / dt, -8, 8) - entryA.ax) * 0.3
            entryA.az = entryA.az + (clamp((nvz - entryA.pz) / dt, -8, 8) - entryA.az) * 0.3
          end
          entryA.px, entryA.pz = nvx, nvz
          local evx, evz = rvx + entryA.ax * C.ENTRY_ALAG - aimVx, rvz + entryA.az * C.ENTRY_ALAG - aimVz
          local clsv = ux_ * evx + uz_ * evz
          local dEff = math.max(dist - math.max(clsv, 0) * C.ENTRY_LAG, 0)
          local vsq = math.sqrt(2 * C.ENTRY_ABR * dEff)
          local inside = entryGo
          -- no more dist/time-to-floor throttle: horizontal work is done early, while falling
          local vm = math.min(inside and C.ENTRY_VMAX_IN or C.ENTRY_VMAX, (inside and C.ENTRY_K_IN or C.ENTRY_K) * dist, vsq)
          if inside then vm = math.min(vm, C.ENTRY_VM_G0 + C.ENTRY_VM_GK * altc) end
          local aff = (vsq <= vm + 1e-6 and clsv > 0.3) and C.ENTRY_ABR or 0
          local kv = inside and C.ENTRY_KV_IN or C.ENTRY_KV
          ax, az = entryAccel(inside, kv, ux_, uz_, vm, evx, evz, aimVx, aimVz, aff, ramp, cx, cz, rvx, rvz)
        end
        ax, az = ax * tb, az * tb
        local bk, bmax = C.BIAS_KI, C.BIAS_MAX
        if C.ENTRY_ON then
          if dist < 8 and vcom < 1.5 then bk, bmax = 0.5, 0.6   -- was 0.1/0.3: the ship sat 3.7 m past the pad centre with a constant hover-trim error
          else bk = 0; biasX, biasZ = biasX * math.max(1 - 2 * dt, 0), biasZ * math.max(1 - 2 * dt, 0) end
        end
        biasX = clamp(biasX + bk * ax * dt, -bmax, bmax)
        biasZ = clamp(biasZ + bk * az * dt, -bmax, bmax)
        ax, az = ax + biasX, az + biasZ
        local cs = dist > 0.5 and (dx * rvx + dz * rvz) / dist or 0
        local over = math.max(cs - (C.CLOSE_V0 + C.CLOSE_VK * dist), 0)
        if over > 0 and not C.ENTRY_ON then ax = ax - over * C.CLOSE_KB * dx / dist; az = az - over * C.CLOSE_KB * dz / dist end
        local wx, wz = ax / (aref * C.LEAN_EFF), az / (aref * C.LEAN_EFF)
        local wm = math.sqrt(wx*wx + wz*wz)
        if wm > ml then wx, wz = wx * ml / wm, wz * ml / wm end
        local tf = clamp(1 - (s.tilt - C.TILT_SAFE) / (C.TILT_SAFE * 1.5), 0, 1)
        desF = (wx * s.fx + wz * s.fz) * tf
        desR = (wx * s.rx + wz * s.rz) * tf
        local fastSlew = emerg or (alt > C.EBRAKE_ALT and (math.abs(pdF) > mlNorm or math.abs(pdR) > mlNorm))
        local slew = fastSlew and C.EBRAKE_SLEW or C.LEAN_SLEW
        if C.ENTRY_ON then slew = math.max(slew, alt < entryAIn + 12 and C.ENTRY_SLEW_IN or C.ENTRY_SLEW) end
        local mx = slew * tb * dt
        desF = pdF + clamp(desF - pdF, -mx, mx)
        desR = pdR + clamp(desR - pdR, -mx, mx)
        dF, dR = (desF - pdF) / dt, (desR - pdR) / dt

        vec = vecFor(aDes, kT)
        if C.CONST_ON and not ctReg and C.CT_HAND_VS > 0 and (cache.vec or 0) > 0 and vs > -C.CT_HAND_VS then
          ctReg = true; log(("CT HANDOFF alt=%.1f vs=%.1f dist=%.1f vc=%.2f"):format(alt, vs, dist, vcom))
        end
        if C.CONST_ON and not ctReg then
          local isOn = (cache.vec or 0) > 0
          local thr = (isOn and C.CT_HAND_VS > 0) or (vs < 0 and alt < stop + (isOn and C.CT_OFF_MARGIN or C.CT_ON_MARGIN))
          vec = thr and C.CT_VEC or 0
          aDes = G.VEC * vec * kT
        end
        pA = aDes
      elseif not fastDone and fastGo then
        glide = true; cr = true
        local wx, wz, at = fastGuide(s, alt, vs, g, fvx, fvz)
        local mx = C.FAST_SLEW * dt
        desF = pdF + clamp(wx * s.fx + wz * s.fz - pdF, -mx, mx)
        desR = pdR + clamp(wx * s.rx + wz * s.rz - pdR, -mx, mx)
        dF, dR = (desF - pdF) / dt, (desR - pdR) / dt
        aDes = math.min(clamp(at, 0, aMax * 0.95), pA + C.A_RISE * dt)
        vec = vecFor(aDes, kT)
        pA = aDes
      elseif not cruiseDone and s.uy > 0.2 then
        glide = true; cr = true
        gvw = vhor
        local ux, uz = 0, 0
        if dist > 0.5 then ux, uz = dx / dist, dz / dist end
        local vcl = nvx * ux + nvz * uz
        local vtot = math.sqrt(nvx * nvx + nvz * nvz)
        local aBr = C.CRUISE_LEAN * C.CRUISE_BRAKE * math.max(g, 1)
        local dEff = dist - math.max(vcl, 0) * C.CRUISE_LEAD
        local dPos = math.max(dEff - C.CRUISE_DIST_MIN, 0)
        local vmag = math.min(C.CRUISE_VMAX, math.sqrt(2 * C.CRUISE_ACC * dPos), C.CRUISE_KPOS * dPos)
        if not cruiseBrk and vmag < C.CRUISE_VMAX - 0.5 then
          cruiseBrk = true
          log(("CRUISE brake alt=%.0f dist=%.0f vcl=%.1f tilt=%.1f"):format(alt, dist, vcl, s.tilt))
        end
        local VK = C.CRUISE_VK
        if cruiseA.px and dt > 0 then
          cruiseA.ax = cruiseA.ax + (clamp((nvx - cruiseA.px) / dt, -10, 10) - cruiseA.ax) * 0.3
          cruiseA.az = cruiseA.az + (clamp((nvz - cruiseA.pz) / dt, -10, 10) - cruiseA.az) * 0.3
        end
        cruiseA.px, cruiseA.pz = nvx, nvz
        local pvx, pvz = nvx + cruiseA.ax * C.CRUISE_ALAG, nvz + cruiseA.az * C.CRUISE_ALAG
        local wx, wz = (ux * vmag - pvx) * VK, (uz * vmag - pvz) * VK
        local wm = math.sqrt(wx * wx + wz * wz)
        if wm > C.CRUISE_LEAN then wx, wz = wx * C.CRUISE_LEAN / wm, wz * C.CRUISE_LEAN / wm end
        local mx = C.CRUISE_SLEW * dt
        desF = pdF + clamp(wx * s.fx + wz * s.fz - pdF, -mx, mx)
        desR = pdR + clamp(wx * s.rx + wz * s.rz - pdR, -mx, mx)
        dF, dR = (desF - pdF) / dt, (desR - pdR) / dt
        local vTgt = C.GLIDE_VS
        if C.WAIT_ON and MODE == "land" then
          vTgt = clamp((alt - C.WAIT_CRUISE_ALT) / timeToPad(dist, vcl, vtot), C.WAIT_CRUISE_VS, C.GLIDE_VS)
        end
        local ev = -vTgt - vs
        aDes = clamp((g + C.GLIDE_KP * ev) / math.max(s.uy, 0.5), 0, aMax * 0.95)
        local sTilt = math.sin(math.rad(math.min(s.tilt, 90)))
        if sTilt > 0.05 then aDes = math.min(aDes, C.FLIP_AH / sTilt) end
        aDes = math.min(aDes, pA + C.A_RISE * dt)
        vec = vecFor(aDes, kT)
        pA = aDes
      elseif s.uy > 0.5 then
        if not glide then gvw = vhor end
        glide = true; cr = true
        local aT = G.VEC * (cache.vec or 0) * kT
        local nvx, nvz = nvx + C.GLIDE_LEAD * aT * s.ux, nvz + C.GLIDE_LEAD * aT * s.uz
        local tgo = math.max((alt - C.GLIDE_GATE) / math.max(-vs, 10), C.GLIDE_TMIN)
        local tB = (alt - stop) / math.max(-vs, 10)
        local clos = dist > 0.5 and (nvx * dx + nvz * dz) / dist or 0
        local errK = clamp((dist - 0.8) / 3 + (math.abs(clos) - 0.2) / 1.0, 0, 1)
        local leanCap = C.GLIDE_LEAN * clamp(tB / C.GLIDE_TAPER_T, math.max(C.GLIDE_TAPER_MIN, errK), 1)
        if alt < C.GLIDE_LOW_ALT and dist < C.GLIDE_LOW_R and nvx * nvx + nvz * nvz < C.GLIDE_LOW_V ^ 2 then leanCap = math.min(leanCap, C.GLIDE_LEAN_LOW) end
        leanCap = math.min(leanCap * tb, C.GLIDE_LEAN)
        local vw = 0
        local brk = false
        local dEff = dist - math.max(clos, 0) * C.GLIDE_LAG
        if dEff > C.NAV_DEAD then
          vw = math.min(C.NAV_MAX, dist / tgo)
          local vb = math.sqrt(2 * leanCap * g * C.NAV_PK * (dEff - C.NAV_DEAD))
          if vb < vw then vw = vb; brk = true end
        elseif clos > 0.5 then
          brk = true
        end
        gvw = gvw + clamp(vw - gvw, -C.GLIDE_VW_RATE * dt, C.GLIDE_VW_RATE * dt)
        vw = gvw
        local ux, uz = 0, 0
        if dist > 0.5 then ux, uz = dx / dist, dz / dist end
        local ax = C.GLIDE_NAV_KP * (ux * vw - nvx)
        local az = C.GLIDE_NAV_KP * (uz * vw - nvz)
        if brk then
          local vcl = nvx * ux + nvz * uz
          local ffk = clamp(vcl / math.max(vw, 0.5), 0, 1) * C.GLIDE_FF
          local ab = leanCap * g * C.NAV_PK * ffk
          ax = ax - ux * ab; az = az - uz * ab
        end
        ax, az = ax * tb, az * tb
        if dist < C.GLIDE_BIAS_R then
          if nvx * nvx + nvz * nvz < C.GLIDE_BIAS_VMAX ^ 2 then
            biasX = clamp(biasX + C.GLIDE_BIAS_KI * ax * dt, -C.BIAS_MAX, C.BIAS_MAX)
            biasZ = clamp(biasZ + C.GLIDE_BIAS_KI * az * dt, -C.BIAS_MAX, C.BIAS_MAX)
          end
        else
          biasX, biasZ = biasX * math.max(1 - dt, 0), biasZ * math.max(1 - dt, 0)
        end
        ax, az = ax + biasX, az + biasZ
        local vTgt = C.GLIDE_VS
        if C.REACH_ON then
          local tNeed = dist / (C.NAV_MAX * C.REACH_FRAC) + C.REACH_T_BRAKE
          local hAvail = alt - stop - C.REACH_MARGIN
          vTgt = hAvail > 0 and clamp(hAvail / tNeed, C.GLIDE_VS_MIN, C.GLIDE_VS) or C.GLIDE_VS_MIN
        end
        local ev = -vTgt - vs
        aDes = clamp((g + C.GLIDE_KP * ev) / math.max(s.uy, 0.5), 0, aMax * 0.95)
        aDes = math.min(aDes, pA + C.A_RISE * dt)
        local aref = math.max(aDes, g)
        local wx, wz = ax / aref, az / aref
        local wm = math.sqrt(wx*wx + wz*wz)
        if wm > leanCap then wx, wz = wx * leanCap / wm, wz * leanCap / wm end
        local tf = clamp(1 - (s.tilt - C.TILT_SAFE) / (C.TILT_SAFE * 1.5), 0, 1)
        local mx = C.LEAN_SLEW * tb * dt
        desF = pdF + clamp((wx * s.fx + wz * s.fz) * tf - pdF, -mx, mx)
        desR = pdR + clamp((wx * s.rx + wz * s.rz) * tf - pdR, -mx, mx)
        dF, dR = (desF - pdF) / dt, (desR - pdR) / dt
        vec = vecFor(aDes, kT)
        pA = aDes
      end
      pdF, pdR = desF, desR
      pdesVS = desVS
      if not burn and not cr then pA = 0 end

      if burn or cr then
        if s.tilt < 35 and math.abs(desF - leanF) < C.ATT_I_ERR and math.abs(desR - leanR) < C.ATT_I_ERR then
          local kI = cr and C.ATT_KI_C or C.ATT_KI
          iF = clamp(iF + kI * (desF - leanF) * dt, -C.ATT_IMAX, C.ATT_IMAX)
          iR = clamp(iR + kI * (desR - leanR) * dt, -C.ATT_IMAX, C.ATT_IMAX)
        else
          iF, iR = iF * math.max(1 - 1.0 * dt, 0), iR * math.max(1 - 1.0 * dt, 0)
        end
      else iF, iR = iF * math.max(1 - 2 * dt, 0), iR * math.max(1 - 2 * dt, 0) end
      local dff = (burn and C.ENTRY_ON) and C.ENTRY_SLEW or C.DFF_MAX
      if fastGo and not fastDone then dff = C.FAST_SLEW end
      dF, dR = clamp(dF, -dff, dff), clamp(dR, -dff, dff)
      local tF = C.KP * (desF - leanF) + C.KD * (dF - rF) + iF
      local tR = C.KP * (desR - leanR) + C.KD * (dR - rR) + iR

      if burn and alt > C.ATT_MIN_ALT then
        local eF, eR = desF - leanF, desR - leanR
        local amt, aerr = C.ATT_MIN_T, C.ATT_MIN_ERR
        if C.ENTRY_ON then amt, aerr = C.ENTRY_AMT, C.ENTRY_AERR end
        if math.abs(eF) > aerr then tF = tF + (eF > 0 and 1 or -1) * amt end
        if math.abs(eR) > aerr then tR = tR + (eR > 0 and 1 or -1) * amt end
      end

      local lc, lw = 0, 0
      local yawErr = 0
      if C.ROLL_ON and stale < C.STALE_LOOPS and alt < C.ROLL_ALT_MAX and alt > C.ROLL_ALT_MIN and s.tilt < C.ROLL_TILT_MAX then
        local lx, lz
        if C.HDG_AXIS == "F" then lx, lz = s.fx, s.fz else lx, lz = s.rx, s.rz end
        lx, lz = lx * C.HDG_SIGN, lz * C.HDG_SIGN
        local want = rollHead
        if not C.ROLL_HOLD then
          if C.ARMS_DIR then want = atan2(C.ARMS_DIR.z, C.ARMS_DIR.x) + math.rad(C.ROLL_OFFSET + C.ROLL_TRIM)
          elseif C.ROLL_HDG then want = math.rad(C.ROLL_HDG) end
        end
        local e = want - atan2(lz, lx)
        e = (e + math.pi) % (2 * math.pi) - math.pi
        yawErr = math.deg(e)
        if math.abs(yawErr) < C.ROLL_DEAD then e = 0 end
        if math.abs(yawErr) < 12 and math.abs(s.wU) < 0.03 then rollI = clamp(rollI + C.ROLL_KI * e * dt, -C.ROLL_IMAX, C.ROLL_IMAX) else rollI = rollI * math.max(1 - 2 * dt, 0) end
        if e * rollI < 0 then rollI = rollI * math.max(1 - 4 * dt, 0) end
        local u = C.ROLL_SIGN * (C.ROLL_KP * e + rollI + C.ROLL_KD * s.wU)
        local rmax = (clampT0 and math.abs(yawErr) < 5) and C.ROLL_MAX_ARMS or C.ROLL_MAX
        lc, lw = clamp(u * C.ROLL_K, 0, rmax), clamp(-u * C.ROLL_K, 0, rmax)
        if lc < C.ROLL_MIN then lc = 0 end
        if lw < C.ROLL_MIN then lw = 0 end
      else
        rollI = 0
        local ty = -C.KDY * s.wU
        lc, lw = pos(-ty) / G.YAW_L, pos(ty) / G.YAW_R
      end

      local frozen = stale >= C.STALE_LOOPS or (math.abs(s.vx) < 1e-4 and math.abs(s.vy) < 1e-4 and math.abs(s.vz) < 1e-4)
      attitude(frozen and 0 or tF, frozen and 0 or tR, frozen and 0 or lc, frozen and 0 or lw, frozen and (cache.vec or 0) or vec, kT)
      out("vac", 0)
      if not frozen then out("vec", vec) end
      flush()
      n = n + 1
      if (n % 5 == 0 or alt < 300) and logf then logf.flush() end
      local sig = s.py + s.vy + s.ux + s.wR
      local zeros = math.abs(s.vx) < 1e-4 and math.abs(s.vy) < 1e-4 and math.abs(s.vz) < 1e-4 and math.abs(s.wR) < 1e-4 and math.abs(s.wF) < 1e-4
      if (lastSig and math.abs(sig - lastSig) < 1e-4) or zeros then stale = stale + 1 else stale = 0 end
      lastSig = sig
      if stale >= C.STALE_LOOPS and not staleLogged then staleLogged = true; log(("STALE onset alt=%.1f vs=%.2f"):format(alt, vs)) end
      local c = cache
      log(("%.1f a=%.1f h=%.1f vs=%.2f/%.2f vh=%.2f dist=%.2f tilt=%.1f l=%.3f,%.3f d=%.3f,%.3f t=%.3f,%.3f aDes=%.1f kT=%.2f trim=%.2f hold=%.1f al=%d vec=%d rcs=%d,%d,%d,%d zav=%d,%d gim=%d,%d,%d,%d b=%d dt=%.2f v=%.2f,%.2f dd=%.2f,%.2f yaw=%.1f roll=%.1f,%.1f p=%.1f,%.1f,%.1f vc=%.2f wu=%.3f ri=%.3f td=%.2f eo=%.1f")
        :format(now, alt, hLog, vs, desVS, vhor, dist, s.tilt, leanF, leanR, desF, desR, tF, tR,
          aDes, kT, trim, holdS + fnl, aligned and 1 or 0, c.vec or 0,
          c.rcs_tl or 0, c.rcs_tr or 0, c.rcs_bl or 0, c.rcs_br or 0, c.zav_l or 0, c.zav_r or 0,
          c.gim_n or 0, c.gim_s or 0, c.gim_w or 0, c.gim_e or 0, burn and 1 or 0, dt, s.vx, s.vz, dx, dz, yawErr,
          lc, lw, s.px, s.py, s.pz, vcom, s.wU, rollI, tdist, outOff))
      if stale >= C.STALE_LOOPS and burn and alt < 15 then
        log(("LANDED(stale) alt=%.2f tdist=%.2f tilt=%.1f"):format(alt, tdist, s.tilt))
        return endFlight("stale", tdist, pA, kT)
      end
      if stale >= C.STALE_ABORT then log("STALE sensors -> abort"); allZero(); print("sensors frozen"); return end
    end
  end
end

local ok, err = pcall(run)
if not ok then log("ERROR: " .. tostring(err)) end
allZero()
if clampT0 and not clampEnd then clampEnd = os.clock() end
while armsOffAt do armsTick(); sleep(0.05) end
if logf then logf.close() end
if not ok then error(err, 0) end
print("done")
