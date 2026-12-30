#!/usr/bin/env python3
"""Pruebas de Timbiriche v0.3.7 en el emulador inkemu.
Uso: /tmp/xtvenv/bin/python tools/test_app.py"""
import re, time, pathlib, sys
from inkemu import Emu

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "app"
SHOTS = ROOT / "shots"
SHOTS.mkdir(exist_ok=True)

SLOT = {1: (240, 228), 2: (240, 330), 3: (240, 432)}
TWO = {1: (240, 279), 2: (240, 381)}  # capas de 2 botones, centradas
HINT_BTN = (420, 58)
BACK = (240, 672)
MENU_BTN, RESTART_BTN = (108, 676), (240, 676)
ES_PILL, EN_PILL = (185, 569), (295, 569)
TOGGLE = (240, 616)

MODES = {
    1: {(3, 5), (5, 5), (5, 7), (7, 5)},          # Hoja suelta
    2: {(7, 7), (7, 9), (9, 7)},                  # Cuaderno
    3: {(9, 9), (9, 11), (11, 9), (11, 11)},      # Pliego
}

fails = []
def check(cond, label):
    print(("OK  " if cond else "FAIL") + " " + label)
    if not cond:
        fails.append(label)

def texts(emu):
    return " | ".join(t.get("text", "") for t in emu.texts())

def noerr(emu, label):
    check(emu.errors == [], f"sin errores Lua: {label} {emu.errors}")

def choose(emu, i, slots=SLOT):
    """Seleccion en dos toques: describir + confirmar."""
    emu.tap(*slots[i]); emu.tap(*slots[i])

def parse_size(emu):
    m = re.search(r"(\d+)×(\d+)", texts(emu))
    assert m, f"sin tamano en pantalla: {texts(emu)}"
    return int(m.group(1)), int(m.group(2))

STARTER1 = ("empieza el Jugador 1", "empiezas tú",
            "Player 1 starts", "you start")
STARTER2 = ("empieza el Jugador 2", "empieza la IA",
            "Player 2 starts", "the AI starts")
COIN_PICK = {1: (150, 392), 2: (330, 392)}  # sol / X
def parse_starter(t):
    if any(x in t for x in STARTER1): return 1
    if any(x in t for x in STARTER2): return 2
    return None

def parse_face(t):
    if "Salió sol" in t or "Sun came up" in t: return 1
    if "Salió X" in t or "X came up" in t: return 2
    return None

def coin_choosing(emu):
    """La moneda espera que el usuario elija cara tocando
    una de las dos monedas chiquitas (sol / X)."""
    t = texts(emu)
    assert "Tiro de moneda" in t or "Coin toss" in t, t
    assert ("Elige tu cara" in t or "elige tu cara" in t
            or "Choose your side" in t
            or "choose your side" in t), t
    assert parse_starter(t) is None, t
    return parse_size(emu), t

def coin_result(emu, pick=1):
    """Elige cara (1=sol, 2=X) tocando su moneda chiquita,
    espera el barajeo y devuelve quien empieza (1/2), la
    cara que salio y el tamano. Si aciertas tu cara
    empiezas tu/J1; si no, el rival/la IA. El resultado
    NO avanza solo: sigue en la pantalla de moneda."""
    coin_choosing(emu)
    emu.tap(*COIN_PICK[pick])
    emu.wait(1400)  # barajeo 8x120 ms -> resultado
    t = texts(emu)
    starter, face = parse_starter(t), parse_face(t)
    assert starter in (1, 2) and face in (1, 2), t
    assert starter == (1 if face == pick else 2), (pick, face, starter, t)
    assert ("Toca para continuar" in t
            or "Tap to continue" in t), t
    return starter, face, parse_size(emu), t

def pass_coin(emu, pick=1):
    """Elige cara, tira la moneda y continua con otro toque;
    si empieza la IA, espera su primera jugada."""
    starter, _face, (cols, rows), _ = coin_result(emu, pick)
    emu.tap(240, 620)  # Toca para continuar
    emu.wait(30000)
    return starter, cols, rows

def restart_until(emu, want):
    """Reinicia (re-sortea tamano y moneda) hasta que empiece
    el jugador pedido; devuelve el tamano."""
    for i in range(40):
        emu.tap(*RESTART_BTN)
        starter, cols, rows = pass_coin(emu, pick=1 + i % 2)
        if starter == want:
            return cols, rows
    raise AssertionError(f"la moneda nunca dio starter={want}")

# Geometria del tablero (espejo de index.lua): caja 384x384 en
# y 205..589, casilla entera centrada. Los toques van al punto
# medio nominal; con jitter el segmento se mueve <=18% del paso y
# nearest_edge sigue eligiendo la arista correcta.
def edge_xy(cols, rows, kind, r, c):
    cs = min(384 // cols, 384 // rows)
    x0 = (480 - cols * cs) // 2
    y0 = 205 + (384 - rows * cs) // 2
    if kind == "h":
        return (int(x0 + (c - 0.5) * cs), int(y0 + (r - 1) * cs))
    return (int(x0 + (c - 1) * cs), int(y0 + (r - 0.5) * cs))

def tap_edge(emu, cols, rows, kind, r, c):
    emu.tap(*edge_xy(cols, rows, kind, r, c))

def play_all(emu, cols, rows):
    for r in range(1, rows + 2):
        for c in range(1, cols + 1):
            tap_edge(emu, cols, rows, "h", r, c)
    for r in range(1, rows + 1):
        for c in range(1, cols + 2):
            tap_edge(emu, cols, rows, "v", r, c)

# ---------- Menu: nombres, dos toques, idioma ----------
emu = Emu(APP, fresh=True, random_seed=7)
t = texts(emu)
check("Dots and Boxes" in t and "Loose Leaf" in t
      and "Notebook" in t and "Full Sheet" in t,
      "locale en: modos con nombre en ingles")
emu.save_shot(SHOTS / "01-menu-size-en.png")
emu.tap(*ES_PILL)
t = texts(emu)
check("Hoja suelta" in t and "Cuaderno" in t and "Pliego" in t,
      "selector ES: Hoja suelta/Cuaderno/Pliego")
check("Toca una hoja para ver qué hace" in t, "descripcion por defecto")
check("Cuadrícula: irregular" in t, "toggle irregular por defecto")
# Primer toque: describe, no avanza
emu.tap(*SLOT[1])
t = texts(emu)
check("3×5, 5×5, 5×7 o 7×5 al azar" in t
      and "Tócala otra vez para confirmar" in t
      and "2 jugadores" not in t,
      "primer toque Hoja suelta: descripcion, sin avanzar")
emu.save_shot(SHOTS / "02-menu-size-es.png")
# Tocar otra opcion cambia la descripcion, sigue sin avanzar
emu.tap(*SLOT[2])
t = texts(emu)
check("7×7, 7×9 o 9×7 al azar" in t and "2 jugadores" not in t,
      "primer toque Cuaderno: cambia descripcion")
emu.tap(*TOGGLE)
check("Cuadrícula: recta" in texts(emu), "toggle a recta")
emu.tap(*TOGGLE)
check("Cuadrícula: irregular" in texts(emu), "toggle de vuelta")
# Segundo toque en la misma: confirma y avanza
emu.tap(*SLOT[2])
check("2 jugadores (PvP)" in texts(emu), "segundo toque: capa modo")
emu.save_shot(SHOTS / "03-menu-mode-es.png")
emu.tap(*TWO[2])  # primer toque PvC
t = texts(emu)
check("Contra la mini IA; eres el Jugador 1" in t
      and "Dificultad de la IA" not in t,
      "primer toque PvC: descripcion, sin avanzar")
emu.tap(*TWO[2])  # confirma PvC
t = texts(emu)
check("Dificultad de la IA" in t and "Fácil" in t
      and "Difícil" in t and "Tutorial" not in t,
      "capa dificultad: solo Facil/Dificil, sin Tutorial")
emu.save_shot(SHOTS / "04-menu-difficulty-es.png")
emu.tap(*TWO[1])  # primer toque Facil
check("Marca sugerencia" in texts(emu),
      "primer toque Facil: descripcion con sugerencia")
emu.tap(*BACK)
check("2 jugadores (PvP)" in texts(emu), "Volver dificultad->modo (1 toque)")
emu.key("back")
check("Hoja suelta" in texts(emu), "Back modo->tablero")
noerr(emu, "menus dos toques")

# ---------- PvP Cuaderno: tamano al azar impar, captura ----------
choose(emu, 2)          # Cuaderno
choose(emu, 1, TWO)     # PvP
# Tiro de moneda con eleccion: elige cara, barajea, espera toque
coin_choosing(emu)
emu.wait(2000)  # sin elegir no se tira sola
check("elige tu cara" in texts(emu),
      "moneda PvP: espera la eleccion de cara, no se tira sola")
emu.save_shot(SHOTS / "09-moneda-eleccion.png")
starter, face, (cols, rows), t = coin_result(emu, pick=1)
check("Salió" in t,
      f"moneda PvP: eligio sol, salio cara {face}, empieza J{starter}")
emu.save_shot(SHOTS / "09-moneda.png")
emu.wait(2000)  # el resultado no avanza solo
check("Toca para continuar" in texts(emu),
      "moneda: resultado espera toque, sin avance automatico")
emu.tap(240, 620)
check(f"TURNO: JUGADOR {starter}" in texts(emu),
      "moneda: al tocar continua y empieza quien salio")
check((cols, rows) in MODES[2] and (cols * rows) % 2 == 1,
      f"Cuaderno sorteo {cols}x{rows}: en rango, total impar")
# Ambas elecciones y ambos resultados via Reiniciar
seen_starters, seen_picks, seen_faces = {starter}, {1}, {face}
n = 0
while len(seen_starters) < 2 or len(seen_faces) < 2 or n < 2:
    n += 1
    pick = 1 + n % 2
    emu.tap(*RESTART_BTN)
    starter, face, (cols, rows), _t = coin_result(emu, pick)
    emu.tap(240, 620); emu.wait(30000)
    seen_starters.add(starter); seen_picks.add(pick)
    seen_faces.add(face)
check(seen_starters == {1, 2} and seen_picks == {1, 2}
      and seen_faces == {1, 2},
      "moneda PvP: ambas elecciones, caras y starters")
if starter != 1:
    cols, rows = restart_until(emu, 1)
check("TURNO: JUGADOR 1" in texts(emu), "PvP inicio turno J1")
emu.save_shot(SHOTS / "05-pvp-inicio.png")
tap_edge(emu, cols, rows, "h", 1, 1)
check("TURNO: JUGADOR 2" in texts(emu), "turno pasa a J2")
tap_edge(emu, cols, rows, "v", 1, 1)
tap_edge(emu, cols, rows, "v", 1, 2)
tap_edge(emu, cols, rows, "h", rows + 1, cols)  # J2 lejos
tap_edge(emu, cols, rows, "h", 2, 1)            # J1 cierra (1,1)
check("Jugador 1: 1" in texts(emu), "J1 captura cuadro: 1-0")
check("TURNO: JUGADOR 1" in texts(emu), "capturar repite turno")
emu.save_shot(SHOTS / "06-pvp-captura.png")
tap_edge(emu, cols, rows, "h", 2, 1)
check("ya está trazada" in texts(emu), "linea repetida avisa")
noerr(emu, "PvP captura")

# ---------- PvC Facil/Dificil (Hoja suelta) ----------
for diff, name in [(1, "Facil"), (2, "Dificil")]:
    emu.tap(*MENU_BTN)
    choose(emu, 1); choose(emu, 2, TWO); choose(emu, diff, TWO)
    starter, cols, rows = pass_coin(emu, pick=2)  # elige X
    check((cols, rows) in MODES[1] and (cols * rows) % 2 == 1,
          f"PvC {name} Hoja suelta {cols}x{rows} impar")
    check("TU TURNO" in texts(emu),
          f"PvC {name} inicio (moneda: starter {starter})")
    if diff == 1:
        # Forzar que empiece la IA: hace su primera jugada sola
        if starter != 2:
            cols, rows = restart_until(emu, 2)
        check("TU TURNO" in texts(emu)
              and "Toca una línea" in texts(emu),
              "moneda PvC: empieza la IA y ya jugo")
        cols, rows = restart_until(emu, 1)
        check("TU TURNO" in texts(emu), "moneda PvC: empiezas tu")
    elif starter != 1:
        cols, rows = restart_until(emu, 1)
    if diff == 1:
        check("Sugerencia" in texts(emu),
              "Facil arranca con hints activadas por defecto")
        emu.save_shot(SHOTS / "07-pvc-facil.png")
        emu.tap(*HINT_BTN)  # apaga hints
        check("Sugerencia" not in texts(emu),
              "boton ?: hints apagados")
        emu.save_shot(SHOTS / "07b-pvc-facil-sin-hints.png")
        emu.tap(*HINT_BTN)  # enciende de nuevo
        check("Sugerencia" in texts(emu),
              "boton ?: hints encendidos")
        emu.tap(*HINT_BTN)  # queda apagado para persistencia
    t0 = time.perf_counter()
    tap_edge(emu, cols, rows, "h", 1, 1)
    emu.wait(30000)
    dt = (time.perf_counter() - t0) * 1000
    check("TU TURNO" in texts(emu), f"PvC {name}: IA respondio")
    print(f"     tiempo pared intercambio {name}: {dt:.1f} ms")
    if diff == 2:
        emu.save_shot(SHOTS / "08-pvc-dificil.png")
    noerr(emu, f"PvC {name}")

# ---------- Reiniciar re-sortea dentro del modo, siempre impar ----------
seen = set()
for _ in range(14):
    emu.tap(*RESTART_BTN)
    _, c, r = pass_coin(emu)
    seen.add((c, r))
    assert (c, r) in MODES[1] and (c * r) % 2 == 1, (c, r)
check(len(seen) >= 2, f"Reiniciar re-sortea tamanos: {sorted(seen)}")
noerr(emu, "re-sorteo")

# ---------- Partida completa PvP Hoja suelta: sin empate ----------
emu.tap(*MENU_BTN)
choose(emu, 1); choose(emu, 1, TWO)
_, cols, rows = pass_coin(emu)
play_all(emu, cols, rows)
t = texts(emu)
check("GANA EL JUGADOR" in t and "EMPATE" not in t,
      f"partida completa {cols}x{rows}: ganador, empate imposible")
emu.save_shot(SHOTS / "10-pvp-final.png")
noerr(emu, "partida completa")

# ---------- Flujo en ingles + persistencia ----------
emu.tap(*MENU_BTN)
emu.tap(*EN_PILL)
check("Loose Leaf" in texts(emu), "selector EN")
emu.tap(*SLOT[3])
check("9×9, 9×11, 11×9 or 11×11, random" in texts(emu)
      and "Tap it again to confirm" in texts(emu),
      "EN primer toque Full Sheet: descripcion")
emu.tap(*SLOT[1]); emu.tap(*SLOT[1])  # Loose Leaf confirmado
choose(emu, 2, TWO); choose(emu, 1, TWO)  # PvC Easy
check("Choose your side" in texts(emu),
      "EN coin toss espera la eleccion de cara")
cols, rows = parse_size(emu)
emu.save_shot(SHOTS / "09b-moneda-eleccion-en.png")
emu.tap(*COIN_PICK[2])  # elige X en ingles
emu.wait(1400)  # barajeo -> resultado en ingles
check("Coin toss" in texts(emu)
      and parse_starter(texts(emu)) in (1, 2)
      and parse_face(texts(emu)) in (1, 2),
      "EN coin toss dice que salio y quien empieza")
emu.save_shot(SHOTS / "09b-moneda-en.png")
emu.tap(240, 620); emu.wait(30000)  # continuar por toque
starter = parse_starter(texts(emu)) or 1
check("YOUR TURN" in texts(emu), "EN PvC inicio tras moneda")
if starter != 1:
    cols, rows = restart_until(emu, 1)
tap_edge(emu, cols, rows, "h", 1, 1)
emu.wait(30000)
check("YOUR TURN" in texts(emu), "EN PvC: IA respondio")
emu.save_shot(SHOTS / "11-pvc-en.png")
noerr(emu, "EN PvC")
emu2 = Emu(APP, state_dir=str(emu.state_dir))
check("Loose Leaf" in texts(emu2), "idioma EN persistido")
choose(emu2, 1); choose(emu2, 2, TWO); choose(emu2, 1, TWO)
pass_coin(emu2)
check("YOUR TURN" in texts(emu2) and "Hint" not in texts(emu2),
      "hints apagados persistidos entre sesiones")
emu2.tap(*HINT_BTN)
check("Hint" in texts(emu2), "hints re-encendidos en EN")
noerr(emu2, "persistencia")

# ---------- Pliego hasta 11x11: frame <600 primitivas ----------
emu3 = Emu(APP, fresh=True, random_seed=11)
emu3.tap(*ES_PILL)
choose(emu3, 3); choose(emu3, 1, TWO)  # Pliego PvP
seen = set()
for _ in range(60):
    _, c, r = pass_coin(emu3)
    seen.add((c, r))
    assert (c, r) in MODES[3] and (c * r) % 2 == 1, (c, r)
    if (c, r) == (11, 11):
        break
    emu3.tap(*RESTART_BTN)
check((11, 11) in seen, f"Pliego sortea hasta 11x11: {sorted(seen)}")
print(f"     primitivas 11x11 inicio: {emu3.frame_commands}")
check(emu3.frame_commands < 600, "11x11 inicio < 600 primitivas")
play_all(emu3, 11, 11)
t = texts(emu3)
check("GANA EL JUGADOR" in t and "EMPATE" not in t,
      "11x11 completo: ganador, sin empate")
check("Jugador 1: " in t and "Menu" in t and "Salir" in t,
      "11x11 completo: marcador y botones dibujados")
print(f"     primitivas 11x11 final: {emu3.frame_commands}")
check(emu3.frame_commands < 600, "11x11 final < 600 primitivas")
emu3.save_shot(SHOTS / "12-final-11x11.png")
noerr(emu3, "final 11x11")

# ---------- Aperturas en frio: la moneda no siempre sol ----------
# Bug v0.3.4 en hardware: sin sembrar, math.random repetia la
# secuencia al abrir y la moneda siempre caia sol. Cada Emu
# nuevo es una apertura en frio (estado fresco, sin
# random_seed): mismos toques, la cara debe variar.
faces_cold = []
for _ in range(12):
    e = Emu(APP, fresh=True)
    e.tap(*ES_PILL)
    choose(e, 2); choose(e, 1, TWO)  # Cuaderno PvP
    _st, face, _sz, _t = coin_result(e, pick=1)
    faces_cold.append(face)
    noerr(e, "apertura en frio")
check(set(faces_cold) == {1, 2},
      f"12 aperturas en frio: caras mezcladas {faces_cold}")
# Bug v0.3.5 en hardware: siempre salia la cara elegida (la
# semilla se correlacionaba con la posicion del toque). El
# resultado ya no depende de la eleccion: eligiendo X en frio
# tambien debe variar y no ganar siempre.
faces_cold_x = []
for _ in range(12):
    e = Emu(APP, fresh=True)
    e.tap(*ES_PILL)
    choose(e, 2); choose(e, 1, TWO)  # Cuaderno PvP
    _st, face, _sz, _t = coin_result(e, pick=2)
    faces_cold_x.append(face)
    noerr(e, "apertura en frio eligiendo X")
check(set(faces_cold_x) == {1, 2},
      f"12 aperturas en frio eligiendo X: caras mezcladas {faces_cold_x}")

print()
if fails:
    print(f"{len(fails)} FALLOS:")
    [print(" -", f) for f in fails]
    sys.exit(1)
print("TODAS LAS PRUEBAS PASARON")
