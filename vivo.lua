-- CORE NEGRO: mantener el en vivo + grabacion manual (tecla G)
local objetivo = tonumber(mp.get_opt("vivo-objetivo") or "0.4")
local usuario  = mp.get_opt("vivo-usuario") or "directo"
local carpeta  = mp.get_opt("vivo-carpeta") or "."

-- Pegado al en vivo: acelera un poco si se atrasa
mp.add_periodic_timer(0.5, function()
  local c = mp.get_property_number("demuxer-cache-duration", 0)
  local v
  if c > objetivo + 1.5 then v = 1.12
  elseif c > objetivo + 0.4 then v = 1.05
  elseif c <= objetivo then v = 1.0
  else return end
  if mp.get_property_number("speed", 1) ~= v then mp.set_property_number("speed", v) end
end)

local ruta = nil
local pendiente = false
mp.register_event("file-loaded", function() ruta = mp.get_property("path") end)

local function reconectar(msg)
  if not ruta then return end
  mp.osd_message(msg)
  mp.commandv("loadfile", ruta, "replace")
end

-- Muy atrasado (>4 s) => reconectar al momento actual
mp.add_periodic_timer(2, function()
  if mp.get_property_number("demuxer-cache-duration", 0) > objetivo + 4 then
    reconectar("Muy atrasado: volviendo al en vivo...")
  end
end)

-- Si la senal se corta, reintentar solo (hasta 5 veces seguidas)
local reintentos = 0
mp.register_event("end-file", function(e)
  if (e.reason == "error" or e.reason == "eof") and reintentos < 5 and ruta then
    reintentos = reintentos + 1
    pendiente = true
    mp.add_timeout(1, function()
      pendiente = false
      reconectar("Se corto la senal, reconectando (" .. reintentos .. "/5)...")
    end)
  end
end)
mp.register_event("playback-restart", function() reintentos = 0 end)
-- sin nada que reproducir y sin reintento pendiente => cerrar
mp.observe_property("idle-active", "bool", function(_, idle)
  if idle and ruta and not pendiente then mp.command("quit") end
end)

mp.add_key_binding("l", "volver-al-vivo", function() reconectar("Volviendo al en vivo...") end)
mp.add_key_binding("r", "ver-retraso", function()
  local c = mp.get_property_number("demuxer-cache-duration", 0)
  mp.osd_message(string.format("Buffer: %.1f s  Velocidad: %.2fx", c, mp.get_property_number("speed", 1)))
end)

-- ===== Grabacion manual: G empieza / G para =====
local grabando, inicio, parte = false, 0, 0
local marca = mp.create_osd_overlay("ass-events")
local function archivo()
  parte = parte + 1
  return carpeta .. "\\" .. usuario .. "_" .. os.date("%Y-%m-%d_%H-%M-%S") .. ".mkv"
end
local function pintar()
  if not grabando then marca.data = "" else
    local s = os.time() - inicio
    marca.data = string.format("{\\an9\\fs30\\bord2\\1c&H0000FF&}● REC {\\1c&HFFFFFF&}%02d:%02d", math.floor(s / 60), s % 60)
  end
  marca:update()
end
mp.add_periodic_timer(1, pintar)
mp.add_key_binding("g", "grabar", function()
  if not grabando then
    mp.set_property("stream-record", archivo())
    grabando, inicio = true, os.time()
    mp.osd_message("Grabando... (G para parar)", 2)
  else
    mp.set_property("stream-record", "")
    grabando = false
    mp.osd_message("Guardado en Videos\\TikTok Directos", 3)
  end
  pintar()
end)
-- si reconecta mientras graba, sigue grabando en un archivo nuevo
mp.register_event("file-loaded", function()
  if grabando then mp.set_property("stream-record", archivo()) end
end)
