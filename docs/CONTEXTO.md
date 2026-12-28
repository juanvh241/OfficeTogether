# Office Together — Contexto del proyecto

> Documento maestro para retomar el trabajo sin perder contexto (por ejemplo, tras comprimir una
> conversación). Leelo primero. El historial cronológico está en `CHANGELOG.md`, las ideas futuras en
> `PENDIENTES.md` y cómo volver atrás en `BACKUPS.md`.

## 1. Qué es

**Office Together** (antes "Better Together") es un arcade cooperativo 2D para **dos jugadores en el mismo
teclado**, hecho para una game jam de 48 horas. Vista cenital, estética **Flash de los 2000** (contornos
gruesos, colores planos, sombras duras, objetos de oficina).

- **Motor:** Godot **4.7.2**, renderer **GL Compatibility**, resolución base **1280×720** (`canvas_items`, aspecto `keep`).
- **Equipo:** Ham Austin (Producción y Game design), Juan Martin Vianco (Arte y sonido), Lautaro Perez (Producción y Game design). Producción: todo el equipo.
- **Ruta del proyecto:** `C:\Users\juans\OneDrive\Desktop\JAM-GODOT-BP`
- **Godot (consola):** `C:\Users\juans\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- **Idioma de trabajo con el equipo:** español rioplatense (voseo). Los textos del juego están en ES, EN y PT-BR.

## 2. Cómo se juega

Dos oficinistas (J1 y J2) mantienen una oficina funcionando. Las máquinas se rompen y, rotas, lanzan papeles
al piso. Los empleados salen de su puesto, caminan por los pasillos hasta una máquina y vuelven. Si encuentran
una máquina rota, una mancha en el camino o un jugador bloqueándoles el paso, **se enojan**. Cada enojo baja
la **barra de paciencia compartida** (10 % por enojo en infinito; 10 enojos = derrota). Sin enojos durante 10 s
la barra se recupera (1,5 %/s). Con 0 se pierde.

- **Reparar** detiene el origen (la máquina deja de lanzar papeles) pero **no** limpia lo ya caído. **Limpiar** quita la suciedad.
- Cada tarea es un **minijuego corto** que se dibuja sobre la cabeza del jugador (los paneles de los dos se separan solos). Mientras uno trabaja el otro puede moverse. Si un jugador usa un objeto, el otro queda bloqueado ("Ocupado"). Fallar da 1 s de cooldown y reinicia la tarea. Cancelar con la tecla de cancelar.
- Minijuegos: **Reparar** (a) tocar en la zona verde 3 veces, (b) **estilo Stardew**: mantener apretada la tecla para subir el punto y soltarla para que caiga; la **franja verde (30 % de la barra) se mueve sin parar a 0,36 barras/s y arranca lejos del punto** (hay que seguirla); una barra de progreso (arranca al 30 %) sube en la franja y baja afuera; tocar los bordes no hace perder, solo se pierde si la barra llega a 0. **Limpiar** (a) secuencia de 4 flechas, (b) fregar alternando izquierda/derecha 8 veces, (c) **esponja**: moverla y frotar 3 manchas marrones. Reparar tiene además (c) **cables**: unir cada uno con el enchufe de su color. La variante se elige al azar.
- Una máquina recién reparada no se rompe durante 4 s (baja a 2,5 s con el tiempo) y tampoco se rompe mientras un empleado la tiene reservada.

### Controles (teclado)
| | Mover | Interactuar | Cancelar |
|---|---|---|---|
| J1 | WASD | E | Q |
| J2 | Flechas | Enter | Retroceso |

**Mandos (v0.12):** el mando 0 maneja al J1 y el mando 1 al J2 (cruceta o stick izquierdo para moverse, **A** interactúa, **B** cancela); `Start` pausa en cualquier mando. En los menús, cualquier mando: cruceta/stick mueve el foco, A acepta, B vuelve. Los carteles del jugador muestran A / B mientras usa mando (y la tecla cuando vuelve al teclado) y la barra de abajo muestra los controles de mando si hay mandos conectados. Los eventos se agregan por código en `Game._setup_inputs()` (no están en `project.godot`). Con un solo mando solo se maneja el J1: el J2 sigue con el teclado.
Pausa: `Esc`, `P` o `Start` del mando. Menús: flechas + Enter, `Esc` vuelve atrás.

## 3. Modos

### Modo infinito
Sin final; la dificultad crece sola con el tiempo (ver §6). Guarda un récord de tiempo.
Pantalla final con tiempo sobrevivido, récord y **resultados individuales por jugador** (arreglos, limpiezas, errores y títulos "Manos de oro / Rey de la escoba / El más torpe").

### 1 contra 1 (pantalla dividida)
Escena `versus.tscn` (`Versus`): dos `Office` con `solo_id` 1 y 2, cada una en su `SubViewport` (mundo físico y cámara propios). La paciencia de cada lado está en `Game.side_patience`; pierde el primero que llega a 0 (`Game.duel_finished`). Eventos, reloj, HUD (`VersusHud`), pausa y resultados son de `Versus`. Balance: `resources/tuning_versus.tres`.

### Sabotaje
El infinito en una oficina compartida, pero compitiendo por puntos (arreglos + limpiezas). Cada `sabotage_tasks` tareas se gana una trampa (`Sabotage`), que se tira con la tecla de cancelar estando libre. Con la paciencia en 0 gana quien tiene más puntos. No guarda récord.

### Modo niveles
Se gana **llenando el medidor de productividad** con la paciencia en pie, antes del tiempo máximo del nivel (`duration × time_limit_factor`, 1,6 por defecto; `duration` es lo que tardaría un equipo perfecto). La productividad sube a `100/duration` por segundo con la oficina sana, se frena por cada problema (máquina rota o mancha) que lleva más de `goal_grace` (8 s) sin atender y retrocede despacio si hay varios. Si se acaba el tiempo sin llenarla se pierde ("¡Se acabó el tiempo!"). Estrellas: por la paciencia restante, como antes. **Estrellas** según la paciencia que queda (≥80 % = 3, ≥50 % = 2, si no 1). **Desbloqueo lineal**: ganar un nivel abre el siguiente. El progreso (estrellas) se guarda.

| Nivel | Nombre | Duración | Máquinas (existen solo estas) | Oficinistas (inicio/máx) | Averías simultáneas | Eventos |
|---|---|---|---|---|---|---|
| 1 | Primer día | 1:30 | dispenser (arriba-izquierda) + impresora (centro abajo) | 1 / 2 | 1 | ninguno, con pistas |
| 2 | Se llena de gente | 2:00 | impresora (centro arriba), expendedora (abajo-izquierda), dispenser (abajo-derecha) | 2 / 3 | 2 | ninguno |
| 3 | Hora pico | 2:30 | impresora (centro arriba), expendedora (arriba-derecha), dispenser (abajo-izquierda), cafetera (centro abajo) | 3 / 4 | 3 | suelo resbaladizo (primero a los 55 s) |

Cada nivel solo tiene las máquinas que necesita, repartidas por el mapa (`LevelData.machine_ids` = tipos y `machine_slots` = lugares, ver §4): ya no hay máquinas "bloqueadas" (el estado `active` sigue existiendo pero siempre es verdadero).
Cada nivel es un archivo editable en `resources/levels/level_NN.tres` (clase `LevelData`). El juego detecta niveles nuevos solo (`level_04.tres`, …) pero hay que agregar su nombre/pistas en `scripts/autoload/lang.gd`.
> ⚠️ `scripts/dev/make_levels.gd` **regenera** los 3 niveles y pisa cualquier edición hecha en los `.tres`.

## 4. El mapa (modo único de mapa por ahora)

Área jugable `AREA = Rect2(16, 64, 1248, 630)`. Los **pasillos** son una grilla: líneas verticales en x = 250, 500, 750, 1030 y horizontales en y = 190, 320, 445, 570 (ancho 46). Los jugadores caminan **libres** por todo el mapa; los pasillos son las rutas de los empleados.

- **6 lugares para máquinas** (`Office.MACHINE_SLOTS`): 0 arriba-izq. (110,190), 1 arriba-der. (1170,190), 2 abajo-izq. (110,570), 3 abajo-der. (1170,570), 4 **centro arriba** (625,135, se usa desde el pasillo en (625,190)) y 5 **centro abajo** (625,628, se usa desde (625,570)). Los tipos (`Office.MACHINE_TYPES`): impresora → hojas, expendedora → papas fritas, cafetera → café, dispenser → agua; cada máquina deja su propia suciedad. La expendedora y el dispenser son altos y van solo en las esquinas. **Modo infinito: las 6** (impresora, expendedora, cafetera, dispenser en las esquinas + **servidor** arriba al centro, que se arregla entre los dos, e impresora abajo al centro). En 1 contra 1 y sabotaje hay una cafetera en vez del servidor (`DUEL_LAYOUT`). **Niveles: solo las necesarias**, con su lugar elegido para obligar a cruzar el mapa. El `Director` reparte las averías según zona (izquierda / centro / derecha) y distancia a los jugadores libres.
- **4 puestos** de empleado **juntos en el bloque del centro** (en dos filas de dos, escritorios de 84×32 en (579,361), (671,361), (579,405), (671,405)). Los de la fila de arriba trabajan de pie en el pasillo y=320 y los de abajo en el y=445, pegados a su mesa. Así la máquina más cercana a cualquier puesto queda a unos 330 px de ruta (4,4 s) y las de las esquinas a 600 px o más.
- **Suciedad en muchos lugares, SOLO sobre las rutas de los empleados** (ya no hay 5 puntos fijos): cada papel elige un lugar nuevo entre ~120 candidatos repartidos a lo largo de todos los tramos que caminan los empleados (el grafo de pasillos, con sus cruces). Nunca cae en la alfombra, ni fuera de las rutas, ni pegado a una máquina o a su punto de uso; deja al menos 70 px entre manchas. Máximo 7 manchas a la vez (`max_mess_total`). Los 5 puntos del boceto original eran solo un ejemplo.
- Los jugadores arrancan a los lados del grupo de escritorios, dentro de los bloques vecinos (fuera de los pasillos, para no trabar a los empleados): J1 (450,383), J2 (800,383).
- Capas de física 2D: 1 = jugadores, 2 = mundo (paredes, máquinas, escritorios), 3 = empleados. Los empleados **colisionan con jugadores** (los jugadores los bloquean); los jugadores no colisionan con empleados.

## 5. Reglas de empleados y suciedad

- Cada empleado trabaja en su puesto un tiempo aleatorio, **sorprende** con una salida (el primer tramo solo sale uno a la vez), elige una máquina con pesos (rota pesa 2,5 contra 1) y camina por el grafo de pasillos con una **ruta distinta cada vez** (costos con ruido sobre `AStar2D`, ver `PathGraph`).
- **Máximo un enojo por viaje.** Enojos: llegar a una máquina rota; pasar a menos de 28 px de una mancha; esperar más de 4 s frenado por un jugador (si ya se enojó y lo frenan, atraviesa 1,5 s para no trabarse). Tras enojarse vuelve a su puesto. Cada empleado tiene **un color único** (nunca dos iguales ni parecidos a los jugadores o al rojo del enojo): mientras camina hacia una máquina muestra **una flecha de su color** apuntando a ella y la máquina se **enmarca con una mira del mismo color** (ya no hay cartelito con el nombre; solo aparece "¡Permiso!" si un jugador lo frena).
- Una máquina rota lanza un papel con **arco animado** (con una marca en el piso que muestra dónde va a caer) a un lugar nuevo entre el **40 % de candidatos más lejanos** de la máquina (así reparar y limpiar suelen quedar en lados distintos del mapa).
- **Contra el "cada uno en su mitad":** el director favorece romper máquinas lejos de los jugadores libres (`cross_bias`) y evita romper del mismo lado más de 2 veces seguidas (`side_streak_limit`).

## 6. Dificultad (modo infinito)

Todo vive en `resources/tuning.tres` (clase `GameTuning`, valores por defecto en `scripts/resources/game_tuning.gd`).

- **Director:** primera avería a los 8 s; intervalo entre averías 20 s → 8 s (≈ a los 3:20); máquinas rotas a la vez permitidas por fase: 1 (0–45 s), 2 (45–120 s), 3 (desde 120 s). Mínimo de problemas activos que sube cada 60 s hasta 3.
- **Empleados:** 2 al inicio, +1 cada 45 s hasta 4; velocidad 75; esperas de 7–14 s; el primer tramo (40 s) sale 1 a la vez, luego hasta 3 a la vez.
- **Descuido (todos los modos, v0.11):** cada máquina rota o mancha que lleva más de `neglect_delay` (20 s; en niveles 12–15 s según ficha) sin atender resta `neglect_drain_per_second` de paciencia por segundo (infinito 0,3; niveles 0,15 / 0,3 / 0,45; tope `neglect_drain_cap` 2/s) y, mientras haya algún problema activo, la paciencia se regenera solo a `regen_with_problems_scale` (35 %). Sin hacer nada el infinito pierde en ~1:30 (medido con `idle_sim`).
- **Ritmo creciente (solo infinito):** cada 60 s los empleados van +10 % más rápido (tope +100 %, minuto 10) y esperan −7 % menos (mínimo 40 %). **Rampa tardía** (v0.9.16, para que el juego no se estanque pasados los 6 min): máquinas rotas a la vez 3 → 4 (5:00) → 5 (8:00), averías hasta cada 6,5 s, manchas hasta ×0,55 de intervalo, enojos hasta ×1,6, eventos cada 45 → 25 s. Desde el escalón 6 el cartel rota entre la velocidad y qué otra cosa se endureció. Los niveles no la usan (`Game.ramp_active()`).
- **Modificadores (por tiempo, no por caos):** cuenta regresiva visible; primero a los 100 s; 45 s de recuperación entre uno y otro; el sorteo no repite el anterior.
  - *Suelo resbaladizo* (10 s): el movimiento tiene inercia.
  - *Movimiento invertido* (7 s): invierte **solo el movimiento** (caminar); las teclas de los minijuegos no cambian. (Antes se llamaba "controles invertidos"; la clave interna sigue siendo `mod.reversed`.)
  - *Sobrecarga de oficina* (10 s): averías y suciedad al doble de velocidad **ya desde el primer segundo** (acorta los temporizadores en curso: rompe una máquina enseguida y las rotas ensucian ya), permite una máquina rota más a la vez y +1 mancha por máquina; las máquinas sanas parpadean en naranja.
  - *Corte de luz* (10 s, `mod.blackout`): oscuridad (`Blackout`, con shader) salvo un círculo de `blackout_radius` alrededor de cada jugador.
- Calibración con bots (equipos de "bots" que juegan de verdad): pareja buena ≈ 5:45, normal ≈ 6:15, solo ≈ 3:15, floja ≈ 3:20 (ver §10; es estocástico, usarlo como tendencia).

## 7. Arquitectura

### Autoloads (orden en `project.godot`)
| Autoload | Archivo | Rol |
|---|---|---|
| `Lang` | `scripts/autoload/lang.gd` | Todos los textos en `es`/`en`/`pt`. `Lang.t("clave")`. Detecta idioma del sistema al primer arranque. |
| `Game` | `scripts/autoload/game.gd` | Estado global: paciencia compartida, tiempo, ajustes y guardado, cambio de escenas, **modo/nivel activo**, estrellas, victoria. Registra los inputs de teclado por código. |
| `Sfx` | `scripts/autoload/sfx.gd` | Efectos de sonido **sintetizados por código** (12 sonidos), `Sfx.play("id")`, y la **música de fondo** (`Sfx.play_music("menu"/"gameplay")`, pistas en `assets/audio/music/`, volúmenes en `Sfx.MUSIC`). |

### Gameplay (`scripts/gameplay/`)
| Archivo | Clase | Qué hace |
|---|---|---|
| `office.gd` | `Office` | Escena de juego: arma el nivel (paredes, grafo, máquinas, puestos, jugadores), director, modificadores, HUD, overlays, cámara con sacudida. Servicios: rutas, cupos de salida, lanzar papeles. |
| `player.gd` | `Player` | Movimiento con aceleración/fricción (afectado por resbaladizo e invertidos), detecta interactuables, estadísticas por jugador. |
| `interactable.gd` | `Interactable` | Base de lo que se repara/limpia (`occupant`, `reach`). |
| `machine.gd` | `Machine` | Máquina: estados OK/BROKEN, gracia, `active` (fuera de servicio en niveles), lanza papeles, dibujo por tipo. |
| `mess.gd` | `Mess` | Suciedad en el piso de 4 tipos (`paper`, `coffee`, `water`, `chips`) según la máquina que la lanzó; al limpiarse libera su lugar. |
| `employee.gd` | `Employee` | `CharacterBody2D`: trabaja, sale, elige máquina, sigue ruta, se enoja, vuelve. |
| `desk.gd` | `Desk` | Puesto de empleado (con colisión). |
| `director.gd` | `Director` | Averías por tiempo, empleados nuevos, sesgo para que los jugadores crucen el mapa. |
| `modifiers.gd` | `Modifiers` | Timer + modificadores temporales (pool configurable por nivel). |
| `path_graph.gd` | `PathGraph` | `AStar2D` con ruido para rutas variadas. |
| `minigame.gd` + `repair_minigame.gd`, `repair_hold_minigame.gd`, `clean_minigame.gd`, `clean_scrub_minigame.gd` | `Minigame`… | Minijuegos como tarjetas de papel; la base reubica los paneles para que no se pisen. |
| `thrown_paper.gd`, `fx_burst.gd`, `float_text.gd` | | Objeto en vuelo (hoja, salpicadura de café/agua o bolsa de papas) con marca de aterrizaje, partículas, texto flotante. |
| `hud.gd`, `hud_face.gd`, `hud_clock.gd` | `Hud`… | HUD estilo papel (carita de paciencia, reloj, nota de evento, sello de modificador, pistas de nivel, etiqueta de nivel, progreso). |
| `overlay.gd` | `Overlay` | Pausa y pantalla de resultados (infinito o nivel con estrellas); botones bloqueados 1,2 s al terminar (anti-Enter). |
| `game_draw.gd` | `GameDraw` | Utilidades de dibujo del estilo (contorno, sombra dura, burbujas, llave, escoba, caras). |

### UI (`scripts/ui/`) y recursos
- `ui_style.gd` (`UIStyle`): paleta, `Theme` global, fuentes, botones "sticker", paneles de papel, post-its, texturas generadas.
- `desk_background.gd`: escritorio animado del menú (la hoja grande de la derecha es el lugar de la ilustración final).
- `main_menu.gd`, `mode_select.gd`, `level_select.gd`, `settings_menu.gd`, `credits.gd`, `star_row.gd`.
- `ui_kit.gd` (`UIKit`): **legado, ya no se usa** (queda por compatibilidad; se puede borrar).
- `scripts/resources/game_tuning.gd` (`GameTuning`) y `level_data.gd` (`LevelData`).
- Fuentes: **Lilita One** (títulos/botones) y **Patrick Hand** (texto manuscrito), licencia OFL (en `assets/fonts/`).

### Flujo de escenas
`main_menu` → `mode_select` → (`infinito` → `game`) / (`level_select` → `game`). `settings` y `credits` salen del menú. Desde la partida: pausa → continuar / reiniciar / menú (`Game.back_scene()` devuelve a la selección de niveles si se estaba en un nivel).

### Cómo se aplica un nivel
`Game.play_level(i)` crea una **copia** del balance base (`base_tuning.duplicate()`), le pisa los valores con `LevelData.apply_to()` y la deja en `Game.tuning`; por eso Director, empleados, etc. no cambian: leen `Game.tuning`. Lo estructural (máquinas activas, pool de modificadores, pistas, victoria) lo leen `Office`, `Modifiers`, `Hud` y `Game` de `Game.level`. `Game.play_infinite()` vuelve al balance base. **Hay que llamarlos antes de cambiar a la escena de juego.**

## 8. Guardado
Archivo `user://settings.cfg`. Como el proyecto se renombró, se fijó `config/custom_user_dir_name="Better Together"` para **conservar el récord y los ajustes**:
`%APPDATA%\Godot\app_userdata\Better Together\settings.cfg`.
Secciones: `audio/volume`, `video/fullscreen`, `score/best_time` (infinito), `general/language`, `levels/stars_N` (estrellas por nivel, N desde 0).
Las pruebas automáticas ponen `Game.persist_enabled = false` para no pisarlo.

## 9. Estilo visual y convenciones de código

- Paleta (`UIStyle`): tinta `INK`, papel `PAPER`, verdes azulados de fondo, naranja/amarillo/verde/azul/rojo planos. Siempre **contorno de tinta grueso + sombra dura desplazada**. Nada de degradados suaves ni brillos.
- GDScript **tipado**, indentación con tabs, comentarios en español, `class_name` en cada clase reutilizable. Evitar `:=` cuando el valor es `Variant`.
- Textos de interfaz **siempre** vía `Lang.t()`; claves agrupadas (`menu.*`, `hud.*`, `hint.*`…). Cada clave debe tener `es`, `en` y `pt` (hay una prueba que lo verifica).
- Placeholders nativos de Godot (todavía no hay sprites ni audio real).

## 10. Pruebas y herramientas (todas en `scenes/dev/` + `scripts/dev/`, excluidas de la build)

Siempre importar antes: `Godot --headless --path <proyecto> --import --quit`.
Ejecutar una prueba: `Godot --headless --fixed-fps 60 --path <proyecto> res://scenes/dev/<escena>.tscn` (sale con código ≠ 0 si falla y imprime `RESULTADO: N fallas`).

| Escena | Qué prueba |
|---|---|
| `smoke_test` | Flujo completo: rutas, averías, minijuegos (4 variantes), bloqueo entre jugadores, gracia, estadísticas, idiomas, los 3 modificadores, ritmo creciente, derrota. |
| `look_test` | Mesas centradas y fuera de las rutas, colores únicos de empleados, flecha/mira hacia la máquina, un tipo de suciedad por máquina. |
| `anger_test` | 160 viajes con una mancha sobre la ruta: siempre un solo enojo, y tras enojarse el NPC vuelve a su puesto sin seguir hacia la máquina. |
| `layout_test` | Mapa: 6 máquinas en el infinito y las justas por nivel, mesas por cuadrante, nada pisado ni fuera de la sala, todo alcanzable por los pasillos, máquinas bien separadas. |
| `warning_test` | Aviso mínimo de avería: desde que se rompe una máquina hasta que llega el primer empleado pasa al menos `break_warning_time`. |
| `telegraph_test` | Pausa de aviso: el empleado se queda quieto con la flecha y el punto titilando y después camina. |
| `ramp_test` | Rampa tardía del infinito (velocidad, esperas, manchas, enojos, eventos, máquinas rotas a la vez, topes), niveles sin rampa y efecto inmediato de la sobrecarga. |
| `music_test` | Música de fondo: pistas en bucle, volúmenes, fundido cruzado y cambio menú ↔ partida. |
| `pad_test` | Mandos: cruceta y stick mueven a su jugador (mando 0 = J1, mando 1 = J2), A interactúa, B cancela, Start pausa, menús, teclado intacto, carteles A/B y ancho de la barra de controles. |
| `goal_test` | Descuido (desgaste y regeneración de la paciencia) y meta de los niveles (productividad, victoria, derrota por tiempo). |
| `modes_test` | Cables, esponja, servidor de a dos, corte de luz, sabotaje y 1 contra 1, con teclas al azar en los dos modos de duelo. |
| `idle_sim` | **Simulación de no tocar nada**: el infinito y los niveles tienen que perder (tarda ~5 min). |
| `entry_test` | Entrada de empleados desde fuera de la pantalla, enojo que dura hasta volver al escritorio y animaciones de reparar/limpiar. |
| `shot` (no es una prueba) | `SHOT_SCENE=res://... SHOT_OUT=ruta.png godot --path . res://scenes/dev/shot.tscn` saca una captura (necesita ventana). |
| `employee_test` | Enojos exactos (máquina rota, mancha en 32 combinaciones puesto×máquina, bloqueo por jugador), un enojo por viaje, cupos de salidas. |
| `ui_test` | Menús, modos, selección de niveles y bloqueo lineal, idiomas, pausa, reiniciar, resultados, sonidos. |
| `level_test` | Fichas de nivel, aplicación del balance, máquinas apagadas, victoria/derrota, estrellas, desbloqueo, nivel 3 con evento, sesgo del director y papeles lejanos. |
| `hold_test` | Minijuego "mantener en verde": el borde no hace perder, se pierde con la barra en 0, rebote suave, se puede ganar incluso con reflejos lentos. |
| `fuzz_test` | Teclas al azar de ambos jugadores y pausas, 3 partidas seguidas. |
| `balance_sim` / `level_sim` (variables de entorno `SIM_LEVEL`, `SIM_CONFIG`, `SIM_REPEATS`, `SIM_DEBUG`) | **Bots que juegan de verdad** para calibrar infinito y niveles (tardan varios minutos, resultados estocásticos). |
| `make_levels.gd` | Regenera `resources/levels/*.tres` (ver advertencia en §3). |

> Las pruebas son **escenas** (no `--script`) porque los scripts lanzados con `--script` no ven los autoloads.
> Para sacar capturas hay que correr una escena **con ventana** (no `--headless`) y guardar `get_viewport().get_texture().get_image()`; ver historial para el patrón (`shot.gd` temporal).

## 11. Exportación
`export_presets.cfg`: "Windows Desktop", x86_64, PCK embebido, excluye `scripts/dev/*` y `scenes/dev/*`, con ícono de impresora (`assets/icon/icon.ico` multitamaño; Godot 4.7 lo incrusta sin rcedit). Regenerar el ícono: `godot --headless --script tools/make_icon.gd` y `tools/make_ico.ps1`.
Comando: `Godot --headless --path <proyecto> --export-release "Windows Desktop" build/windows/OfficeTogether.exe`
Cada versión relevante se comprime en `build/OfficeTogether_windows_vX.Y.zip`. **No exportar una build salvo que el equipo lo pida.** (`build/` está en `.gitignore`.)

## 12. Trampas conocidas (leer antes de tocar)

1. **El editor de Godot abierto no ve autoloads/clases agregados desde afuera** → "Identifier not declared". Solución: *Proyecto → Recargar proyecto actual*. El editor además puede reescribir `project.godot` y recrear `scenes/main.tscn` (archivo sin uso, inofensivo).
2. `Engine.time_scale` alto + empleados: el umbral de llegada a cada punto crece con el paso del frame (`_follow`) para no oscilar; no volver a un umbral fijo.
3. `get_process_delta_time()` **ya viene escalado** por `time_scale`.
4. Al lanzar bots/pruebas, soltar las teclas (`Input.action_release`) entre corridas o quedan "pegadas".
5. Cualquier cosa que cambie `Game.tuning` debe hacerse **antes** de instanciar `Office` (Director, Modifiers y Hud leen el balance en `_ready`).
6. `Player.scale` se anima al completar tareas; no depender de su escala.
7. Los tests deben usar `persist_enabled = false`; si no, pisan el récord real.
8. En el 1 contra 1 hay **dos oficinas a la vez**: todo lo que recorra los grupos `machines`, `mess` o `interactable` tiene que filtrar por `office`. Los nodos dentro de un `SubViewport` no reciben `_input`: `Versus` se lo pasa a los jugadores.
9. El historial de cambios lo llevan los **backups numerados** (zip + git local, ver `BACKUPS.md`): hacer uno antes y otro después de cada cambio.

## 13. Decisiones de diseño tomadas con el equipo

- Cooperativo local de 2 jugadores, sin roles fijos: ambos reparan y limpian con los mismos minijuegos.
- La derrota depende de **una barra de paciencia compartida**, no de empleados individuales; recuperación tras 10 s sin enojos.
- Empleados con **puesto fijo** y salidas a máquinas al azar por pasillos; los jugadores los bloquean a propósito o sin querer.
- Dificultad **solo por tiempo** (nada de bucle caos→averías); curva creciente y "no agresiva" pero más rápida que la primera versión.
- Suciedad en **muchos lugares variables, siempre sobre las rutas de los empleados** (para que puedan topársela); los papeles vuelan en arco.
- Reparar y limpiar valen lo mismo y duran parecido.
- Gracia corta tras reparar (3–5 s) y protección mientras un empleado va a la máquina.
- Estética Flash 2000s; menús asimétricos con título y opciones a la izquierda y escritorio a la derecha.
- Modo infinito se mantiene; modo niveles con victoria por tiempo, desbloqueo lineal y 3 niveles en esta tanda.
- "Los jugadores se quedaban cada uno en su mitad": se resolvió con sesgo del director y papeles lejanos (no con reglas de teclado).
- Puntuación individual por jugador al final (arreglos, limpiezas, errores y títulos de broma).
- Créditos: solo los nombres del equipo (Austin Ham, Juan Martin Vianco, Lautaro Perez) (sin roles ni "producción: todo el equipo") y la sección **Música** con título, artista, fuente y licencia de cada canción (CC BY: obliga a dar ese crédito; si se cambian las canciones, actualizar `MUSIC` en `scripts/ui/credits.gd`): "Clone" (menú) y "Birds Of Feathers" (partida), de 1000 Handz, Free Music Archive, CC BY. Sin líneas de tipografías ni versión de Godot.

## 14. Estado actual
**Versión del menú: v0.10 (música de fondo; v0.9 + v0.9.16 sobrecarga efectiva y rampa tardía; ajustes v0.9.1 a v0.9.4 del minijuego, v0.9.5 renombra el modificador, v0.9.6 y v0.9.7 hacen variable la suciedad (solo sobre rutas), v0.9.8 mesas centradas / flechas de NPC / suciedad por máquina, v0.9.10 enojo persistente, entrada de NPC, animaciones, ícono de impresora y menú nuevo; v0.9.9 minijuego "mantener en verde" más sensible (gravity 1,8 / lift 4,4 / damping 1,0) y rutas de regreso de los NPC corregidas).** Última build exportada: `OfficeTogether_windows_v0.12.zip` (todo hasta v0.12, con mandos; el menú ya no muestra la versión). El progreso (récord, estrellas, ajustes) vive en `%APPDATA%Better Togethersettings.cfg`, no en la build. Todas las baterías de pruebas en verde al cierre de v0.9.
