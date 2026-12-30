-- Timbiriche / Dots and Boxes para InkApp (Xteink X4 Pro, 480x800)
-- v0.3.7. Segunda app de Romo y Yeudiel, tras Damas y Ajedrez.
-- v0.3.7: Facil de verdad facil (Yeudiel: la IA de Facil era
-- demasiado lista; capturaba lo maximo, jugaba seguro y abria
-- la cadena mas chica, o sea jugaba casi como Dificil). Ahora
-- easy_move es mayormente azar: si hay captura regalada la
-- toma solo ~55% de las veces, ~30% busca jugada segura y el
-- resto traza al azar, abriendo cadenas seguido. La logica
-- lista anterior queda como smart_move para la sugerencia ?
-- de Facil (la pista sigue siendo buena) y como respaldo de
-- Dificil, que no cambia.
-- v0.3.6: la moneda ya no sale de resembrar con el toque que
-- eligio cara (en hardware siempre salia la cara elegida: la
-- semilla quedaba correlacionada con la posicion del toque).
-- El resultado es un hash avalancha de entropia del host,
-- reloj, contador persistente y el momento del toque, nunca
-- su posicion ni la cara elegida. Ver coin_result_bit.
-- v0.3.5: entropia real para sembrar math.random (tamano,
-- jitter, IA) y seleccionado de menu sin trama de relleno con
-- refresco parcial para que no se oscurezca toda la pantalla.
-- Tres modos con nombre (Hoja suelta / Cuaderno / Pliego): el
-- tamano sale al azar dentro del rango de cada modo, siempre
-- impar x impar para que el total de cuadros sea impar y nunca
-- haya empate (4x5=20 o 8x9=72 si empatarian). Cuadricula
-- irregular opcional: puntos interiores con
-- jitter acotado (+/-18% del paso, bordes solo a lo largo del borde,
-- esquinas fijas), cuadros como cuadrilateros con la trama recortada
-- a su forma. La topologia y las reglas no cambian.
-- Estetica NUEVA: papel cuadriculado de cuaderno. La pantalla es 1 bpp,
-- asi que los grises salen de tramas g:pattern (dot = Bayer con
-- densidad, line = filas alternas, cross = rejilla de 3 px): fondo de
-- puntos finos, sombras de trama cruzada, cuadros capturados con
-- trama de puntos (jugador 1) o cruzada (jugador 2), lineas solidas
-- gruesas contra lineas dobles. Todo dibujado con codigo, sin imagenes.
-- Tiro de moneda con eleccion al iniciar cada partida (tambien
-- al Reiniciar): primero se elige cara tocando una de dos
-- monedas chiquitas (sol / X), la moneda grande gira alternando
-- el simbolo y al caer dice que salio y quien empieza (si
-- aciertas tu cara empiezas tu / el Jugador 1), esperando otro
-- toque para continuar, en PvP y PvC; si empieza la IA, hace
-- su primera jugada al continuar.
-- Menu en capas con seleccion en DOS toques (el primero muestra
-- la descripcion, el segundo confirma): modo de tablero, PvP/PvC
-- y dificultad Facil/Dificil (sin Tutorial; la sugerencia ? vive
-- en Facil). Bilingue ES/EN siguiendo ctx.i18n.locale,
-- con selector manual guardado en ctx.state.
-- IA con candados anti-crash (aprendido en Damas v0.3.0): nada de
-- busquedas profundas bloqueantes; Dificil simula el resto de la
-- partida en el final, troceado con ctx:after entre candidatos.

local W, H = 480, 800

----------------------------------------------------------------------
-- Bilingue ES/EN: textos en espanol, tr() traduce al dibujar
----------------------------------------------------------------------
local lang = "es"
local EN = {
  ["Timbiriche"] = "Dots and Boxes",
  ["Cierra cuadros, gana la hoja"] = "Close boxes, win the page",
  ["Hoja suelta"] = "Loose Leaf",
  ["Cuaderno"] = "Notebook",
  ["Pliego"] = "Full Sheet",
  ["Partida rápida, tablero chico"] = "Quick game, small board",
  ["El clásico de la libreta"] = "The notebook classic",
  ["Partida larga, tablero grande"] = "Long game, big board",
  ["3×5, 5×5, 5×7 o 7×5 al azar"] = "3×5, 5×5, 5×7 or 7×5, random",
  ["7×7, 7×9 o 9×7 al azar"] = "7×7, 7×9 or 9×7, random",
  ["9×9, 9×11, 11×9 o 11×11 al azar"] =
    "9×9, 9×11, 11×9 or 11×11, random",
  ["Toca una hoja para ver qué hace"] = "Tap a sheet to see what it does",
  ["Total impar: nunca hay empate"] = "Odd total: never a draw",
  ["Toca un modo para ver qué hace"] = "Tap a mode to see what it does",
  ["Toca una dificultad para verla"] = "Tap a difficulty to see it",
  ["La sugerencia ? vive en Fácil"] = "The ? hint lives on Easy",
  ["Tócala otra vez para confirmar"] = "Tap it again to confirm",
  ["Dos personas, turnos en el mismo lector"] =
    "Two people, turns on the same reader",
  ["Contra la mini IA; eres el Jugador 1"] =
    "Against the mini AI; you are Player 1",
  ["Cuadrícula: irregular"] = "Grid: irregular",
  ["Cuadrícula: recta"] = "Grid: straight",
  ["¿Cómo quieres jugar?"] = "How do you want to play?",
  ["2 jugadores (PvP)"] = "2 players (PvP)",
  ["En el mismo lector"] = "On the same reader",
  ["Contra la IA (PvC)"] = "Against the AI (PvC)",
  ["Mini IA, dos dificultades"] = "Mini AI, two difficulties",
  ["En PvC eres el Jugador 1"] = "In PvC you are Player 1",
  ["Dificultad de la IA"] = "AI difficulty",
  ["Fácil"] = "Easy", ["Difícil"] = "Hard",
  ["Captura y evita regalar"] = "Captures, avoids giving away",
  ["Marca sugerencia ?; se puede apagar"] =
    "Marks a ? hint; can be turned off",
  ["Piensa cadenas y sacrificios"] = "Plans chains and sacrifices",
  ["Simula el final y sacrifica 2 cuadros"] =
    "Simulates the endgame, sacrifices 2",
  ["Salir"] = "Exit", ["Volver"] = "Back",
  ["Menu"] = "Menu", ["Reiniciar"] = "Restart",
  ["TU TURNO"] = "YOUR TURN", ["TURNO DE LA IA"] = "AI'S TURN",
  ["TURNO: JUGADOR 1"] = "TURN: PLAYER 1",
  ["TURNO: JUGADOR 2"] = "TURN: PLAYER 2",
  ["Toca una línea entre dos puntos"] = "Tap a line between two dots",
  ["¡Cuadro! Repites turno"] = "Box! You go again",
  ["La IA cierra un cuadro"] = "The AI closes a box",
  ["¡Cuadro para el Jugador 1!"] = "Box for Player 1!",
  ["¡Cuadro para el Jugador 2!"] = "Box for Player 2!",
  ["Esa línea ya está trazada"] = "That line is already drawn",
  ["Pensando..."] = "Thinking...",
  ["¡GANASTE!"] = "YOU WIN!", ["GANA LA IA"] = "AI WINS",
  ["GANA EL JUGADOR 1"] = "PLAYER 1 WINS",
  ["GANA EL JUGADOR 2"] = "PLAYER 2 WINS",
  ["EMPATE"] = "DRAW",
  ["Cierra el cuarto lado y captura"] = "Close the fourth side to capture",
  ["Sugerencia: la línea con ?"] = "Hint: the line marked ?",
  ["Reiniciar o Menu: otra partida"] = "Restart or Menu: new game",
  ["Tiro de moneda"] = "Coin toss",
  ["Elige tu cara"] = "Choose your side",
  ["Jugador 1, elige tu cara"] = "Player 1, choose your side",
  ["Sol"] = "Sun",
  ["Tirando la moneda..."] = "Flipping the coin...",
  ["Salió sol, empiezas tú"] = "Sun came up, you start",
  ["Salió sol, empieza la IA"] = "Sun came up, the AI starts",
  ["Salió X, empiezas tú"] = "X came up, you start",
  ["Salió X, empieza la IA"] = "X came up, the AI starts",
  ["Salió sol, empieza el Jugador 1"] =
    "Sun came up, Player 1 starts",
  ["Salió sol, empieza el Jugador 2"] =
    "Sun came up, Player 2 starts",
  ["Salió X, empieza el Jugador 1"] = "X came up, Player 1 starts",
  ["Salió X, empieza el Jugador 2"] = "X came up, Player 2 starts",
  ["Toca para continuar"] = "Tap to continue",
  ["Jugador 1"] = "Player 1", ["Jugador 2"] = "Player 2",
  ["Tú"] = "You", ["IA"] = "AI",
}
local function tr(t)
  if lang == "en" and t then return EN[t] or t end
  return t
end
local function detect_lang(ctx)
  local saved = ctx.state and ctx.state.lang
  if saved == "es" or saved == "en" then lang = saved return end
  local loc = ctx.i18n and ctx.i18n.locale
  if type(loc) == "string" and loc:sub(1, 2) == "en" then
    lang = "en"
  else
    lang = "es"
  end
end
local function set_lang(ctx, l)
  lang = l
  if ctx.state then
    ctx.state.lang = l
    if ctx.save_state then pcall(function() ctx:save_state() end) end
  end
  ctx:invalidate("full")
end

----------------------------------------------------------------------
-- Texto que cabe: medir con font:measure y bajar de tamano hasta
-- caber (en hardware la fuente rinde mas ancha que en el emulador)
----------------------------------------------------------------------
local FONT_ORDER = {"large", "medium", "small"}
local function text_width(font, t)
  if font and font.measure then
    local ok, w = pcall(function() return font:measure(t) end)
    if ok and type(w) == "number" and w > 0 then return w end
  end
  return #t * 12
end
local function draw_fit(ctx, g, cx, y, t, level, max_w, opts)
  opts = opts or {}
  local start = (level == "large" and 1) or (level == "medium" and 2) or 3
  local chosen = 3
  for i = start, 3 do
    if text_width(ctx.fonts[FONT_ORDER[i]], t) * 1.08 <= max_w then
      chosen = i break
    end
  end
  g:text(cx, y + (chosen - start) * 3, t,
         {font = ctx.fonts[FONT_ORDER[chosen]], align = "center",
          bold = opts.bold, color = opts.color})
end

----------------------------------------------------------------------
-- Estado del juego
-- Cuadricula de COLS x ROWS cuadros, (COLS+1) x (ROWS+1) puntos.
-- Aristas en lista plana; cada una sabe que cuadros toca (1 o 2).
----------------------------------------------------------------------
local screen = "size"        -- size|mode|difficulty|coin|game
local COLS, ROWS = 7, 7      -- cuadros ancho x alto (total impar)
local irregular = true       -- jitter de puntos, guardado en ctx.state
local pts = {}               -- pts[r][c] = {x, y} puntos ya desplazados
local mode = "pvp"           -- "pvp" | "pvc"
local difficulty = 1         -- 1 Facil, 2 Dificil (sin Tutorial)
local hints_on = true        -- Facil arranca con hints activadas;
                             -- solo se apagan si el usuario lo
                             -- eligio antes (ctx.state.hints)
local DIFF_NAMES = {"Fácil", "Difícil"}
local DIFF_DESCS = {
  "Captura y evita regalar",
  "Piensa cadenas y sacrificios",
}
local DIFF_LONG = {
  "Marca sugerencia ?; se puede apagar",
  "Simula el final y sacrifica 2 cuadros",
}
-- Modos de tablero con nombre: el tamano sale al azar de la lista
-- al iniciar cada partida (Reiniciar vuelve a sortear). Todas las
-- combinaciones son impar x impar -> total impar -> sin empate.
-- Los rangos pedidos (4x5-5x6, 6x7-8x9, 9x10-11x12) solo dan
-- total impar con ambos lados impares, asi que cada lista es el
-- subconjunto impar de su rango, ampliado un paso donde hacia
-- falta variedad (Hoja suelta suma 3x5/5x7/7x5).
local board_mode = 2         -- 1 Hoja suelta, 2 Cuaderno, 3 Pliego
local BOARD_MODES = {
  {name = "Hoja suelta", sub = "Partida rápida, tablero chico",
   desc = "3×5, 5×5, 5×7 o 7×5 al azar",
   sizes = {{3, 5}, {5, 5}, {5, 7}, {7, 5}}},
  {name = "Cuaderno", sub = "El clásico de la libreta",
   desc = "7×7, 7×9 o 9×7 al azar",
   sizes = {{7, 7}, {7, 9}, {9, 7}}},
  {name = "Pliego", sub = "Partida larga, tablero grande",
   desc = "9×9, 9×11, 11×9 o 11×11 al azar",
   sizes = {{9, 9}, {9, 11}, {11, 9}, {11, 11}}},
}
local sel = nil  -- opcion seleccionada en el menu (dos toques)
local S = nil                -- estado de la partida
local edges = {}             -- {h=bool, r, c, boxes={bi,...}}
local msg, msg_alert = nil, false
local last_edge, suggestion = nil, nil
local ai_pending, ai_token = false, 0
local ai_search = nil        -- busqueda Dificil troceada en curso
local back_consumed = false
local coin = nil  -- {pick, result, starter, phase, step}

----------------------------------------------------------------------
-- Entropia (bug v0.3.4 en hardware: la moneda siempre caia sol).
-- Sin math.randomseed, Lua arranca con la misma semilla en cada
-- apertura y, como el camino de toques hasta la moneda consume
-- siempre las mismas llamadas previas, math.random(2) daba
-- siempre el mismo resultado. No hay os.time/os.clock en InkApp
-- (sonda en inkemu), pero ctx.random:bytes(n) y
-- ctx.clock:now().epoch_sec / clock:millis() si existen.
-- seed_rng mezcla: bytes del host, reloj y un contador
-- persistente en ctx.state que sube en cada siembra (apertura
-- y partida; ya NO en el tiro de moneda, ver v0.3.6 abajo).
-- Nunca mezcla la posicion de un toque: en v0.3.5 sembrar en
-- el tiro con ev.x/ev.y correlaciono la semilla con la cara
-- elegida y en hardware siempre salia esa cara.
-- Aritmetica bajo 2^31 por el Lua de enteros de 32 bits del host.
----------------------------------------------------------------------
local function seed_rng(ctx)
  local ctr = 0
  if ctx.state then
    ctr = (tonumber(ctx.state.rng_ctr) or 0) + 1
    ctx.state.rng_ctr = ctr
    if ctx.save_state then
      pcall(function() ctx:save_state() end)
    end
  end
  local s = 1234567
  local function mix(v)
    s = (s * 31 + (math.floor(v or 0) % 100003)) % 16777259
  end
  mix(ctr * 7919 + 17)
  pcall(function()
    local b = ctx.random:bytes(4)
    for i = 1, #b do mix(string.byte(b, i) * 257 + i * 13) end
  end)
  pcall(function()
    mix(ctx.clock:now().epoch_sec % 100003)
    mix(ctx.clock:millis() % 100003)
  end)
  math.randomseed(s)
  for _ = 1, 3 do math.random() end  -- calentar el generador
end

----------------------------------------------------------------------
-- Resultado de la moneda (v0.3.6): hash avalancha, NO una
-- resiembra correlacionada con la eleccion. Entradas: byte de
-- entropia del host, reloj (epoch y millis), contador
-- persistente que sube en cada tiro, ev.time_ms y los ms que
-- tardo el usuario en tocar desde que se mostro la eleccion
-- (entropia humana). Nunca la posicion del toque ni la cara
-- elegida, asi que el resultado no puede correlacionarse con
-- ella. Aunque ctx.random y el reloj dieran valores fijos en
-- hardware, el contador + el momento del toque bastan: la
-- simulacion pesimista (host fijo, 200 tiros por cara, tiempos
-- humanos) da ~50/50 sin correlacion con la cara elegida.
-- Aritmetica en flotante (literales .0) para no desbordar los
-- enteros de 32 bits del host; todo exacto bajo 2^53.
----------------------------------------------------------------------
local function coin_result_bit(ctx, ev)
  local ctr = 0
  if ctx.state then
    ctr = (tonumber(ctx.state.rng_ctr) or 0) + 1
    ctx.state.rng_ctr = ctr
    if ctx.save_state then
      pcall(function() ctx:save_state() end)
    end
  end
  local s = 1234567.0
  local function mix(v)
    v = math.floor(v or 0)
    for _ = 1, 3 do
      s = (s * 131.0 + (v % 65536) + 7.0) % 16777259.0
      v = math.floor(v / 65536)
      if v == 0 then break end
    end
    s = (s * 8191.0 + 101.0) % 16777259.0
  end
  mix(ctr * 7919 + 17)
  pcall(function()
    local b = ctx.random:bytes(4)
    for i = 1, #b do mix(string.byte(b, i) * 257 + i * 13) end
  end)
  local now_ms = nil
  pcall(function()
    mix(ctx.clock:now().epoch_sec)
    now_ms = ctx.clock:millis()
    mix(now_ms)
  end)
  if ev then mix(ev.time_ms or 0) end
  if now_ms and coin and coin.shown_ms then
    mix(now_ms - coin.shown_ms)  -- cuanto tardo en elegir
  end
  for _ = 1, 4 do  -- avalancha: bits altos bien mezclados
    s = (s * 65599.0 + 12345.0) % 16777259.0
    s = (s + math.floor(s / 4096.0) * 40503.0) % 16777259.0
  end
  return math.floor(s / 8192.0) % 2 + 1  -- 1 = sol, 2 = X
end

-- Monedas chiquitas para elegir cara (sol / X), tocables
local COIN_PICK = {{x = 150, y = 392, r = 78},
                   {x = 330, y = 392, r = 78}}

local function build_edges()
  edges = {}
  local function bi(r, c) return (r - 1) * COLS + c end
  for r = 1, ROWS + 1 do for c = 1, COLS do    -- horizontales
    local bs = {}
    if r > 1 then bs[#bs + 1] = bi(r - 1, c) end
    if r <= ROWS then bs[#bs + 1] = bi(r, c) end
    edges[#edges + 1] = {h = true, r = r, c = c, boxes = bs}
  end end
  for r = 1, ROWS do for c = 1, COLS + 1 do    -- verticales
    local bs = {}
    if c > 1 then bs[#bs + 1] = bi(r, c - 1) end
    if c <= COLS then bs[#bs + 1] = bi(r, c) end
    edges[#edges + 1] = {h = false, r = r, c = c, boxes = bs}
  end end
end

local function new_state()
  local st = {e = {}, s = {}, o = {}, sc = {0, 0}, turn = 1,
              free = #edges, winner = nil}
  for i = 1, #edges do st.e[i] = 0 end
  for i = 1, COLS * ROWS do st.s[i] = 0 st.o[i] = 0 end
  return st
end

local function copy_state(st)
  local c = {e = {}, s = {}, o = {}, sc = {st.sc[1], st.sc[2]},
             turn = st.turn, free = st.free, winner = st.winner}
  for i = 1, #st.e do c.e[i] = st.e[i] end
  for i = 1, #st.s do c.s[i] = st.s[i] c.o[i] = st.o[i] end
  return c
end

-- Aplica la arista ei para el jugador que mueve; devuelve cuadros
-- capturados. Cambia el turno solo si no capturo.
local function apply_move(st, ei)
  local p = st.turn
  st.e[ei] = p
  st.free = st.free - 1
  local captured = 0
  for _, b in ipairs(edges[ei].boxes) do
    st.s[b] = st.s[b] + 1
    if st.s[b] == 4 then
      st.o[b] = p
      st.sc[p] = st.sc[p] + 1
      captured = captured + 1
    end
  end
  if st.sc[1] + st.sc[2] == COLS * ROWS then
    if st.sc[1] > st.sc[2] then st.winner = 1
    elseif st.sc[2] > st.sc[1] then st.winner = 2
    else st.winner = 0 end
  elseif captured == 0 then
    st.turn = 3 - p
  end
  return captured
end

local function captures_of(st, ei)
  local n = 0
  for _, b in ipairs(edges[ei].boxes) do
    if st.s[b] == 3 then n = n + 1 end
  end
  return n
end

-- Segura: no deja ningun cuadro con 3 lados para el rival
local function is_safe(st, ei)
  for _, b in ipairs(edges[ei].boxes) do
    if st.s[b] == 2 then return false end
  end
  return true
end

local function free_edges(st)
  local list = {}
  for i = 1, #edges do
    if st.e[i] == 0 then list[#list + 1] = i end
  end
  return list
end

-- Cuantos cuadros capturaria en cadena quien mueve en st (simulado)
local function chain_count(st)
  local c = copy_state(st)
  local total = 0
  while true do
    local best, best_cap = nil, 0
    for i = 1, #edges do
      if c.e[i] == 0 then
        local cap = captures_of(c, i)
        if cap > best_cap then best, best_cap = i, cap end
      end
    end
    if not best then break end
    total = total + apply_move(c, best)
    if c.winner ~= nil then break end
  end
  return total
end

----------------------------------------------------------------------
-- IA
----------------------------------------------------------------------
local function pick_random(list)
  return list[math.random(#list)]
end

-- Jugada lista: captura lo maximo; si no, jugada segura; si
-- no hay, abre la cadena mas chica posible. La usan la
-- sugerencia ? de Facil y el respaldo de Dificil.
local function smart_move(st)
  local free = free_edges(st)
  local caps, best_cap = {}, 0
  for _, ei in ipairs(free) do
    local cap = captures_of(st, ei)
    if cap > best_cap then caps, best_cap = {ei}, cap
    elseif cap == best_cap and cap > 0 then caps[#caps + 1] = ei end
  end
  if best_cap > 0 then return pick_random(caps) end
  local safe = {}
  for _, ei in ipairs(free) do
    if is_safe(st, ei) then safe[#safe + 1] = ei end
  end
  if #safe > 0 then return pick_random(safe) end
  local best, best_chain = {}, math.huge
  for _, ei in ipairs(free) do
    local c = copy_state(st)
    apply_move(c, ei)
    local chain = chain_count(c)
    if chain < best_chain then best, best_chain = {ei}, chain
    elseif chain == best_chain then best[#best + 1] = ei end
  end
  return pick_random(best)
end

-- Facil de verdad facil (v0.3.7): mayormente azar. Si hay
-- captura regalada la toma solo ~55% de las veces (y al
-- repetir turno vuelve a tirar el dado, asi que seguido deja
-- la cadena a medias); ~30% busca una jugada segura; el resto
-- traza una linea al azar y abre cadenas sin darse cuenta.
-- Simulacion contra Dificil: gana 1/60 en 5x5 y 0/60 en 7x7
-- (antes 33/60 y 42/60), con ~5-6 cuadros por partida.
local function easy_move(st)
  local free = free_edges(st)
  local caps = {}
  for _, ei in ipairs(free) do
    if captures_of(st, ei) > 0 then caps[#caps + 1] = ei end
  end
  if #caps > 0 and math.random() < 0.55 then
    return pick_random(caps)
  end
  if math.random() < 0.30 then
    local safe = {}
    for _, ei in ipairs(free) do
      if captures_of(st, ei) == 0 and is_safe(st, ei) then
        safe[#safe + 1] = ei
      end
    end
    if #safe > 0 then return pick_random(safe) end
  end
  return pick_random(free)
end

-- Politica de simulacion para Dificil: captura, segura, o la primera
local function sim_policy(st)
  local free = free_edges(st)
  local best, best_cap = nil, 0
  for _, ei in ipairs(free) do
    local cap = captures_of(st, ei)
    if cap > best_cap then best, best_cap = ei, cap end
  end
  if best then return best end
  for _, ei in ipairs(free) do
    if is_safe(st, ei) then return ei end
  end
  return free[1]
end

-- Simula el resto de la partida desde st; devuelve sc2 - sc1 final
local function simulate(st)
  local c = copy_state(st)
  local guard = 0
  while c.winner == nil and guard < 300 do
    guard = guard + 1
    apply_move(c, sim_policy(c))
  end
  return c.sc[2] - c.sc[1]
end

-- Dificil heuristico (inicio de partida, muchas aristas libres):
-- captura; segura que menos cuadros de 2 lados crea; o abre la
-- cadena mas chica
local function hard_heuristic(st)
  local free = free_edges(st)
  local caps, best_cap = {}, 0
  for _, ei in ipairs(free) do
    local cap = captures_of(st, ei)
    if cap > best_cap then caps, best_cap = {ei}, cap
    elseif cap == best_cap and cap > 0 then caps[#caps + 1] = ei end
  end
  if best_cap > 0 then return pick_random(caps) end
  local safe, best_cost = {}, math.huge
  for _, ei in ipairs(free) do
    if is_safe(st, ei) then
      local cost = 0
      for _, b in ipairs(edges[ei].boxes) do
        if st.s[b] == 1 then cost = cost + 1 end
      end
      if cost < best_cost then safe, best_cost = {ei}, cost
      elseif cost == best_cost then safe[#safe + 1] = ei end
    end
  end
  if #safe > 0 then return pick_random(safe) end
  return smart_move(st)  -- abre la cadena mas chica
end

----------------------------------------------------------------------
-- Flujo de partida
----------------------------------------------------------------------
local function compute_suggestion()
  suggestion = nil
  -- La sugerencia ? que vivia en Tutorial ahora vive en Facil
  if hints_on and mode == "pvc" and difficulty == 1 and S
     and S.winner == nil and S.turn == 1 then
    suggestion = smart_move(S)
  end
end

local gen_points  -- adelante, en la seccion de geometria
local ai_step     -- adelante

-- Resultado de la moneda: si sale la cara elegida empieza
-- quien eligio (el usuario en PvC, el Jugador 1 en PvP);
-- si sale la otra, empieza el rival / la IA.
local function coin_msg(result, starter)
  local face = result == 1 and "sol" or "X"
  if mode == "pvc" then
    return "Salió " .. face .. (starter == 1
      and ", empiezas tú" or ", empieza la IA")
  end
  return "Salió " .. face .. ", empieza el Jugador " .. starter
end

-- Si le toca a la IA (tras un movimiento o si gano la moneda),
-- programa su jugada con una pausa breve
local function schedule_ai(ctx)
  if mode == "pvc" and S and S.winner == nil and S.turn == 2 then
    ai_pending = true
    local token = ai_token
    if ctx.after then
      ctx:after(450, function() ai_step(ctx, token) end)
    else
      ai_step(ctx, token)
    end
  end
end

-- Fin del tiro de moneda: solo con toque tras el resultado
-- (sin avance automatico); a jugar, y si empieza la IA hace
-- su primera jugada
local function continue_coin(ctx)
  if screen ~= "coin" or not coin or coin.phase ~= "done" then
    return
  end
  ai_token = ai_token + 1  -- cancela los temporizadores de la moneda
  coin = nil
  screen = "game"
  compute_suggestion()
  ctx:invalidate("full")
  schedule_ai(ctx)
end

-- Barajeo/giro tras elegir cara: 8 frames de 120 ms
-- alternando el simbolo de enfrente (y la moneda se aplasta
-- como elipse) hasta caer en el resultado, que espera otro
-- toque para continuar. Ligero: un frame por ctx:after.
local COIN_FRAMES = 8
local function coin_step(ctx, token)
  if token ~= ai_token or screen ~= "coin" or not coin
     or coin.phase ~= "flip" then return end
  coin.step = coin.step + 1
  if coin.step >= COIN_FRAMES then coin.phase = "done" end
  ctx:invalidate()  -- parcial: el giro no flashea toda la hoja
  if coin.phase == "flip" and ctx.after then
    ctx:after(120, function() coin_step(ctx, token) end)
  end
end

-- El usuario elige cara tocando una moneda chiquita
-- (1 = sol, 2 = X) y eso mismo tira la moneda grande
local function flip_coin(ctx, pick, ev)
  if screen ~= "coin" or not coin or coin.phase ~= "choose" then
    return
  end
  coin.pick = pick
  -- sin resembrar y sin la posicion del toque: el resultado
  -- no depende de la cara elegida (bug v0.3.5 en hardware)
  coin.result = coin_result_bit(ctx, ev)
  coin.starter = (coin.result == pick) and 1 or 2
  S.turn = coin.starter
  msg = coin_msg(coin.result, coin.starter)
  msg_alert = false
  coin.phase = "flip"
  coin.step = 0
  ai_token = ai_token + 1
  ctx:invalidate()
  if ctx.after then
    local token = ai_token
    ctx:after(120, function() coin_step(ctx, token) end)
  else
    coin.step = COIN_FRAMES  -- sin temporizador: directo
    coin.phase = "done"
    ctx:invalidate()
  end
end

local function start_game(ctx)
  seed_rng(ctx)  -- tamano, jitter e IA no repiten patron
  local sizes = BOARD_MODES[board_mode].sizes
  local pick = sizes[math.random(#sizes)]
  COLS, ROWS = pick[1], pick[2]
  build_edges()
  S = new_state()
  gen_points()  -- jitter nuevo en cada partida
  sel = nil
  last_edge = nil
  -- Tiro de moneda con eleccion: decide quien empieza (PvP y
  -- PvC, tambien al Reiniciar, que ademas re-sortea el tamano
  -- y repite la eleccion de cara). Arranca esperando que el
  -- usuario toque la moneda chiquita de su cara.
  coin = {pick = nil, result = nil, starter = nil,
          phase = "choose", step = 0, shown_ms = nil}
  pcall(function() coin.shown_ms = ctx.clock:millis() end)
  msg, msg_alert = nil, false
  ai_token = ai_token + 1
  ai_pending, ai_search = false, nil
  screen = "coin"
  compute_suggestion()
  ctx:invalidate("full")
end

local function go_menu(ctx)
  ai_token = ai_token + 1
  ai_pending, ai_search = false, nil
  coin = nil
  sel = nil
  screen = "size"
  ctx:invalidate("full")
end

local function after_move(ctx, captured, mover)
  if S.winner ~= nil then
    msg, msg_alert = nil, true
  elseif captured > 0 then
    if mode == "pvc" then
      msg = (mover == 1) and "¡Cuadro! Repites turno"
            or "La IA cierra un cuadro"
    else
      msg = (mover == 1) and "¡Cuadro para el Jugador 1!"
            or "¡Cuadro para el Jugador 2!"
    end
    msg_alert = true
  else
    msg, msg_alert = "Toca una línea entre dos puntos", false
  end
  compute_suggestion()
  ctx:invalidate()
  schedule_ai(ctx)
end

local function do_ai_move(ctx, ei)
  ai_pending = false
  last_edge = ei
  local captured = apply_move(S, ei)
  after_move(ctx, captured, 2)
end

-- Dificil en el final: evalua cada candidato simulando el resto de
-- la partida (asi descubre el sacrificio de 2 cuadros para quedarse
-- con el control de las cadenas), troceado con ctx:after para que
-- ningun tramo bloquee el hilo Lua
local function hard_search_chunk(ctx, token)
  if token ~= ai_token or screen ~= "game" then return end
  local srch = ai_search
  if not srch then return end
  local done = 0
  local chunk = (COLS * ROWS > 81) and 2 or 4
  while srch.i <= #srch.cands and done < chunk do
    local ei = srch.cands[srch.i]
    srch.i = srch.i + 1
    done = done + 1
    local c = copy_state(S)
    apply_move(c, ei)
    local value = simulate(c)
    if value > srch.best_value then
      srch.best_value, srch.best = value, ei
    end
  end
  if srch.i <= #srch.cands then
    if ctx.after then
      ctx:after(15, function() hard_search_chunk(ctx, token) end)
    else
      hard_search_chunk(ctx, token)
    end
  else
    ai_search = nil
    do_ai_move(ctx, srch.best)
  end
end

ai_step = function(ctx, token)
  if token ~= ai_token or screen ~= "game" then return end
  if not S or S.winner ~= nil or S.turn ~= 2 then
    ai_pending = false
    return
  end
  msg, msg_alert = "Pensando...", false
  ctx:invalidate()
  if difficulty == 1 then
    do_ai_move(ctx, easy_move(S))
  elseif S.free > 54 then
    do_ai_move(ctx, hard_heuristic(S))
  else
    local cands = free_edges(S)
    -- mezclar para desempatar distinto cada partida
    for i = #cands, 2, -1 do
      local j = math.random(i)
      cands[i], cands[j] = cands[j], cands[i]
    end
    ai_search = {cands = cands, i = 1, best = cands[1],
                 best_value = -math.huge}
    hard_search_chunk(ctx, token)
  end
end

local function player_tap_edge(ctx, ei)
  if S.winner ~= nil then return end
  if mode == "pvc" and S.turn ~= 1 then return end
  if S.e[ei] ~= 0 then
    msg, msg_alert = "Esa línea ya está trazada", true
    ctx:invalidate()
    return
  end
  last_edge = ei
  local mover = S.turn
  local captured = apply_move(S, ei)
  after_move(ctx, captured, mover)
end

function on_load(ctx)
  detect_lang(ctx)
  if ctx.state and ctx.state.irregular ~= nil then
    irregular = ctx.state.irregular and true or false
  end
  if ctx.state and ctx.state.hints ~= nil then
    hints_on = ctx.state.hints and true or false
  end
  seed_rng(ctx)  -- cada apertura siembra distinto
  build_edges()
  S = new_state()
  gen_points()
  screen = "size"
end
function on_resume(ctx) detect_lang(ctx) ctx:invalidate("full") end

----------------------------------------------------------------------
-- Geometria compartida dibujo/toques
----------------------------------------------------------------------
local BTN = {x = 48, w = 384, h = 84}
-- count = botones en la capa: con 2 (modo/dificultad, sin
-- Tutorial) el bloque se centra entre los puntos de capa (162)
-- y el panel de descripcion (482); con 3 llena el espacio
local function slot_rect(i, count)
  local top = (count == 2) and 237 or 186
  return {x = BTN.x, y = top + (i - 1) * 102, w = BTN.w, h = BTN.h}
end
local BACK_RECT = {x = 140, y = 640, w = 200, h = 64}
local function lang_rect(i)
  return {x = 140 + (i - 1) * 110, y = 548, w = 90, h = 42}
end
local TOGGLE_RECT = {x = 90, y = 596, w = 300, h = 40}
local GAME_BTN_Y, GAME_BTN_H = 648, 56
-- Boton de hints (PvC Facil): esquina superior derecha de la
-- partida; ? blanco sobre negro = pista activa, ? tachado =
-- apagada (v0.3.2: interrogacion en lugar de estrella)
local HINT_RECT = {x = 398, y = 36, w = 44, h = 44}
local function in_rect(ev, r)
  return ev.x >= r.x and ev.x <= r.x + r.w
     and ev.y >= r.y and ev.y <= r.y + r.h
end

-- Tablero centrado en la caja 384x384 (y 205..589) con casilla
-- ENTERA: 5 -> 76 px, 7 -> 54, 9 -> 42, 11 -> 34 (umbral tactil
-- generoso: max(18, 36% de la casilla)). OJO hardware
-- (bug v0.2.0): con casilla fraccionaria (76.8/54.9/42.7) y el
-- jitter en flotante, TODAS las coordenadas del tablero salian
-- no enteras y el host real no dibujaba guias, puntos, lineas ni
-- cuadros (en inkemu si se veian; banda/marcador/botones, con
-- coordenadas enteras, si salian). Por eso todo el tablero se
-- dibuja con coordenadas enteras redondeadas.
local BOARD = 384
local BY = 205
local function cell() return math.min(BOARD // COLS, BOARD // ROWS) end
local function R(x) return math.floor(x + 0.5) end
local function board_w() return COLS * cell() end
local function board_h() return ROWS * cell() end
local function bx() return (W - board_w()) // 2 end
local function by() return BY + (BOARD - board_h()) // 2 end

-- Puntos de la cuadricula, con jitter acotado si irregular:
-- interiores +/-18% del paso en ambos ejes; bordes solo a lo largo
-- del borde (+/-10%, el contorno sigue rectangular y cabe igual);
-- esquinas fijas. La topologia no cambia: cada cuadro es un
-- cuadrilatero convexo y las reglas quedan intactas.
gen_points = function()
  local cs, x0, y0 = cell(), bx(), by()
  pts = {}
  for r = 1, ROWS + 1 do
    pts[r] = {}
    for c = 1, COLS + 1 do
      local dx, dy = 0, 0
      if irregular then
        local edge_r = (r == 1 or r == ROWS + 1)
        local edge_c = (c == 1 or c == COLS + 1)
        local function jit(frac)
          return (math.random() * 2 - 1) * frac * cs
        end
        if not edge_r and not edge_c then
          dx, dy = jit(0.18), jit(0.18)
        elseif edge_r and not edge_c then
          dx = jit(0.10)
        elseif edge_c and not edge_r then
          dy = jit(0.10)
        end
      end
      pts[r][c] = {R(x0 + (c - 1) * cs + dx),
                   R(y0 + (r - 1) * cs + dy)}
    end
  end
end

local function edge_ends(e)
  local a, b
  if e.h then a, b = pts[e.r][e.c], pts[e.r][e.c + 1]
  else a, b = pts[e.r][e.c], pts[e.r + 1][e.c] end
  return a[1], a[2], b[1], b[2]
end

-- Esquinas del cuadro (r, c) en orden, y su centroide
local function box_quad(r, c)
  return {pts[r][c], pts[r][c + 1], pts[r + 1][c + 1], pts[r + 1][c]}
end
local function quad_center(q)
  local x, y = 0, 0
  for i = 1, 4 do x, y = x + q[i][1], y + q[i][2] end
  return R(x / 4), R(y / 4)
end

----------------------------------------------------------------------
-- Dibujo: papel cuadriculado, grises y tramas
----------------------------------------------------------------------
local function paper(g)
  g:clear(0)
  g:pattern(0, 0, W, H, {kind = "dot", density = 4})
  -- sombra de la hoja: trama cruzada desplazada
  g:pattern(34, 34, 432, 742, {kind = "cross"})
  -- la hoja
  g:rect(24, 24, 432, 742, {radius = 10, fill = true, color = 0})
  g:rect(24, 24, 432, 742, {radius = 10, line_width = 2})
end

-- Agujeros de carpeta: decoracion, se dibuja DESPUES del tablero
local function paper_holes(g)
  for _, y in ipairs({120, 300, 480, 660}) do
    g:circle(24, y, 9, {fill = true, color = 0})
    g:circle(24, y, 9, {line_width = 2})
  end
end

-- Mini cuadricula decorativa (icono de menu y encabezado)
local function mini_grid(g, cx, cy, n, size, filled)
  -- coordenadas enteras tambien en el icono (bug v0.2.0)
  local step = math.floor(size / n)
  local x0, y0 = cx - (step * n) // 2, cy - (step * n) // 2
  if filled then
    g:pattern(x0, y0, step, step, {kind = "dot", density = 35})
    g:pattern(x0 + step, y0 + step, step, step, {kind = "cross"})
  end
  for i = 0, n do
    for j = 0, n do
      g:circle(x0 + i * step, y0 + j * step, 3,
               {fill = true, color = 0})
      g:circle(x0 + i * step, y0 + j * step, 3, {line_width = 2})
    end
  end
  -- dos lineas de ejemplo: solida y doble
  g:line(x0, y0, x0 + step, y0, {line_width = 5})
  g:line(x0 + step, y0 + step - 3, x0 + 2 * step, y0 + step - 3,
         {line_width = 2})
  g:line(x0 + step, y0 + step + 3, x0 + 2 * step, y0 + step + 3,
         {line_width = 2})
end

local function wavy_underline(g, cx, y, half_w)
  local pts = {}
  for x = -half_w, half_w, 8 do
    pts[#pts + 1] = cx + x
    pts[#pts + 1] = y + ((x // 8) % 2 == 0 and 0 or 4)
  end
  g:polyline(pts, {line_width = 3})
end

local function header(ctx, g, title, subtitle, compact)
  -- ornamentos: muestra de linea de cada jugador entre dos puntos
  -- (compact en partida: ahorra primitivas para el tablero)
  for _, o in ipairs(compact and {} or {{84, 1}, {W - 84, 2}}) do
    local cx, player = o[1], o[2]
    if player == 1 then
      g:line(cx - 24, 78, cx + 24, 78, {line_width = 7})
    else
      g:line(cx - 24, 74, cx + 24, 74, {line_width = 3})
      g:line(cx - 24, 82, cx + 24, 82, {line_width = 3})
    end
    for _, dx in ipairs({-24, 24}) do
      g:circle(cx + dx, 78, 7, {fill = true, color = 0})
      g:circle(cx + dx, 78, 7, {line_width = 3})
      g:circle(cx + dx, 78, 2, {fill = true})
    end
  end
  draw_fit(ctx, g, W // 2, 52, tr(title), "large", 250, {bold = true})
  wavy_underline(g, W // 2, 96, 90)
  if subtitle then
    draw_fit(ctx, g, W // 2, 108, tr(subtitle), "small", 360)
  end
end

-- Boton de papel: sombra de trama cruzada, borde, medallon con
-- icono dibujado por la funcion icon(g, cx, cy).
-- Seleccionado (v0.3.5): SIN trama de relleno. Antes el patron
-- dot density 10 cubria todo el boton (384x84) y, sumado al
-- invalidate("full") de cada toque de seleccion, en hardware
-- se oscurecia la pantalla entera (flash de refresco completo
-- + gris grande). Ahora solo borde grueso doble, medallon con
-- anillo grueso y rombo: el cambio de frame es minimo y la
-- seleccion se refresca parcial (ctx:invalidate() sin "full").
local function paper_button(ctx, g, r, title, subtitle, icon, selected)
  g:pattern(r.x + 7, r.y + 7, r.w, r.h, {kind = "cross"})
  g:rect(r.x, r.y, r.w, r.h, {radius = 8, fill = true, color = 0})
  g:rect(r.x, r.y, r.w, r.h,
         {radius = 8, line_width = selected and 5 or 2})
  if selected then
    g:rect(r.x + 6, r.y + 6, r.w - 12, r.h - 12,
           {radius = 6, line_width = 2})
  end
  if icon then
    g:circle(r.x + 52, r.y + r.h // 2, 34, {fill = true, color = 0})
    g:circle(r.x + 52, r.y + r.h // 2, 34,
             {line_width = selected and 5 or 2})
    icon(g, r.x + 52, r.y + r.h // 2)
  end
  local cx = icon and (r.x + 100 + (r.w - 112) // 2) or (r.x + r.w // 2)
  local max_w = icon and (r.w - 124) or (r.w - 24)
  if subtitle then
    draw_fit(ctx, g, cx, r.y + 10, tr(title), "large", max_w,
             {bold = true})
    draw_fit(ctx, g, cx, r.y + 50, tr(subtitle), "small", max_w)
  else
    draw_fit(ctx, g, cx, r.y + r.h // 2 - 16, tr(title), "large",
             max_w, {bold = true})
  end
  if selected then
    -- rombo marcador: primer toque hecho, falta confirmar
    local mx, my = r.x + r.w - 22, r.y + r.h // 2
    g:polygon({mx, my - 12, mx + 12, my, mx, my + 12, mx - 12, my},
              {fill = true})
    g:circle(mx, my, 4, {fill = true, color = 0})
  end
end

-- Panel de descripcion (seleccion en dos toques): que hace la
-- opcion tocada y el aviso de tocar otra vez para confirmar
local DESC_RECT = {x = 48, y = 482, w = 384, h = 56}
local function draw_desc(ctx, g, line1, line2)
  local r = DESC_RECT
  g:rect(r.x, r.y, r.w, r.h, {radius = 8, fill = true, color = 0})
  g:pattern(r.x + 3, r.y + 3, r.w - 6, r.h - 6,
            {kind = "dot", density = 5})
  g:rect(r.x, r.y, r.w, r.h, {radius = 8, line_width = 2})
  draw_fit(ctx, g, W // 2, r.y + 8, tr(line1), "small", 356,
           {bold = true})
  if line2 then
    draw_fit(ctx, g, W // 2, r.y + 32, tr(line2), "small", 356)
  end
end

local function small_button(ctx, g, r, title, selected)
  g:pattern(r.x + 5, r.y + 5, r.w, r.h, {kind = "dot", density = 40})
  if selected then
    g:rect(r.x, r.y, r.w, r.h, {radius = 18, fill = true})
    draw_fit(ctx, g, r.x + r.w // 2, r.y + r.h // 2 - 14, title,
             "medium", r.w - 16, {bold = true, color = 0})
  else
    g:rect(r.x, r.y, r.w, r.h, {radius = 18, fill = true, color = 0})
    g:rect(r.x, r.y, r.w, r.h, {radius = 18, line_width = 2})
    draw_fit(ctx, g, r.x + r.w // 2, r.y + r.h // 2 - 14, title,
             "medium", r.w - 16, {bold = true})
  end
end

local function layer_dots(g, layer)
  for i = 1, 3 do
    local cx = W // 2 + (i - 2) * 34
    if i <= layer then
      g:circle(cx, 162, 7, {fill = true})
    else
      g:circle(cx, 162, 7, {fill = true, color = 0})
      g:circle(cx, 162, 7, {line_width = 2})
    end
  end
end

local function draw_size(ctx, g)
  paper(g) paper_holes(g)
  header(ctx, g, "Timbiriche", "Cierra cuadros, gana la hoja")
  layer_dots(g, 1)
  for i = 1, 3 do
    local m = BOARD_MODES[i]
    paper_button(ctx, g, slot_rect(i), m.name, m.sub,
                 function(gg, cx, cy)
                   mini_grid(gg, cx, cy, i + 1, 42, true)
                 end,
                 sel == i)
  end
  if sel then
    draw_desc(ctx, g, BOARD_MODES[sel].desc,
              "Tócala otra vez para confirmar")
  else
    draw_desc(ctx, g, "Toca una hoja para ver qué hace",
              "Total impar: nunca hay empate")
  end
  small_button(ctx, g, lang_rect(1), "ES", lang == "es")
  small_button(ctx, g, lang_rect(2), "EN", lang == "en")
  small_button(ctx, g, TOGGLE_RECT,
               tr(irregular and "Cuadrícula: irregular"
                             or "Cuadrícula: recta"), irregular)
  small_button(ctx, g, BACK_RECT, tr("Salir"), false)
end

local MODE_DESCS = {
  "Dos personas, turnos en el mismo lector",
  "Contra la mini IA; eres el Jugador 1",
}
local function draw_mode(ctx, g)
  paper(g) paper_holes(g)
  header(ctx, g, "Timbiriche", "¿Cómo quieres jugar?")
  layer_dots(g, 2)
  paper_button(ctx, g, slot_rect(1, 2), "2 jugadores (PvP)",
               "En el mismo lector",
               function(gg, cx, cy)
                 gg:line(cx - 22, cy - 10, cx + 22, cy - 10,
                         {line_width = 7})
                 gg:line(cx - 22, cy + 8, cx + 22, cy + 8,
                         {line_width = 2})
                 gg:line(cx - 22, cy + 15, cx + 22, cy + 15,
                         {line_width = 2})
               end, sel == 1)
  paper_button(ctx, g, slot_rect(2, 2), "Contra la IA (PvC)",
               "Mini IA, dos dificultades",
               function(gg, cx, cy)
                 gg:rect(cx - 20, cy - 14, 40, 32,
                         {radius = 6, fill = true, color = 0})
                 gg:rect(cx - 20, cy - 14, 40, 32,
                         {radius = 6, line_width = 3})
                 gg:line(cx, cy - 14, cx, cy - 24, {line_width = 3})
                 gg:circle(cx, cy - 27, 4, {fill = true})
                 gg:circle(cx - 9, cy - 2, 4, {fill = true})
                 gg:circle(cx + 9, cy - 2, 4, {fill = true})
                 gg:line(cx - 9, cy + 10, cx + 9, cy + 10,
                         {line_width = 3})
               end, sel == 2)
  if sel then
    draw_desc(ctx, g, MODE_DESCS[sel],
              "Tócala otra vez para confirmar")
  else
    draw_desc(ctx, g, "Toca un modo para ver qué hace",
              "En PvC eres el Jugador 1")
  end
  small_button(ctx, g, BACK_RECT, tr("Volver"), false)
end


-- Simbolos de dificultad dibujados con codigo (v0.3.1, pedido de
-- Yeudiel): Facil = estrella, Dificil = calavera. Coordenadas
-- enteras; r = radio aprox. del icono.
local function draw_star(g, cx, cy, r, filled, color)
  local pts = {}
  for k = 0, 9 do
    local ang = -math.pi / 2 + k * math.pi / 5
    local rad = (k % 2 == 0) and r or math.floor(r * 0.45)
    pts[#pts + 1] = cx + R(math.cos(ang) * rad)
    pts[#pts + 1] = cy + R(math.sin(ang) * rad)
  end
  if filled then
    g:polygon(pts, {fill = true, color = color})
  else
    g:polygon(pts, {line_width = 3, color = color})
  end
end

local function draw_skull(g, cx, cy, r)
  -- craneo: circulo + mandibula, ojos y nariz rellenos, dientes
  g:circle(cx, cy - r // 4, r * 3 // 4,
           {fill = true, color = 0})
  g:circle(cx, cy - r // 4, r * 3 // 4, {line_width = 3})
  local jaw_w, jaw_y = r, cy + r // 3
  g:rect(cx - jaw_w // 2, jaw_y, jaw_w, r * 2 // 3,
         {fill = true, color = 0})
  g:rect(cx - jaw_w // 2, jaw_y, jaw_w, r * 2 // 3, {line_width = 3})
  local eye = math.max(3, r // 4)
  g:circle(cx - r // 3, cy - r // 4, eye, {fill = true})
  g:circle(cx + r // 3, cy - r // 4, eye, {fill = true})
  g:polygon({cx, cy, cx - eye // 2, cy + r // 4,
             cx + eye // 2, cy + r // 4}, {fill = true})
  for k = -1, 1 do
    g:line(cx + k * r // 3, jaw_y + 3, cx + k * r // 3,
           jaw_y + r * 2 // 3 - 3, {line_width = 2})
  end
end

local function draw_diff_icon(g, cx, cy, diff, r)
  if diff == 1 then draw_star(g, cx, cy, r, true)
  else draw_skull(g, cx, cy, r) end
end

local function draw_difficulty(ctx, g)
  paper(g) paper_holes(g)
  header(ctx, g, "Timbiriche", "Dificultad de la IA")
  layer_dots(g, 3)
  for i = 1, 2 do
    paper_button(ctx, g, slot_rect(i, 2), DIFF_NAMES[i], DIFF_DESCS[i],
                 function(gg, cx, cy)
                   draw_diff_icon(gg, cx, cy, i, 24)
                 end, sel == i)
  end
  if sel then
    draw_desc(ctx, g, DIFF_LONG[sel],
              "Tócala otra vez para confirmar")
  else
    draw_desc(ctx, g, "Toca una dificultad para verla",
              "La sugerencia ? vive en Fácil")
  end
  small_button(ctx, g, BACK_RECT, tr("Volver"), false)
end

-- Muestra de linea de cada jugador: 1 solida gruesa, 2 doble
local function line_swatch(g, cx, cy, player, half_w)
  if player == 1 then
    g:line(cx - half_w, cy, cx + half_w, cy, {line_width = 7})
  else
    g:line(cx - half_w, cy - 4, cx + half_w, cy - 4, {line_width = 3})
    g:line(cx - half_w, cy + 4, cx + half_w, cy + 4, {line_width = 3})
  end
end

local function draw_edge(g, e, player)
  local x1, y1, x2, y2 = edge_ends(e)
  if player == 1 then
    g:line(x1, y1, x2, y2, {line_width = 7})
  elseif COLS * ROWS > 81 then
    -- tablero grande (Pliego 9x11/11x9/11x11): linea fina simple
    -- en vez de doble, para mantener el frame <600 primitivas;
    -- se distingue de la gruesa del Jugador 1 por el grosor
    g:line(x1, y1, x2, y2, {line_width = 3})
  else
    -- linea doble: desplazamiento perpendicular al segmento
    local dx, dy = x2 - x1, y2 - y1
    local len = math.sqrt(dx * dx + dy * dy)
    local nx, ny = R(-dy / len * 4), R(dx / len * 4)
    g:line(x1 + nx, y1 + ny, x2 + nx, y2 + ny, {line_width = 3})
    g:line(x1 - nx, y1 - ny, x2 - nx, y2 - ny, {line_width = 3})
  end
end

-- Trama del cuadro capturado. OJO presupuesto de primitivas: el
-- host corta el frame pasadas ~1000 llamadas de dibujo (medido en
-- inkemu; en hardware seria igual o peor), asi que la trama va con
-- UN g:pattern por cuadro: rectangulo centrado de 58% de la
-- casilla, que queda dentro del cuadrilatero aun con el jitter
-- maximo (18%): el borde del cuadro dista >=32% del centro y la
-- esquina del rectangulo llega al 41% en diagonal contra >=45%
-- de la esquina del cuadrilatero. En recta puede ser 80%.
local function hatch_box(g, q, owner)
  local cx, cy = quad_center(q)
  local size = R(cell() * (irregular and 0.58 or 0.80))
  if owner == 1 then
    g:pattern(cx - size // 2, cy - size // 2, size, size,
              {kind = "dot", density = 22})
  else
    g:pattern(cx - size // 2, cy - size // 2, size, size,
              {kind = "cross"})
  end
end

local function turn_label()
  if S.winner ~= nil then
    if S.winner == 0 then return "EMPATE" end
    if mode == "pvc" then
      return S.winner == 1 and "¡GANASTE!" or "GANA LA IA"
    end
    return S.winner == 1 and "GANA EL JUGADOR 1" or "GANA EL JUGADOR 2"
  end
  if mode == "pvc" then
    return S.turn == 1 and "TU TURNO" or "TURNO DE LA IA"
  end
  return S.turn == 1 and "TURNO: JUGADOR 1" or "TURNO: JUGADOR 2"
end


-- Una moneda dibujada con codigo: elipse (rx aplastado
-- durante el giro) con sol (1) o X (2) enfrente. Sirve para
-- las dos chiquitas de eleccion y para la grande que gira.
-- Coordenadas enteras (en hardware los decimales se pierden).
local function draw_coin_face(g, cx, cy, rx, ry, face)
  local function ellipse(erx, ery, opts)
    local pts = {}
    for k = 0, 27 do
      local ang = k * 2 * math.pi / 28
      pts[#pts + 1] = cx + R(math.cos(ang) * erx)
      pts[#pts + 1] = cy + R(math.sin(ang) * ery)
    end
    g:polygon(pts, opts)
  end
  ellipse(rx, ry, {fill = true, color = 0})
  if rx >= 34 then
    ellipse(R(rx * 0.80), R(ry * 0.80), {line_width = 2})
    local sx, sy = R(rx * 0.42), R(ry * 0.42)
    if face == 1 then
      -- sol: circulo central y 8 rayos
      g:circle(cx, cy, R(sx * 0.55), {line_width = 5})
      for k = 0, 7 do
        local ang = k * math.pi / 4
        local ca, sa = math.cos(ang), math.sin(ang)
        g:line(cx + R(ca * sx * 0.75), cy + R(sa * sy * 0.80),
               cx + R(ca * sx), cy + R(sa * sy * 1.10),
               {line_width = 5})
      end
    else
      -- cruz: una X grande
      g:line(cx - sx, cy - sy, cx + sx, cy + sy, {line_width = 9})
      g:line(cx - sx, cy + sy, cx + sx, cy - sy, {line_width = 9})
    end
  end
  ellipse(rx, ry, {line_width = 4})
end

-- Tiro de moneda con eleccion: dos monedas chiquitas tocables
-- (sol / X) para elegir cara; al tocar una, la moneda grande
-- se barajea alternando el simbolo de enfrente y al caer dice
-- que salio y quien empieza, esperando toque para continuar.
local function draw_coin(ctx, g)
  paper(g) paper_holes(g)
  header(ctx, g, "Tiro de moneda",
         tr(BOARD_MODES[board_mode].name) .. " · " .. COLS .. "×" .. ROWS)
  local phase = coin and coin.phase or "done"
  if phase == "choose" then
    local prompt = mode == "pvc" and "Elige tu cara"
                   or "Jugador 1, elige tu cara"
    draw_fit(ctx, g, W // 2, 238, tr(prompt), "large", 400,
             {bold = true})
    for i = 1, 2 do
      local c = COIN_PICK[i]
      -- sombra de trama, como los botones del menu
      g:pattern(c.x - c.r + 8, c.y - c.r + 10, c.r * 2, c.r * 2,
                {kind = "cross"})
      draw_coin_face(g, c.x, c.y, c.r, c.r, i)
      draw_fit(ctx, g, c.x, c.y + c.r + 18,
               i == 1 and tr("Sol") or "X", "medium", 140,
               {bold = true})
    end
    return
  end
  local result = coin and coin.result or 1
  local starter = coin and coin.starter or 1
  local step = coin and coin.step or COIN_FRAMES
  -- durante el barajeo el simbolo de enfrente alterna sol / X
  -- y el ultimo frame cae en el resultado
  local face = result
  if phase == "flip" and (COIN_FRAMES - step) % 2 == 1 then
    face = 3 - result
  end
  local rx = 100
  if phase == "flip" then
    rx = ({100, 62, 20, 62, 100, 62, 20, 62, 100})[step + 1] or 100
  end
  draw_coin_face(g, W // 2, 368, rx, 100, face)
  if phase == "flip" then
    draw_fit(ctx, g, W // 2, 536, tr("Tirando la moneda..."),
             "medium", 340, {bold = true})
  else
    draw_fit(ctx, g, W // 2, 536,
             tr(coin_msg(result, starter)), "large", 420,
             {bold = true})
    draw_fit(ctx, g, W // 2, 604, tr("Toca para continuar"),
             "small", 320)
  end
end

local function draw_game(ctx, g)
  -- ORDEN v0.2.1 (bug hardware v0.2.0): primero el fondo minimo
  -- de la hoja y ENSEGUIDA el tablero completo (guias, cuadros,
  -- lineas, puntos); todo lo decorativo (encabezado, banda,
  -- marcador, botones) va DESPUES. Si el host cortara el frame
  -- por primitivas, lo que se perderia seria decoracion, no el
  -- tablero. Presupuesto: <600 primitivas en el peor frame
  -- (9x9 final), medido con frame_commands de inkemu.
  paper(g)
  local cs, x0, y0 = cell(), bx(), by()
  g:pattern(x0 - 6, y0 - 6, board_w() + 12, board_h() + 12,
            {kind = "dot", density = 3})
  -- guias: UN punto central por arista libre (antes 2-3)
  for i, e in ipairs(edges) do
    if S.e[i] == 0 then
      local ex1, ey1, ex2, ey2 = edge_ends(e)
      g:rect(R((ex1 + ex2) / 2) - 1, R((ey1 + ey2) / 2) - 1,
             3, 3, {fill = true})
    end
  end
  -- cuadros capturados: trama + numero (sin circulo en 9x9)
  for r = 1, ROWS do for c = 1, COLS do
    local owner = S.o[(r - 1) * COLS + c]
    if owner ~= 0 then
      local q = box_quad(r, c)
      hatch_box(g, q, owner)
      -- numero solo hasta 81 cuadros; en Pliego grande la trama
      -- ya distingue al dueno y el frame queda <600 primitivas
      if COLS * ROWS <= 81 then
        local cx, cy = quad_center(q)
        if cs >= 50 then
          g:circle(cx, cy, 13, {fill = true, color = 0})
          g:circle(cx, cy, 13, {line_width = 2})
        end
        g:text(cx, cy - 10, tostring(owner),
               {font = ctx.fonts.small, align = "center", bold = true})
      end
    end
  end end
  -- lineas trazadas
  for i, e in ipairs(edges) do
    if S.e[i] ~= 0 then draw_edge(g, e, S.e[i]) end
  end
  -- ultima jugada: rombo en el punto medio
  if last_edge then
    local x1, y1, x2, y2 = edge_ends(edges[last_edge])
    local mx, my = R((x1 + x2) / 2), R((y1 + y2) / 2)
    g:circle(mx, my, 12, {fill = true, color = 0})
    g:polygon({mx, my - 11, mx + 11, my, mx, my + 11, mx - 11, my},
              {fill = true})
    g:circle(mx, my, 4, {fill = true, color = 0})
  end
  -- sugerencia (Facil): anillo y distintivo ?
  if suggestion and S.e[suggestion] == 0 then
    local x1, y1, x2, y2 = edge_ends(edges[suggestion])
    local mx, my = R((x1 + x2) / 2), R((y1 + y2) / 2)
    g:circle(mx, my, 15, {fill = true, color = 0})
    g:circle(mx, my, 15, {line_width = 3})
    g:circle(mx, my, 10, {line_width = 2})
    g:circle(mx + 16, my - 16, 11, {fill = true})
    g:text(mx + 16, my - 25, "?",
           {font = ctx.fonts.small, align = "center", bold = true,
            color = 0})
  end
  -- puntos: UN circulo solido por punto (antes anillo+relleno);
  -- en casilla grande se suma el anillo blanco clasico
  for r = 1, ROWS + 1 do for c = 1, COLS + 1 do
    local x, y = pts[r][c][1], pts[r][c][2]
    if cs >= 54 then
      g:circle(x, y, 7, {fill = true, color = 0})
      g:circle(x, y, 7, {line_width = 3})
      g:circle(x, y, 2, {fill = true})
    else
      g:circle(x, y, 6, {fill = true})
    end
  end end
  -- ===== decoracion e interfaz, despues del tablero =====
  header(ctx, g, "Timbiriche", nil, true)
  if mode == "pvc" and difficulty == 1 then
    local r = HINT_RECT
    local active = hints_on and suggestion ~= nil
    if active then
      g:rect(r.x, r.y, r.w, r.h, {radius = 10, fill = true})
      draw_fit(ctx, g, r.x + r.w // 2, r.y + 8, "?", "large", 36,
               {bold = true, color = 0})
    else
      g:rect(r.x, r.y, r.w, r.h,
             {radius = 10, fill = true, color = 0})
      g:rect(r.x, r.y, r.w, r.h, {radius = 10, line_width = 2})
      if not hints_on then
        -- tachado con halo blanco para que el ? siga legible
        g:line(r.x + 8, r.y + r.h - 8, r.x + r.w - 8, r.y + 8,
               {line_width = 3})
        g:circle(r.x + r.w // 2, r.y + r.h // 2, 13,
                 {fill = true, color = 0})
      end
      draw_fit(ctx, g, r.x + r.w // 2, r.y + 8, "?", "large", 36,
               {bold = true})
    end
  end
  -- Banda de turno: tira de papel con sombra de trama
  local shown = S.winner ~= nil and (S.winner == 0 and S.turn or S.winner)
                or S.turn
  g:rect(48, 98, 384, 44, {radius = 8, fill = true, color = 0})
  if shown == 2 then
    g:pattern(51, 101, 378, 38, {kind = "dot", density = 14})
  end
  g:rect(48, 98, 384, 44, {radius = 8, line_width = 3})
  line_swatch(g, 92, 120, shown, 26)
  draw_fit(ctx, g, 268, 108, tr(turn_label()), "medium", 300,
           {bold = true})
  -- Pastilla de mensaje
  if msg then
    if msg_alert then
      g:rect(48, 152, 384, 38, {radius = 16, fill = true})
      draw_fit(ctx, g, W // 2, 160, tr(msg), "small", 360,
               {bold = true, color = 0})
    else
      g:rect(48, 152, 384, 38, {radius = 16, fill = true, color = 0})
      g:rect(48, 152, 384, 38, {radius = 16, line_width = 2})
      draw_fit(ctx, g, W // 2, 160, tr(msg), "small", 360,
               {bold = true})
    end
  end
  -- Marcador con muestras de trama
  local name1 = mode == "pvc" and "Tú" or "Jugador 1"
  local name2 = mode == "pvc" and "IA" or "Jugador 2"
  g:pattern(48, 602, 34, 26, {kind = "dot", density = 22})
  g:rect(48, 602, 34, 26, {line_width = 2})
  draw_fit(ctx, g, 146, 604, tr(name1) .. ": " .. S.sc[1],
           "small", 116, {bold = true})
  if mode == "pvc" then
    draw_diff_icon(g, 198, 615, difficulty, 12)
    draw_fit(ctx, g, 254, 604, tr(DIFF_NAMES[difficulty]),
             "small", 96, {bold = true})
  else
    draw_fit(ctx, g, W // 2, 604, "PvP", "small", 110, {bold = true})
  end
  draw_fit(ctx, g, 336, 604, tr(name2) .. ": " .. S.sc[2],
           "small", 112, {bold = true})
  g:pattern(398, 602, 34, 26, {kind = "cross"})
  g:rect(398, 602, 34, 26, {line_width = 2})
  -- Botones Menu / Reiniciar / Salir
  local labels = {"Menu", "Reiniciar", "Salir"}
  for i = 1, 3 do
    local r = {x = 48 + (i - 1) * 132, y = GAME_BTN_Y, w = 120,
               h = GAME_BTN_H}
    g:rect(r.x, r.y, r.w, r.h, {radius = 8, fill = true, color = 0})
    g:rect(r.x, r.y, r.w, r.h, {radius = 8, line_width = 2})
    draw_fit(ctx, g, r.x + r.w // 2, r.y + 16, tr(labels[i]),
             "medium", r.w - 14, {bold = true})
  end
  local help = "Cierra el cuarto lado y captura"
  if S.winner ~= nil then help = "Reiniciar o Menu: otra partida"
  elseif suggestion then help = "Sugerencia: la línea con ?" end
  draw_fit(ctx, g, W // 2, 716, tr(help), "small", 380)
  -- Banner de fin de partida sobre el tablero
  if S.winner ~= nil then
    local cy = by() + board_h() // 2
    g:rect(80, cy - 40, 320, 76, {radius = 10, fill = true, color = 0})
    g:pattern(84, cy - 36, 312, 68, {kind = "dot", density = 12})
    g:rect(80, cy - 40, 320, 76, {radius = 10, line_width = 3})
    draw_fit(ctx, g, W // 2, cy - 28, tr(turn_label()), "large", 300,
             {bold = true})
    draw_fit(ctx, g, W // 2, cy + 12,
             tr(name1) .. " " .. S.sc[1] .. " - " .. S.sc[2] .. " "
             .. tr(name2), "small", 300, {bold = true})
  end
end

function on_draw(ctx, g)
  detect_lang(ctx)
  if screen == "size" then draw_size(ctx, g)
  elseif screen == "mode" then draw_mode(ctx, g)
  elseif screen == "difficulty" then draw_difficulty(ctx, g)
  elseif screen == "coin" then draw_coin(ctx, g)
  else draw_game(ctx, g) end
end

----------------------------------------------------------------------
-- Entrada
----------------------------------------------------------------------
local function nearest_edge(x, y)
  local best, best_d = nil, math.huge
  for i, e in ipairs(edges) do
    local x1, y1, x2, y2 = edge_ends(e)
    local dx, dy = x2 - x1, y2 - y1
    local len2 = dx * dx + dy * dy
    local t = ((x - x1) * dx + (y - y1) * dy) / len2
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    local px, py = x1 + t * dx - x, y1 + t * dy - y
    local d = math.sqrt(px * px + py * py)
    if d < best_d then best, best_d = i, d end
  end
  local threshold = math.max(18, cell() * 0.36)
  if best_d <= threshold then return best end
  return nil
end

function on_input(ctx, ev)
  if ev.type == "pointer" and ev.phase == "up" and ev.gesture == "tap" then
    if screen == "coin" then
      if coin and coin.phase == "choose" then
        for i = 1, 2 do
          local c = COIN_PICK[i]
          local dx, dy = ev.x - c.x, ev.y - c.y
          if dx * dx + dy * dy <= (c.r + 14) * (c.r + 14) then
            flip_coin(ctx, i, ev)
            break
          end
        end
      elseif coin and coin.phase == "done" then
        continue_coin(ctx)
      end
      return true
    end
    if screen == "size" then
      for i = 1, 3 do
        if in_rect(ev, slot_rect(i)) then
          if sel == i then
            board_mode = i sel = nil
            screen = "mode" ctx:invalidate("full")
          else
            sel = i ctx:invalidate()
          end
          return true
        end
      end
      if in_rect(ev, TOGGLE_RECT) then
        irregular = not irregular
        if ctx.state then
          ctx.state.irregular = irregular
          if ctx.save_state then
            pcall(function() ctx:save_state() end)
          end
        end
        ctx:invalidate()
      elseif in_rect(ev, lang_rect(1)) then set_lang(ctx, "es")
      elseif in_rect(ev, lang_rect(2)) then set_lang(ctx, "en")
      elseif in_rect(ev, BACK_RECT) then ctx:quit() end
      return true
    end
    if screen == "mode" then
      if in_rect(ev, BACK_RECT) then
        sel = nil screen = "size" ctx:invalidate("full")
      elseif in_rect(ev, slot_rect(1, 2)) then
        if sel == 1 then
          mode = "pvp" sel = nil start_game(ctx)
        else sel = 1 ctx:invalidate() end
      elseif in_rect(ev, slot_rect(2, 2)) then
        if sel == 2 then
          mode = "pvc" sel = nil
          screen = "difficulty" ctx:invalidate("full")
        else sel = 2 ctx:invalidate() end
      end
      return true
    end
    if screen == "difficulty" then
      if in_rect(ev, BACK_RECT) then
        sel = nil screen = "mode" ctx:invalidate("full")
      else
        for i = 1, 2 do
          if in_rect(ev, slot_rect(i, 2)) then
            if sel == i then
              difficulty = i sel = nil
              start_game(ctx)
            else
              sel = i ctx:invalidate()
            end
            break
          end
        end
      end
      return true
    end
    -- Pantalla de juego
    if mode == "pvc" and difficulty == 1
       and in_rect(ev, HINT_RECT) then
      hints_on = not hints_on
      if ctx.state then
        ctx.state.hints = hints_on
        if ctx.save_state then
          pcall(function() ctx:save_state() end)
        end
      end
      compute_suggestion()
      ctx:invalidate()
      return true
    end
    if ev.y >= GAME_BTN_Y and ev.y <= GAME_BTN_Y + GAME_BTN_H then
      if ev.x < 180 then go_menu(ctx)
      elseif ev.x < 312 then start_game(ctx)
      else ctx:quit() end
      return true
    end
    local ei = nearest_edge(ev.x, ev.y)
    if ei then player_tap_edge(ctx, ei) end
    return true
  end
  -- Back en la bajada, como en Damas y Ajedrez
  if ev.type == "key" and ev.key == "back" and ev.phase == "up"
     and back_consumed then
    back_consumed = false
    return true
  end
  if ev.type == "key" and ev.key == "back" and ev.phase == "down" then
    back_consumed = true
    if screen == "game" or screen == "coin" then
      go_menu(ctx)
      return true
    elseif screen == "difficulty" then
      sel = nil screen = "mode" ctx:invalidate("full")
      return true
    elseif screen == "mode" then
      sel = nil screen = "size" ctx:invalidate("full")
      return true
    end
    back_consumed = false
    return false
  end
  return false
end
