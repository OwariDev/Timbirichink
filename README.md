# Timbiriche / Dots and Boxes

**v0.3.7** · InkApp (`.xtapp`) en Lua para la **Xteink X4 Pro** (firmware stock XTOS Licorice). El clásico Timbiriche en papel cuadriculado: cierra cuadros, captura y repite turno. PvP o contra la mini IA en 2 dificultades. Todo dibujado con código, con grises y tramas.

Classic Dots and Boxes on graph paper for the **Xteink X4 Pro** (stock XTOS Licorice), as a Lua InkApp (`.xtapp`): close boxes, capture and go again. PvP or against the mini AI in 2 difficulties. All drawn in code, with greys and hatching.

![Menú](publish/screenshots/es-1-menu.png) ![Partida](publish/screenshots/es-2-partida.png) ![Moneda](publish/screenshots/es-3-moneda.png)

## Características / Features

- **Tres modos con nombre** —Hoja suelta, Cuaderno y Pliego— con tamaño de cuadrícula al azar en cada partida y total impar: nunca hay empate. Recta o irregular, con los puntos desplazados al azar.
- **Menú en dos toques**: el primero describe cada opción, el segundo confirma.
- **Tiro de moneda**: elige tu cara (sol o X) tocando una de dos monedas para decidir quién empieza.
- **PvP o PvC** en Fácil (IA de verdad fácil, con sugerencias que se pueden apagar) y Difícil (captura cadenas y piensa sacrificios).
- Jugador 1 con líneas sólidas y trama de puntos; Jugador 2 con líneas dobles y trama cruzada.
- **Bilingüe ES/EN**: sigue el idioma del lector, con selector manual.

- **Three named modes** — Loose Leaf, Notebook and Full Sheet — with a random board size each game and odd totals, so games never end in a draw. Straight or irregular jittered grid.
- **Two-tap menu**: first tap describes, second confirms. **Coin toss**: pick sun or X on two small coins to decide who starts.
- **PvP or PvC** on Easy (truly easy AI, hints can be turned off) and Hard (takes chains, plans sacrifices).
- **Bilingual ES/EN**, following the reader's language with a manual selector.

## Instalación / Install

1. Descarga `timbiriche.xtapp` / Download `timbiriche.xtapp`.
2. Conecta el lector por USB y copia `timbiriche.xtapp` a la raíz de la microSD. / Connect the reader in USB mode and copy `timbiriche.xtapp` to the microSD root.
3. Expulsa, abre **All Files** con el filtro **All**, toca `timbiriche.xtapp` y confirma **Install**. / Eject, open **All Files** with the **All** filter, tap `timbiriche.xtapp` and confirm **Install**.
4. Ábrelo desde **≡ → Ink App**. / Open it from **≡ → Ink App**.

Las actualizaciones se instalan encima y conservan los ajustes; no desinstales primero. / Updates install over the app and keep its settings; do not uninstall first.

## Compilar desde el código / Build from source

La app es `app/manifest.json` + `app/index.lua` (+ `app/icon.png`). El código del juego es el Lua; los JSON son solo metadatos. Empaqueta con la herramienta comunitaria [xtpack](https://github.com/omer-faruq-xteink/touch-licorice-apps):

The app is `app/manifest.json` + `app/index.lua` (+ `app/icon.png`). The game code is the Lua; the JSON files are just metadata. Package it with the community [xtpack](https://github.com/omer-faruq-xteink/touch-licorice-apps) tool:

```
python3 xtpack.py app -o dist/timbiriche.xtapp
```

Pruebas en el emulador [inkemu](https://ermakov-oleg.github.io/inkemu/docs/): `python3 tools/test_app.py` (requiere inkemu instalado).

## Licencia / License

MIT

## Binarios pendientes / Pending binaries

El icono (`app/icon.png`, `publish/icon-512.png`), las capturas (`publish/screenshots/`) y el paquete compilado (`dist/timbiriche.xtapp`) todavía no están en este repo: se subirán en una segunda pasada. El código fuente completo está en `app/index.lua` y se puede empaquetar como se indica abajo.

The icon (`app/icon.png`, `publish/icon-512.png`), screenshots (`publish/screenshots/`) and compiled package (`dist/timbiriche.xtapp`) are not in this repo yet: they will be added in a second pass. The full source is in `app/index.lua` and can be packaged as shown below.
