-- Starship: сначала запускать этот комп, потом flight.lua на 165
for _, f in ipairs({ "orbit15k.lua", "sh_landing.lua", "calib.lua" }) do
  if not fs.exists(f) then error("missing " .. f, 0) end
end
dofile("orbit15k.lua")
