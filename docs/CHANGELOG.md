# Changelog — Office Together

Registro cronológico de **todo** lo hecho. Las versiones corresponden a las builds/etiquetas que se
mostraron al equipo (el menú muestra la versión abajo a la derecha). Lo más nuevo va **arriba**.
Cada cambio nuevo tiene también un backup numerado (ver `BACKUPS.md` y `backups/INDEX.md`).

Formato de cada entrada: **qué se hizo → por qué/qué decidió el equipo → cómo se verificó → archivos clave**.

---

## Sin versión (rama local `local/modos-nuevos`) — 1 contra 1, Sabotaje, corte de luz y minijuegos nuevos
- **Estado: a prueba, sin subir a GitHub.** Lautaro lo había hecho en su PC y lo perdió al formatearla; se rehízo de cero a partir de su descripción. Lo que no estaba definido se decidió acá y está marcado como *(a validar)*.
- **Selector de modos:** cuatro tarjetas con ícono (`ModeIcon`): infinito (∞), niveles (escalera con bandera), 1 contra 1 (pantalla partida) y sabotaje (bomba).
- **1 contra 1:** pantalla dividida, cada jugador en su propia oficina con su paciencia; pierde el primero que se queda sin paciencia. La cámara sigue de costado al jugador y unas insignias en el borde avisan de lo roto o sucio fuera de vista. Los eventos son los mismos y a la vez para los dos. Balance propio en `resources/tuning_versus.tres` *(a validar)*.
- **Sabotaje:** el infinito de siempre en una sola oficina, compitiendo por puntos (arreglos + limpiezas). Cada 2 tareas se gana una trampa y se tira con la tecla de cancelar estando libre: banana (patina, 6 s), pegamento (lento, 5 s), mareo (movimiento invertido, 5 s) o abrochadora (quieto 2 s y pierde la tarea). Después de sufrir una hay 4 s de respiro. Al acabarse la paciencia compartida gana el que sumó más. No toca el récord *(reglas a validar)*.
- **Corte de luz** (`mod.blackout`): evento nuevo; todo oscuro salvo un círculo alrededor de cada jugador. Entra en el sorteo del infinito, del sabotaje y del 1 contra 1; los niveles no cambian.
- **Minijuegos:** limpiar con **esponja** (moverla y frotar 3 manchas marrones, 7 s) y reparar **cables** (unir cada cable con el enchufe de su color; errarle reinicia). Salen al azar junto con los anteriores, también en los niveles.
- **Servidor:** máquina nueva que se arregla **entre los dos**, apretando interactuar por turnos (10 veces en 8 s). Reemplaza a la cafetera del centro arriba en el infinito y tira cables sueltos. En 1 contra 1 y sabotaje sigue la cafetera, porque nadie puede contar con ayuda.
- **Arreglo de paso:** cerca del borde de arriba el panel del minijuego quedaba tapado por la barra superior; ahora pasa abajo desde y < 216.
- **Verificación:** `modes_test` nueva (cables, esponja, servidor, corte de luz, sabotaje, 1 contra 1 y teclas al azar en los dos modos de duelo), `ui_test`, `look_test`, `layout_test` y `smoke_test` adaptadas; las 17 baterías en 0 fallas. Capturas revisadas a 720p y en ventana grande. `balance_sim` en el infinito: promedios de 2:48 a 2:55, dentro de lo medido en v0.11 (2:36 a 3:56). **No se probó** con personas, con mandos físicos ni con `level_sim`; el balance de 1 contra 1 y sabotaje no está medido. No se exportó build.
- **Archivos nuevos:** `scripts/gameplay/{versus,versus_hud,sabotage,blackout,offscreen_marks,clean_sponge_minigame,repair_cables_minigame,repair_coop_minigame}.gd`, `scripts/ui/mode_icon.gd`, `assets/shaders/blackout.gdshader`, `scenes/versus.tscn`, `resources/tuning_versus.tres`, `modes_test`.

---

## v0.12 — Soporte de mandos
- **Pedido del equipo:** que los jugadores se puedan mover con la cruceta o el stick izquierdo del mando y que la interacción sea con la A.
- **Qué cambió:** `Game._bind_pad()` agrega a las acciones de cada jugador los eventos del mando: **cruceta o stick izquierdo** (zona muerta 0,2) para moverse, **A** interactuar y **B** cancelar. **Mando 0 = J1 y mando 1 = J2** (el teclado de cada uno sigue funcionando igual y se puede mezclar). **Start** pausa desde cualquier mando. En los menús, cualquier mando: cruceta/stick mueve el foco, A acepta y B vuelve (se agregaron A/B a `ui_accept`/`ui_cancel` por si el motor no los trae). Los minijuegos, que ya leían las acciones, funcionan con mando sin cambios. `Player.uses_pad`: mientras un jugador usa mando sus carteles dicen "[A] Reparar / [B] cancelar" y al volver al teclado vuelven a mostrar la tecla. La barra de controles de abajo se arma según haya mandos (`hud.hint_j1_kb/_pad`, `hud.hint_j2_kb/_pad`, `hud.hint_pause`, 3 idiomas; entra en 846 px aun con dos mandos) y se actualiza al conectar o desconectar uno.
- **Verificación:** `pad_test` nuevo (simula eventos de mando: cruceta, stick, zona muerta, A, B, Start, separación mando 0/mando 1, teclado intacto, jugador que camina con el stick, carteles A/B, menús y ancho de la barra), `ui_test`, `smoke_test`, `level_test`, `employee_test`, `entry_test` y `fuzz_test` en 0 fallas. **No se probó con un mando físico** (no hay uno conectado a esta sesión): conviene probar con Xbox y con uno genérico/PlayStation en la PC del equipo.
- **Build:** `build/OfficeTogether_windows_v0.12.zip` exportada con esto (el exe arranca sin errores; no se probó con un mando físico).
- **Limitaciones:** con un solo mando solo se maneja el J1 (el J2 queda en el teclado); no hay remapeo de botones. El mando se asigna por número de conexión: si lo desconectan y lo vuelven a conectar puede cambiar de número. No se exportó build.
- **Archivos:** `scripts/autoload/{game,lang}.gd`, `scripts/gameplay/{player,hud}.gd`, `scripts/dev/pad_test.gd`, `scenes/dev/pad_test.tscn`, `README.md`, `docs/CONTEXTO.md`, `docs/PENDIENTES.md`.

---

## v0.11.3 — Sin estrellas en la tarjeta de niveles, sin versión en el menú y build
- **Consulta del equipo — ¿el récord queda en la build?** **No.** El récord, las estrellas, el volumen y el idioma se guardan en un archivo del jugador (`user://settings.cfg`, en Windows `%APPDATA%\Better Together\settings.cfg`), nunca dentro del `.exe`/`.pck` (`Game.save_settings()`). Cada persona que descarga la build empieza sin récord. Al equipo le apareció su récord porque descargó la build en la misma PC donde ya venía jugando desde el editor: las dos versiones usan la misma carpeta de guardado (`config/custom_user_dir_name="Better Together"`, nombre viejo del proyecto; se dejó así para no perder el progreso del equipo). Para ver el juego "como un jugador nuevo": borrar esa carpeta (o su `settings.cfg`).
- **Pedidos:** (1) sacar de la tarjeta del modo niveles el contador de estrellas ("0 / 9 ★"); (2) sacar el texto de versión del menú principal; (3) buildear.
- **Qué cambió:** `mode_select.gd` ya no muestra el progreso de estrellas en la tarjeta de niveles (la del modo infinito conserva el récord); `main_menu.gd` ya no dibuja la versión.
- **Build:** `build/OfficeTogether_windows_v0.11.zip` (51,9 MB) con todo hasta ahora: descuido que desgasta y productividad en niveles, créditos con licencias de la música ("Austin Ham"), tarjetas de tutorial en las esquinas, selector de niveles limpio, música, escritorios al centro, 6 máquinas, aviso visual, etc. Como el menú ya no muestra la versión, el número de versión queda solo en el nombre del zip y en este historial.
- **Verificación:** capturas del menú y del selector de modos revisadas; `ui`, `smoke`, `level`, `look` y `layout` en 0 fallas; el exe arranca 180 cuadros sin errores (no se jugó una partida con el exe).
- **Archivos:** `scripts/ui/{mode_select,main_menu}.gd`.

---

## v0.11.2 — Nombre en créditos, tarjetas de tutorial en esquinas y selector de niveles más limpio
- **Pedidos del equipo:** (1) en los créditos "Austin Ham" en vez de "Ham Austin"; (2) las tarjetas de pistas de los niveles tapaban el juego: ponerlas en la esquina de arriba donde no hay juego: **derecha** en los niveles 1 y 2 e **izquierda** en el 3; (3) sacar del selector de niveles el texto "Llenen la productividad (máx …)" que se salía de las tarjetas: que quede solo el número y el nombre.
- **Qué cambió:** `LevelData.hint_corner` (0 arriba-izquierda, 1 arriba-derecha; N1 y N2 = 1, N3 = 0; editable en cada `.tres` y en `make_levels.gd`), el HUD acomoda la tarjeta en esa esquina (y = 76) y la achica (480 px de ancho, texto 21). Se borró el texto de meta de las tarjetas del selector (y su clave `level.goal`); quedan número, nombre y estrellas.
- **Verificación:** capturas de los niveles 1 y 3 y del selector revisadas; `ui_test`, `level_test`, `smoke_test` y `goal_test` en 0 fallas. No se exportó build (la v0.10 exportada tiene los créditos y tarjetas anteriores).
- **Archivos:** `scripts/ui/{credits,level_select}.gd`, `scripts/gameplay/hud.gd`, `scripts/resources/level_data.gd`, `scripts/autoload/lang.gd`, `scripts/dev/make_levels.gd`, `resources/levels/*.tres`.

---

## v0.11.1 — Créditos: solo nombres y licencias de la música
- **Pedido del equipo:** sacar los roles y el texto "Producción: todo el equipo" (dejar solo los nombres) y agregar la atribución de las canciones, de licencia CC BY (título, artista, fuente y tipo de licencia).
- **Qué cambió:** `credits.gd` muestra solo los 3 nombres y una sección **Música** con "Clone" (menú) y "Birds Of Feathers" (partida), artista 1000 Handz, fuente Free Music Archive, licencia CC BY. Los textos nuevos (`credits.music`, `credits.source`, `credits.license`) están en los 3 idiomas; se borraron las claves de roles que ya no se usan.
- **Verificación:** captura de la pantalla revisada (entra completa en el memo, botón Volver incluido), `ui_test` y `smoke_test` en 0 fallas. No se exportó build: **las builds ya exportadas (v0.10) siguen con los créditos viejos**.
- **Archivos:** `scripts/ui/credits.gd`, `scripts/autoload/lang.gd`, `docs/CONTEXTO.md`.

---

## v0.11 — Que no jugar tenga consecuencias: descuido que desgasta y meta de productividad en los niveles
- **Problema que vio el equipo:** sin tocar nada, el infinito aguantaba más de 2 minutos y los niveles se podían pasar enteros porque ganar era solo "aguantar tiempo". Medido con la herramienta nueva `idle_sim`: infinito perdía a los 2:14–2:47, el nivel 1 ganaba 3/3 con 92 % de paciencia, el 2 ganaba 3/3 y solo el 3 perdía. Causa: el único castigo eran los enojos (que tienen un ritmo máximo por los viajes de los NPC), la paciencia se regeneraba sola (1,5/s) y una máquina rota 60 s costaba lo mismo que una rota 5 s.
- **A — Descuido (todos los modos):** cada máquina rota o mancha que lleva más de `neglect_delay` (20 s) sin atender resta paciencia por segundo (infinito 0,3; niveles 0,15 / 0,3 / 0,45; tope total 2/s) y, mientras haya algún problema activo, la paciencia se regenera solo a un 35 %. Nuevos: `GameTuning.neglect_*`, `regen_with_problems_scale`, `LevelData.neglect_drain`, `Mess.age`, `Game.problem_ages()`.
- **B — Meta de los niveles:** ya no se gana aguantando el tiempo, sino **llenando el medidor de productividad**. Sube a `100/duration` por segundo con la oficina sana, se frena un 60 % por cada problema que lleva más de `goal_grace` (8 s) sin atender y retrocede despacio (hasta −0,5×) si hay varios. Hay un **tiempo máximo** (`duration × time_limit_factor`, 1,6): si se acaba sin llenarla se pierde con pantalla propia ("¡Se acabó el tiempo!" + % de productividad). Las estrellas siguen saliendo de la paciencia. HUD: barra de productividad a lo ancho bajo la barra de paciencia (verde; roja si algo la frena), etiqueta "Productividad N %" y el reloj cuenta el tiempo máximo. Pista nueva en el nivel 1 y texto del selector de niveles ("Llenen la productividad (máx. M:SS)"), 3 idiomas.
- **Resultados medidos:** sin tocar nada (`idle_sim`, 3 corridas): infinito pierde a los 1:22–1:33; nivel 1 pierde por tiempo (2:24), nivel 2 a ~1:03, nivel 3 a ~0:50. Con bots (`level_sim`, 3 partidas por grupo): nivel 1 parejas 3/3 y un solo bot 1/3; nivel 2 parejas 2–3/3; nivel 3 parejas buenas/normales 1–2/3 y flojas 0/3 (el más duro). Infinito con bots (`balance_sim`, antes de aflojar el descuido de 15 s/0,35/25 % a 20 s/0,3/35 %): promedios 2:36–3:56; no se volvió a correr después de aflojarlo. Una primera corrida de `level_sim` dio resultados absurdos porque se ejecutó a la vez que otras pruebas: **correr las simulaciones solas**.
- **A mirar jugando:** si el nivel 3 queda muy duro (bajar `neglect_drain` o subir `time_limit_factor` en su `.tres`/`make_levels.gd`), si el infinito (con la rampa tardía) se siente justo entre 1 y 6 min, y si la barra de productividad se lee bien.
- **Verificación:** `goal_test` nuevo, `level_test` adaptado y regresión completa + `fuzz_test` en 0 fallas. `level_sim` ahora acepta `SIM_LEVEL`, `SIM_CONFIG`, `SIM_REPEATS` y `SIM_DEBUG`. No se exportó build.
- **Archivos:** `scripts/autoload/{game,lang}.gd`, `scripts/gameplay/{hud,overlay,office,mess}.gd`, `scripts/resources/{game_tuning,level_data}.gd`, `scripts/ui/level_select.gd`, `scripts/dev/{goal_test,idle_sim,level_sim,level_test,make_levels}.gd`, `scenes/dev/{goal_test,idle_sim}.tscn`, `resources/levels/*.tres`.

---

## v0.10 — Música de fondo y build
- **Pedido del equipo:** sumar las dos canciones de `assets/audio/music/` (`music menu.mp3` para los menús y `music gameplay.mp3` para la partida) con un volumen razonable, de fondo y tranquilas, y exportar.
- **Qué cambió:** `Sfx.play_music("menu" | "gameplay")` (autoload `Sfx`) reproduce la pista en bucle con **fundido cruzado de 1,2 s**. Volumen: menú −15 dB, partida −18 dB (por debajo de los efectos; el volumen general de Ajustes también la controla). `Game.goto_scene()` elige la pista: partida → `gameplay`, cualquier otra pantalla → `menu`; al abrir el juego arranca la del menú. La música sigue sonando en la pausa y en la pantalla de resultados. El número de versión del menú pasa a **v0.10**.
- **Verificación:** `music_test` nuevo (las pistas cargan y duran 232 s y 180 s, están en bucle, volúmenes, fundido, cambio al entrar y salir de la partida, no se reinicia al pedir la misma) y regresión completa + `fuzz_test` en 0 fallas. El exe exportado arranca sin errores (se lo dejó correr 180 cuadros). **No se escuchó el resultado ni se midió la sonoridad real de las pistas** (no hay `ffmpeg` en la máquina): los −15 / −18 dB son una estimación; si suenan fuerte o bajas, se cambian en `Sfx.MUSIC`.
- **Build:** `build/OfficeTogether_windows_v0.10.zip` (54,4 MB; las canciones suman ~16 MB) con todo hasta v0.9.16: sobrecarga efectiva, rampa tardía, escritorios al centro, aviso visual, aviso mínimo, mapa de 6 máquinas, animaciones, ícono de impresora y menú nuevo.
- **Archivos:** `scripts/autoload/{sfx,game}.gd`, `scripts/ui/main_menu.gd`, `scripts/dev/music_test.gd`, `scenes/dev/music_test.tscn`, `assets/audio/music/*`.

---

## v0.9.16 — Sobrecarga que se nota y rampa de dificultad tardía en el modo infinito
- **Contexto:** se exportó antes la build `OfficeTogether_windows_v0.9.zip` (estado v0.9.15, con el ícono de impresora ya incrustado: se generó un `.ico` multitamaño con `tools/make_icon.gd` + `tools/make_ico.ps1`). Después de esa build:
- **Pregunta del equipo 1 — "sobrecarga de oficina" no se notaba:** no estaba rota pero casi no actuaba: solo multiplicaba el intervalo de la *próxima* avería/mancha (los temporizadores en curso no cambiaban), el tope de máquinas rotas la frenaba y solo había un cartel. **Ahora:** al empezar rompe una máquina enseguida (acorta el temporizador del Director) y hace que las rotas ensucien ya (acorta su temporizador de manchas); permite **una máquina rota más a la vez** (`overload_extra_broken`), +1 problema mínimo y +1 mancha por máquina; las máquinas sanas **parpadean en naranja** mientras dura.
- **Pregunta 2 — el juego se estancaba pasados los ~6 min** (con 9 min sin perder): todo llegaba a su tope: velocidad en el minuto 6, esperas en el 5,7, intervalo de averías a los 3:20, máquinas rotas a la vez (3) a los 3:20. **Ahora la rampa sigue** (solo infinito, `Game.ramp_active()`; los niveles no la usan): velocidad hasta +100 % (minuto 10), esperas hasta ×0,4, máquinas rotas a la vez 3 → 4 (5:00) → 5 (8:00), intervalo mínimo de averías 6,5 s, manchas hasta ×0,55 de intervalo (`late_mess_*`), cada enojo cuesta hasta ×1,6 de paciencia (`late_anger_*`), eventos cada 45 s → 25 s (`late_modifier_*`). Desde el escalón 6 el cartel rota entre "los empleados se apuran" y qué otra cosa se endureció (`hud.late1..4`, 3 idiomas).
- **Calibración con bots (`balance_sim`, ahora hasta 12 min):** una primera versión (problemas mínimos 5 e intervalo mínimo 5 s) era demasiado dura (todos perdían entre 3:30 y 5:00); se aflojó (problemas mínimos 3, intervalo mínimo 6,5 s). Resultado: buenos 5:29, normales 6:45, solo 4:09, flojos 4:09; ninguna partida de bots llega a 12 min. Los jugadores humanos rinden mejor que estos bots (que no juegan los minijuegos con maña), así que la dificultad real tiene que sentirse jugando.
- **Verificación:** `ramp_test` nuevo (la rampa sigue subiendo después del minuto 6, topes, niveles sin rampa, sobrecarga con efecto inmediato) y regresión completa en 0 fallas.
- **A mirar jugando:** si el infinito se siente demasiado duro o justo entre los minutos 5 y 10; ajustar en `resources/tuning.tres` / `game_tuning.gd` (`phase5_start`, `max_broken_phase5/6`, `late_*`, `break_interval_min`).
- **Archivos:** `scripts/autoload/{game,lang}.gd`, `scripts/gameplay/{director,machine,modifiers,hud}.gd`, `scripts/resources/{game_tuning,level_data}.gd`, `scripts/dev/{ramp_test,balance_sim}.gd`, `scenes/dev/ramp_test.tscn`, `tools/{make_icon.gd,make_ico.ps1}`, `assets/icon/*`.

---

## v0.9.15 — Los 4 escritorios juntos en el centro
- **Pedido del equipo:** el aviso visual quedaba bien pero no resolvía que cada NPC tuviera dos máquinas casi al lado; probar juntar los 4 escritorios en el bloque del centro (rectángulo rojo de la captura), de modo que solo les queden cerca las máquinas del centro arriba y abajo, y para llegar a ellas tengan que dar una ruta razonable.
- **Qué cambió:** los 4 escritorios (84×32) van en dos filas de dos dentro del bloque del centro: (579,361), (671,361), (579,405), (671,405). Los de arriba trabajan de pie en el pasillo y=320 y los de abajo en el y=445, pegados a su mesa. Los jugadores arrancan al lado del grupo, dentro de los bloques vecinos: J1 (450,383), J2 (800,383) (en un primer intento estaban sobre los pasillos verticales y bloqueaban a los NPC: `employee_test` lo detectó). `Desk` dibuja el monitor más chico en mesas bajas.
- **Resultado en números:** la máquina más cercana a cualquier puesto ahora queda a ≥ 329 px de ruta (4,4 s; antes ≈ 130 px). Las de las esquinas, a 600 px o más. Con el aviso mínimo, el primer NPC tarda de 8,2 a 24,2 s en llegar a una máquina recién rota (antes 7–15 s).
- **Verificación:** `look_test` y `layout_test` reescritos para el grupo del centro (dentro del bloque, sin pisar pasillos, mesas del mismo tamaño, puestos pegados al pasillo, ruta mínima ≥ 280 px, jugadores no encerrados); regresión completa y `fuzz_test` en verde. Capturas revisadas.
- **A mirar jugando:** que los NPC de pie en el pasillo (y=320 / y=445) no estorben demasiado a los jugadores; que 24 s de espera máxima no sea demasiado para una máquina rota (se puede bajar `break_warning_time` / `trip_telegraph_time`); si hace falta, mover algo el grupo o achicarlo.
- **Archivos:** `scripts/gameplay/{office,desk}.gd`, `scripts/dev/{look_test,layout_test}.gd`, `docs/CONTEXTO.md`.

---

## v0.9.14 — Aviso visual antes de que el NPC salga: flecha y punto titilando
- **Pedido del equipo:** con el aviso mínimo se notaba poco cuando el NPC elegía una máquina cercana. En vez de la mira alrededor de la máquina: un **punto del color del NPC al lado del nombre de la máquina**, y que **antes de caminar** aparezcan la **flecha y el punto titilando unas pocas veces**, y recién pasados unos segundos el NPC salga.
- **Qué cambió:** estado nuevo `Employee.State.PREPARING` (valor 5): al elegir máquina el empleado se queda en su puesto `trip_telegraph_time` (2,4 s, en `GameTuning`) con la flecha hacia la máquina y el punto titilando (~4 destellos, `telegraph_visible()`), y después pasa a `GOING`, donde la flecha y el punto quedan fijos. `Machine.announced_employee()` dice quién viene (preparando o caminando) y dibuja el punto a la izquierda del nombre. La pausa cuenta dentro del aviso mínimo (`broken_age + pausa + viaje ≥ aviso`), así que el tiempo total que tiene el jugador no cambia: ahora lo ve venir.
- **Verificación:** `telegraph_test` nuevo (se queda quieto, titila, dura 2,4 s, luego camina y queda fijo) y regresión completa en 0 fallas (`warning_test`: 7,3–18,3 s de aviso). Captura revisada: flecha y punto verdes junto a "Impresora".
- **A mirar jugando:** si 2,4 s de pausa se siente largo o corto (`trip_telegraph_time`), si el punto se lee bien junto al nombre, y que el NPC parado con la flecha no se confunda con uno trabajando.
- **Archivos:** `scripts/gameplay/{employee,machine}.gd`, `scripts/resources/game_tuning.gd`, `scripts/dev/{telegraph_test,shot}.gd`, `scenes/dev/telegraph_test.tscn`.

---

## v0.9.13 — Aviso mínimo de avería: los NPC cercanos ya no llegan "al toque"
- **Problema que vio el equipo (con captura):** con las mesas por cuadrante, cada NPC tiene dos máquinas casi al lado; si se rompía una de esas, el NPC iba directo y llegaba en 2–3 s, sin darle tiempo al jugador de prepararse ni de arreglarla.
- **Decisión:** en vez de prohibir destinos o hacer rutas largas y raras, se garantiza un **aviso mínimo**. Un empleado solo puede elegir una máquina rota cuando `tiempo que lleva rota + tiempo de viaje ≥ aviso mínimo`. Un NPC cercano "se da cuenta" más tarde; uno lejano la elige enseguida porque igual tarda en llegar. Rutas y destinos no cambian.
- **Qué cambió:** `Machine.broken_age` (segundos rota), `Office.route_length()`, filtro en `Employee._pick_machine()`. Parámetro `break_warning_time` en `GameTuning` (infinito: 7 s) y `break_warning` en `LevelData` (niveles: N1 9 s, N2 7,5 s, N3 6 s; `make_levels.gd` y los `.tres` actualizados).
- **Verificación:** `warning_test` nuevo: rompe cada una de las 6 máquinas (2 veces) con los 4 empleados listos para salir y mide cuánto tarda en llegar el primero: de 7,3 a 14,9 s (aviso 7 s) y todas terminan siendo visitadas. Regresión completa en verde.
- **A mirar jugando:** que no se sienta que un NPC cercano "ignora" la máquina rota unos segundos; si hace falta, bajar el aviso en `tuning.tres` (`break_warning_time`) o en cada nivel. Un enojo por mancha en el camino puede seguir llegando antes (la mancha cae unos 4 s después de romperse la máquina).
- **Archivos:** `scripts/gameplay/{machine,employee,office}.gd`, `scripts/resources/{game_tuning,level_data}.gd`, `scripts/dev/{make_levels,warning_test}.gd`, `resources/levels/*.tres`, `scenes/dev/warning_test.tscn`.

---

## v0.9.12 — Mapa redistribuido: 6 máquinas en el infinito, lugares propios por nivel y mesas por cuadrante
- **Pedido del equipo:** que los jugadores se redistribuyan sin darse cuenta y no se queden esperando junto a la máquina más cercana: sumar 2 máquinas (centro arriba y centro abajo) en el infinito, y en los niveles tener solo las máquinas necesarias, repartidas para obligar a cruzar el mapa; se podían mover las mesas de los NPC y los tipos de las máquinas nuevas daban igual.
- **Qué cambió:**
  - **Infinito:** 6 máquinas (`Office.INFINITE_LAYOUT`): las 4 de las esquinas (mismo orden de siempre) + cafetera en el centro arriba (625,135, se usa desde el pasillo en 625,190) + impresora en el centro abajo (625,628). Las altas (expendedora, dispenser) solo van en esquinas.
  - **Niveles:** `LevelData.machine_ids` ahora son los *tipos* y el nuevo `machine_slots` los *lugares* (0 arriba-izq., 1 arriba-der., 2 abajo-izq., 3 abajo-der., 4 centro arriba, 5 centro abajo). Ya no existen máquinas "bloqueadas". N1: dispenser arriba-izq. + impresora centro abajo. N2: impresora centro arriba, expendedora abajo-izq., dispenser abajo-der. N3: impresora centro arriba, expendedora arriba-der., dispenser abajo-izq., cafetera centro abajo. `make_levels.gd` y los `.tres` actualizados.
  - **Mesas de los NPC:** una por cuadrante, (375,255), (890,255), (375,507.5), (890,507.5), todas 110×46; la columna central queda libre.
  - **Director:** las zonas ahora son izquierda / centro / derecha (`SIDE_LEFT_X` 420, `SIDE_RIGHT_X` 860) para no repetir zona; el sesgo por distancia a los jugadores no cambia (con ambos a la izquierda, 82 % de las averías cae en centro o derecha).
  - **Cartel de pistas** movido al costado izquierdo (x 20, y 350, más angosto) para no tapar la máquina del centro abajo.
- **Verificación:** `layout_test` nuevo (0 fallas: 6 máquinas, justas por nivel, nada pisado ni fuera de la sala, todo alcanzable por los pasillos de mesa a máquina y de vuelta, máquinas separadas ≥ 490 px por nivel); adaptados `smoke_test` (6 máquinas), `look_test` (mesas por cuadrante) y `level_test` (máquinas por nivel, zonas del director); regresión completa en verde. Capturas del infinito y de los 3 niveles revisadas. `balance_sim` (12 partidas con bots, resultados muy variables): buenos 6:08, normales 4:49, solo 3:22, flojos 3:56 (antes ≈ 5:45 / 6:15 / 3:15 / 3:20), o sea balance en el mismo orden; los bots se teletransportan, así que **no miden cuánto caminan los jugadores**.
- **A mirar jugando:** si la máquina de abajo al centro queda muy pegada al borde, si los niveles se sienten más largos de recorrer, y si hay que ajustar la paciencia por la caminata extra.
- **Archivos:** `scripts/gameplay/{office,director,hud}.gd`, `scripts/resources/level_data.gd`, `scripts/dev/{make_levels,layout_test,level_test,look_test,smoke_test,shot}.gd`, `resources/levels/*.tres`, `scenes/dev/layout_test.tscn`.

---

## v0.9.11 — Sin marcos en las máquinas, cara de concentración y animaciones más pulidas
- **Pedidos del equipo:** sacar los marcos de color alrededor de las máquinas (se confundían con una avería); que los personajes pongan cara de concentración al reparar o limpiar; pulir las animaciones de reparar/limpiar (en el juego y en el menú).
- **Qué cambió:** se quitó la mira/enmarque de la máquina (queda la flecha de color del NPC, y `heading_employee()` sigue existiendo para ella). Cara nueva `mood 3` en `GameDraw.face()`: ojos más chicos y fijos en la tarea, cejas rectas, boca apretada. Mientras trabaja el jugador mira hacia la tarea, se inclina al barrer / vibra al reparar (`GameDraw.task_lean`) y le resbala una gotita de sudor (`GameDraw.sweat_drop`). El menú usa exactamente lo mismo.
- **Verificación:** entry, ui, look, smoke, employee, level, hold y anger en 0 fallas; captura del menú revisada.
- **Archivos:** `scripts/gameplay/{machine,game_draw,player}.gd`, `scripts/ui/menu_art.gd`.

---

## v0.9.10 — Enojo que dura hasta volver, entrada de los NPC, animaciones de los jugadores, ícono de impresora y menú nuevo
- **Pedidos del equipo:**
  1. Que el NPC que se enoja **se quede rojo** (enojado) hasta volver a su escritorio y recién ahí se calme, para que se entienda que sigue enojado mientras vuelve (y que por eso no se enoja de nuevo con otra mancha).
  2. Que al inicio de un nivel/partida los NPC **lleguen caminando desde fuera de la pantalla** hasta su escritorio.
  3. Animación del jugador al **limpiar** (escoba barriendo) y al **reparar** (llave inglesa).
  4. **Ícono de la build: una impresora.**
  5. **Menú rediseñado:** jugador 1 barriendo con la escoba, jugador 2 arreglando una impresora; se mantienen las hojas flotando.
- **Qué cambió:**
  - **Enojo:** `Employee.is_angry()` = recién enojado o (enojado este viaje y volviendo). Cuerpo rojo, cara enojada y humo sobre la cabeza todo el camino; al llegar a su puesto se calma con un golpecito de partículas celestes.
  - **Entrada:** estado nuevo `Employee.State.ENTERING` (valor 4, no cambia los anteriores). `Office.spawn_employee(entering)` lo pone fuera de la pantalla (izquierda o derecha según el lado del escritorio, a la altura del pasillo central), escalonado 0,9 s entre cada uno, y camina por las rutas hasta su escritorio sin chocar con los jugadores. El `Director` ya los crea con entrada; las pruebas que llaman `spawn_employee()` sin parámetro siguen apareciendo en el escritorio.
  - **Animaciones:** `GameDraw.sweeping()` (escoba que va de lado a lado, polvo y marcas en el piso) y `GameDraw.repairing()` (llave que gira con chispas); el jugador las usa mientras hace la tarea y pone cara contenta. La llave ahora acepta ángulo.
  - **Ícono:** `assets/icon/icon.svg` (impresora celeste con hoja, estilo del juego), `icon.png` y `icon.ico` (generados con `tools/make_icon.gd`). `project.godot` usa el SVG como ícono de ventana y el preset de exportación usa el `.ico` con `modify_resources=true`.
  - **Menú:** nueva clase `MenuArt` (`scripts/ui/menu_art.gd`) dibuja la escena; `DeskBackground.with_sheet=false` quita la hoja grande en el menú principal (los otros menús no cambian).
- **Verificación:** `entry_test` nuevo (entrada desde fuera, escalonada y con llegada exacta; enojo persistente durante todo el regreso y calma al llegar; animaciones de reparar y limpiar corriendo) y `scenes/dev/shot.tscn` para sacar capturas con ventana. Capturas del menú y del inicio de partida revisadas a ojo. smoke, level, employee, ui, look, hold, anger y fuzz en 0 fallas.
- **Retoque posterior:** se sacaron del menú el disquete, la taza y la engrapadora (ahora solo quedan los jugadores, la impresora y las hojas flotando) y se rediseñó la llave: ahora es una llave inglesa/francesa (mango largo con agujero, cabeza con boca abierta y tornillo regulador) agarrada por el mango, en el menú y en el juego.
- **No verificado:** que el exportador de Windows incruste el `.ico` (no se exportó build: hace falta confirmarlo en la próxima exportación; si el exe sale sin ícono, configurar rcedit en el editor).
- **Archivos:** `scripts/gameplay/{employee,office,director,player,game_draw}.gd`, `scripts/ui/{menu_art,desk_background,main_menu}.gd`, `assets/icon/*`, `project.godot`, `export_presets.cfg`, `tools/make_icon.gd`, `scripts/dev/{entry_test,shot}.gd`, `scenes/dev/{entry_test,shot}.tscn`.

---

## v0.9.9 — Minijuego "mantener en verde" más fácil de controlar y arreglo de rutas de regreso de los NPC
- **Pedido del equipo:** el punto del minijuego tipo pesca/Stardew tenía muy poca sensibilidad y costaba controlarlo; y probar a fondo dos situaciones que pasaban "a veces": (1) NPC que no se enojan al pasar por una hoja/suciedad, (2) NPC que se enojan al tocar una hoja pero, en vez de volver a su escritorio, siguen hacia la máquina.
- **Minijuego:** el punto reacciona más rápido (`repair_hold_gravity` 1,8; `repair_hold_lift` 4,4) y se agregó amortiguación (`repair_hold_damping` 1,0, nuevo en `GameTuning`) para que frene solo y no se pase de largo. Franja, velocidad de la franja y barra de progreso no cambian. Calibrado con simulación de jugadores con distintos reflejos.
- **Investigación de los NPC (nueva prueba `anger_test`, 160 viajes con una mancha puesta sobre la ruta):**
  - **(1) No se enojan:** no se pudo reproducir. 0 casos en 160 viajes; todo viaje con mancha en la ruta termina en exactamente un enojo. Sí hay casos que pueden parecerlo: un NPC que **ya se enojó en ese viaje** (un enojo por viaje) no se vuelve a enojar al volver, y el que vuelve a su escritorio no se enoja por manchas. Si se vuelve a ver, anotar posición y si ese NPC ya se había enojado.
  - **(2) Siguen hacia la máquina: reproducido y corregido.** Causa: `PathGraph.route` salía siempre hacia el nodo más cercano en línea recta, aunque estuviera "adelante" (hacia la máquina) o en diagonal fuera del pasillo; el regreso a veces avanzaba hasta 130 px hacia la máquina. Ahora se parte de las dos puntas del pasillo donde está parado el NPC y se elige el recorrido total más corto, se saltea el primer punto si queda atrás, y el regreso al escritorio va sin ruido de costos (camino directo). Resultado: de ~25 casos por corrida a 0.
- **Verificación:** `anger_test` 0 fallas en 4 corridas seguidas; smoke, level, employee, ui, look, hold y fuzz en 0 fallas. No se exportó build.
- **Archivos:** `scripts/gameplay/{path_graph,office,employee,repair_hold_minigame}.gd`, `scripts/resources/game_tuning.gd`, `scripts/dev/{anger_test,hold_test}.gd`, `scenes/dev/anger_test.tscn`.

---

## v0.9.8 — Mesas centradas, flecha y mira de color por NPC, suciedad propia por máquina y expendedora
- **Pedidos del equipo (con captura de referencia):**
  1. **Mesas de los NPC centradas** en los rectángulos rojos marcados (el medio de cada bloque entre pasillos), manteniendo su tamaño, para no interrumpir las rutas.
  2. En vez del cartelito con el nombre de la máquina, **una flecha del color del NPC** que apunta a la máquina a la que va, y **una mira/enmarque del mismo color** alrededor de esa máquina. **No puede haber 2 NPC del mismo color.**
  3. **Cada máquina con su propia suciedad:** impresora → hojas; cafetera → café/manchas de café; dispenser de agua → agua/manchas de agua; y la **fotocopiadora se cambia por una expendedora** que suelta **bolsas de papas fritas**.
- **Qué cambió:**
  - **Mesas:** arriba (625,255), izquierda (375,382.5), derecha (890,382.5), abajo (625,507.5). Mismo tamaño. El empleado trabaja al costado de su mesa, sin pisar ningún pasillo.
  - **Colores únicos:** `Office.claim_employee_color()` reparte entre 5 colores (menta, violeta, rosa, lima, arena) que no se parecen a los jugadores (azul/naranja) ni al rojo del enojo. El cuerpo del empleado, su flecha y la mira usan ese color.
  - **Flecha y mira:** `GameDraw.arrow()` y `GameDraw.reticle()`; la máquina usa `heading_employee()` para saber quién va hacia ella (solo mientras camina, no al usarla). El cartel "¡Permiso!" se mantiene cuando un jugador lo frena.
  - **Suciedad por máquina:** `Machine.mess_kind()` (`paper`, `chips`, `coffee`, `water`); `Mess.kind` dibuja cada tipo (hojas, bolsas fruncidas con papitas sueltas, charcos de café con un vasito, charcos de agua con brillo y gotas); el objeto en vuelo y el color de las salpicaduras también cambian. Se limpian con los mismos minijuegos.
  - **Expendedora** (clave `machine.vending`, "Expendedora" / "Vending machine" / "Máquina de venda") dibujada como gabinete alto con vidrio lleno de snacks, botonera y bandeja. Ocupa el mismo lugar y reemplaza a la fotocopiadora (índice 1 en los niveles, sin cambios de balance).
  - Pista del nivel 1 generalizada: "La suciedad no se va sola…" en los 3 idiomas.
- **Verificación:** `look_test` nuevo (mesas centradas y fuera de rutas, 4 colores distintos y ninguno parecido a jugadores/rojo, la mira usa el color del empleado que va, los 4 tipos de suciedad aparecen, se limpian y liberan su lugar), regresión completa en verde (`smoke`, `level`, `employee`, `ui`, `hold`, `fuzz`). Captura revisada. **No se exportó build.**
- **Incidente durante el trabajo:** un `sed` mal armado truncó `machine.gd`; se recuperó desde el commit del backup 0017 y se rehízo el cambio. Moraleja: los backups funcionan.
- **Archivos:** `scripts/gameplay/{office,machine,mess,thrown_paper,employee,game_draw}.gd`, `scripts/autoload/lang.gd`, `scripts/resources/level_data.gd`, `scripts/dev/{look_test,level_test}.gd`, `scenes/dev/look_test.tscn`.

## v0.9.7 — La suciedad cae solo sobre las rutas de los NPC (corrección de v0.9.6)
- **Feedback del equipo:** la v0.9.6 hizo caer papeles "en cualquier lugar random": a veces fuera de las rutas de los empleados (alfombra) o cerca de otras máquinas, donde no tiene sentido porque los NPC nunca se los cruzan. La idea era **más puntos de caída, pero sobre las rutas de los NPC**.
- **Qué cambió:**
  - Los lugares posibles ahora salen **de las aristas del grafo de rutas** (los tramos que realmente caminan los empleados, con sus cruces), muestreados cada ~36 px: **~120 lugares** (antes 5). Se descartó todo lo que quede a menos de 90 px de una máquina o 55 px de su punto de uso.
  - **Se eliminó la alfombra** (y el parámetro `mess_corridor_ratio`). Tampoco se usan ya los tramos de pasillo que ningún empleado recorre (los extremos de las líneas, más allá de los cruces).
  - El desvío al azar baja a ±7 px, para que siempre quede dentro del ancho del pasillo y en el camino del empleado.
  - Se mantiene: caen entre el 40 % más lejano de la máquina que los lanza, 70 px entre manchas, anillo de aterrizaje mientras el papel vuela, máximo 7 manchas.
- **Nuevo en `PathGraph`:** `edge_segments()` y `distance_to_routes(p)` (distancia de un punto a la ruta más cercana).
- **Verificación:** `smoke_test` (120 lugares todos sobre rutas; 60 de 60 papeles sobre rutas; 60 lugares distintos), `level_test` (0 candidatos fuera de rutas, 0 sobre una máquina, 0 fuera de ruta tras el desvío, más lejos que el promedio), `employee_test`, `ui_test`, `hold_test`, `fuzz_test` en verde. Captura de 7 papeles: todos sobre pasillos transitables. **No se exportó build.**
- **Archivos:** `scripts/gameplay/office.gd`, `scripts/gameplay/path_graph.gd`, `scripts/resources/game_tuning.gd`, `scripts/dev/{smoke_test,level_test}.gd`.

## v0.9.6 — La suciedad cae en lugares variables (ya no en 5 puntos fijos)
- **Feedback del equipo:** los 5 puntos del boceto eran solo de ejemplo; la idea es que la suciedad **caiga en más lugares** para darle variedad al gameplay y que no parezca repetitivo.
- **Qué cambió:**
  - Se eliminaron los 5 puntos fijos. Al armar la oficina se generan **~180 lugares candidatos**: puntos a lo largo de todos los pasillos y una grilla en la alfombra, descartando los pegados a máquinas (90 px), a sus puntos de uso (55 px) y a los escritorios.
  - Cada papel elige un lugar **nuevo** entre el 40 % más lejano de la máquina (sigue la idea de que reparar y limpiar queden en lados distintos), con un pequeño desvío al azar. El 80 % cae sobre pasillos (donde estorba a los empleados) y el resto en la alfombra (limpieza sin urgencia). Mínimo 70 px entre manchas.
  - **Marca de aterrizaje:** mientras el papel vuela se ve en el piso un anillo naranja que muestra dónde va a caer. Se sacaron los anillos fijos del mapa.
  - Máximo **7 manchas** a la vez (antes 5 por los 5 puntos).
- **Tuning nuevo:** `max_mess_total` (7), `mess_corridor_ratio` (0,8), `mess_far_fraction` (0,4).
- **Bug arreglado de paso:** con la franja del minijuego en 0,30 de ancho, al arrancar podía elegir un destino fuera del rango y sobresalir hasta un 2 % de la barra (lo detectó `hold_test` de forma intermitente). Ahora todo se limita al rango válido con cualquier ancho.
- **Verificación:** `smoke_test` (183 lugares candidatos, 60 aterrizajes en 60 lugares distintos, 80 % sobre pasillos, el lugar se libera al limpiar), `level_test` (caen más lejos que el promedio, 60 distintos de 60, nunca pegados a una máquina), `employee_test`, `ui_test`, `hold_test` (corrido 2 veces) y `fuzz_test` en verde. Calibración con bots (`balance_sim`): resultados parecidos a antes (pareja buena ≈ 6:00, solo ≈ 4:45), sin cambios de balance necesarios. **No se exportó build.**
- **Archivos:** `scripts/gameplay/office.gd` (candidatos, selección, `spots` ahora es un diccionario id → posición), `scripts/gameplay/thrown_paper.gd`, `scripts/gameplay/repair_hold_minigame.gd`, `scripts/resources/game_tuning.gd`, `scripts/dev/{smoke_test,level_test,employee_test}.gd`.

## v0.9.5 — "Controles invertidos" pasa a llamarse "Movimiento invertido"
- **Pedido del equipo:** que el modificador se llame **movimiento invertido** para que no haya confusiones: invierte **específicamente el movimiento** (caminar), no los botones de los minijuegos.
- **Qué cambió:** solo el nombre visible, en los 3 idiomas: "¡MOVIMIENTO INVERTIDO!" / "INVERTED MOVEMENT!" / "MOVIMENTO INVERTIDO!". La mecánica es la misma (7 s, invierte las teclas de movimiento de ambos jugadores; las del minijuego, no). La clave interna sigue siendo `mod.reversed`.
- **También:** comentarios del código, nombres de las pruebas y documentación (`CONTEXTO.md`, `PENDIENTES.md`). Las entradas históricas del changelog conservan el nombre viejo.
- **Verificación:** `smoke_test` y `ui_test` en verde. **No se exportó build.**
- **Archivos:** `scripts/autoload/lang.gd`, `scripts/autoload/game.gd`, `scripts/resources/game_tuning.gd`, `scripts/dev/smoke_test.gd`, `docs/`.

## v0.9.4 — La franja verde vuelve a su ancho original
- **Pedido del equipo:** "volvé al tamaño anterior la barra verde".
- **Qué cambió:** `repair_hold_zone_width` vuelve de 0,25 a **0,30** (30 % de la barra). Se **mantiene** el resto de v0.9.3: velocidad 0,36 barras/s, sin pausas y arrancando lejos del punto, progreso inicial 0,32 y vaciado 0,17/s.
- **Verificación:** `hold_test` (ahora comprueba el ancho original), `smoke_test` y `level_test` en verde. **No se exportó build.**
- **Archivos:** `scripts/resources/game_tuning.gd`, `scripts/dev/hold_test.gd`.

## v0.9.3 — Franja del minijuego más difícil: más chica, más rápida, sin pausas y sin regalar progreso
- **Feedback del equipo:** achicar la franja un toque, que **no aparezca en el medio** (el punto ya empezaba ahí y regalaba media barra de progreso) y que sea **más rápida y no frene mucho** (muy fácil).
- **Qué cambió:**
  - **Ancho** de la franja 0,30 → **0,25**; **velocidad** 0,30 → **0,36** barras/s.
  - **Sin pausas:** apenas llega a su destino elige otro (a más de 0,28 de distancia) y sigue; antes frenaba entre destinos.
  - **Arranca lejos del punto:** la franja aparece siempre a un lado u otro (nunca sobre el punto, que arranca en el medio) y sale hacia el lado opuesto. Ya no hay progreso gratis al empezar.
  - Progreso inicial 0,32 y vaciado 0,17/s (se pierde ~1,9 s después de empezar si no se toca nada, así que el punto toca el borde antes de perder, como pidió el equipo en v0.9.1).
- **Calibración:** se simuló la física con un jugador "bot" (reflejos de 0 a 0,15 s, con y sin anticipación) para elegir valores: con reflejos perfectos gana ~100 %, con 0,05 s y anticipación ~96 %, con 0,15 s ~40 %. Es un bot tosco: usarlo como tendencia, el ajuste final es a mano jugando.
- **Nuevo:** `RepairHoldMinigame.zone_velocity()` para que bots y pruebas se anticipen a la franja.
- **Verificación:** `hold_test` ampliado (franja angosta y rápida, nunca arranca sobre el punto en 200 reinicios, la barra no sube sola al empezar, no frena casi nunca, un jugador de 0,05 s de reflejos gana 3 de 3); corrido 2 veces sin falsos negativos. Regresión completa en verde. **No se exportó build.**
- **Archivos:** `scripts/gameplay/repair_hold_minigame.gd`, `scripts/resources/game_tuning.gd`, `scripts/dev/{hold_test,smoke_test,balance_sim,level_sim}.gd`.

## v0.9.2 — La franja verde del minijuego "mantener en verde" se mueve
- **Pedido del equipo:** "faltaría que se mueva la franja donde hay que dejar el cursor para ganar" (como el pez de Stardew).
- **Qué cambió:** la franja verde se desliza suave hacia destinos al azar (cambia de destino cada 0,8–1,7 s), sin salirse de la barra, a 0,30 barras/s. El jugador tiene que **seguirla** manteniendo apretada la tecla. Empieza centrada para dar un momento de adaptación. El resto de las reglas no cambia (borde no pierde, solo se pierde con la barra de progreso en 0).
- **Tuning nuevo** (`resources/tuning.tres`): `repair_hold_zone_width` (0,30) y `repair_hold_zone_speed` (0,30; con 0 la franja queda fija).
- **Verificación:** `hold_test` ampliado (la franja recorre la barra, nunca se sale, se desliza sin saltos ≤ velocidad configurada, con velocidad 0 queda quieta, y un jugador con 0,15 s de reflejos sigue ganando 3 de 3 siguiéndola). Bots y `smoke_test` siguen el centro de la franja. Regresión completa en verde. **No se exportó build.**
- **Archivos:** `scripts/gameplay/repair_hold_minigame.gd`, `scripts/resources/game_tuning.gd`, `scripts/dev/{hold_test,smoke_test,balance_sim,level_sim}.gd`.

## v0.9.1 — Minijuego "Reparar: mantener en verde" rehecho (estilo Stardew)
- **Feedback del equipo:** el minijuego no funcionaba como debía: tocar el borde (el punto llegaba al principio o al final) hacía perder al instante. La idea es que **solo se pierda por no mantener el punto el tiempo suficiente en la franja verde**.
- **Qué cambió:**
  - **Control:** se mantiene apretada la tecla de interactuar para que el punto suba (hacia la derecha) y se suelta para que caiga (antes eran toques que lo empujaban).
  - **Barra de progreso** que arranca al 30 %, **sube** mientras el punto está en el verde y **baja** afuera. Llena = se repara; en 0 = se pierde (cooldown de 1 s y se reinicia, como siempre). La barra se pone roja cuando le queda poco.
  - **Bordes:** el punto **rebota suave** (o se queda pegado si el choque es lento); tocar un borde ya nunca hace perder.
  - Si el jugador no toca nada, el punto cae y la barra se vacía sola en ~2,5 s: pierde por no mantener el verde, no por el borde.
- **Tuning nuevo** (`resources/tuning.tres`): `repair_hold_lift` (2,6), `repair_hold_start` (0,3), `repair_hold_drain` (0,22), `repair_hold_bounce` (0,35); se eliminó `repair_hold_kick`. `repair_hold_time` ahora son los segundos en el verde para llenar la barra desde 0 (2,5).
- **Texto del título** actualizado en los 3 idiomas ("apretá y mantené en verde").
- **Verificación:** nueva prueba `hold_test` (sin tocar nada no pierde al tocar el borde y pierde con la barra en 0; apretar siempre tampoco pierde al tocar el borde de arriba; rebote suave; se repara manteniendo en el verde; un jugador con 0,15 s de reflejos gana 3 de 3 intentos). Bots y `smoke_test` actualizados para el nuevo control. Regresión completa en verde. **No se exportó build.**
- **Archivos:** `scripts/gameplay/repair_hold_minigame.gd`, `scripts/resources/game_tuning.gd`, `scripts/autoload/lang.gd`, `scripts/dev/{hold_test,smoke_test,balance_sim,level_sim}.gd`, `scenes/dev/hold_test.tscn`.

## [Sin versión] Documentación y sistema de backups
- Documentación de contexto (`docs/CONTEXTO.md`), este changelog, pendientes y guía de backups.
- `tools/backup.ps1` y `tools/restore.ps1`: backup numerado (zip + commit git local + etiqueta) por cada cambio y restauración segura.
- `CLAUDE.md` en la raíz con el flujo de trabajo obligatorio (backup antes/después y changelog) para retomar contexto.
- Se inicializó un repositorio git local (`.gitignore` excluye `.godot/`, `build/`, `backups/`, `restored/`).
- Verificación: backup + restauración probados en una copia del proyecto.

## v0.9 — Modo por niveles y mejoras contra el "cada uno en su mitad"
- **Qué:** el juego se divide en **Modo infinito** (el de siempre) y **Modo niveles**. Selección de modo (`mode_select`), selección de niveles con candados y estrellas (`level_select`), 3 niveles, victoria por tiempo, estrellas por paciencia restante, desbloqueo lineal, guardado del progreso, pantalla de resultados con estrellas y botones Siguiente/Reintentar/Niveles.
- **Niveles:** ficha `LevelData` editable en `resources/levels/`. N1 (1:30, 2 máquinas en esquinas opuestas, 1–2 oficinistas, sin eventos, 4 pistas sin texto largo), N2 (2:00, 3 máquinas, 2–3 oficinistas), N3 (2:30, 4 máquinas, 3–4 oficinistas, suelo resbaladizo desde los 55 s).
- **Máquinas fuera de servicio** (grises con cinta) que no se rompen ni visitan los empleados.
- **HUD de nivel:** reloj regresivo, etiqueta "NIVEL N", línea de progreso, pistas en post-it.
- **Feedback del equipo ("los jugadores se quedan en su mitad"):** el director favorece romper máquinas lejos de los jugadores libres y evita repetir lado; los papeles vuelan a la mitad más lejana de puntos; el nivel 1 usa máquinas en esquinas opuestas.
- **Nuevo en tuning:** `cross_bias` (1,5) y `side_streak_limit` (2).
- **Textos** nuevos en 3 idiomas (modos, niveles, pistas, resultados).
- **Verificación:** `level_test` nuevo (0 fallas), `ui_test` ampliado (modos, selección, bloqueo lineal), regresión completa en verde; calibración con `level_sim` (N1 lo ganan hasta los bots flojos; N3 ya se puede perder). **No se exportó build** (pedido del equipo).
- **Archivos:** `scripts/resources/level_data.gd`, `scripts/autoload/game.gd`, `scripts/ui/mode_select.gd`, `level_select.gd`, `star_row.gd`, `scripts/gameplay/{office,director,machine,modifiers,hud,overlay,employee}.gd`, `resources/levels/*.tres`, `scripts/dev/{level_test,level_sim,make_levels}.gd`.

## v0.8 — El juego adopta el estilo visual de los menús
- **Qué:** piso de alfombra a cuadros, pasillos de baldosa con borde de tinta y línea punteada, máquinas dibujadas por tipo (impresora con bandeja, fotocopiadora con tapa, cafetera con taza, dispenser con botellón) con aura, humo y chispas al romperse; insignias con llave inglesa/escoba dibujadas; jugadores y empleados con contorno, sombra de apoyo, ojos que miran hacia donde caminan, corbata y expresiones; burbujas de papel para avisos; minijuegos como tarjetas de papel; HUD nuevo (carita de paciencia, reloj de pared, nota de evento, sello de modificador, tira de controles).
- **Nuevo:** `GameDraw` (utilidades de dibujo), `HudFace`, `HudClock`.
- **Se mantuvo intacta la lógica.** Verificación: 4 baterías en verde y capturas de la partida. Build `OfficeTogether_windows_v0.8.zip`.

## v0.7 — Cambio de nombre y créditos
- Título **Office Together** (logotipo "OFFICE / TOGETHER"), nombre del proyecto y del `.exe` (`OfficeTogether.exe`).
- Créditos con el equipo y roles (sin tipografías ni versión de Godot), traducidos.
- Se conserva el récord y los ajustes: `config/custom_user_dir_name="Better Together"`.
- Build `OfficeTogether_windows_v0.7.zip`.

## v0.6 — Nueva interfaz de menús (estilo Flash 2000s)
- Menú principal asimétrico (título y opciones a la izquierda, escritorio animado a la derecha), botones "sticker" inclinados y de colores, post-it, hoja de papel reservada para la ilustración.
- Ajustes como formulario de papel, créditos como memo, pausa y fin de partida como hojas con sello.
- Fuentes libres **Lilita One** y **Patrick Hand** descargadas a `assets/fonts/` (con sus licencias OFL).
- `UIStyle` (tema, botones, paneles), `DeskBackground`. Sonido "tick" al mover el foco. Build `…v0.6.zip`.

## v0.5 — Ritmo creciente de los empleados
- Cada 60 s los empleados van +10 % más rápido (tope +60 %) y esperan −7 % menos (mínimo 60 %), con aviso en pantalla ("¡Los empleados se apuran!").
- Pedido del equipo: "cada 1 minuto los npcs vayan más rápido, dificultad progresiva". Con bots la dificultad subió 15–25 %. Build `…v0.5.zip`.

## v0.4 — Más caos y curva más rápida
- Feedback del equipo: "muy lenta la curva y no hay tanto caos".
- Nuevos modificadores **controles invertidos** (7 s) y **sobrecarga de oficina** (10 s), con color propio en el cartel y velo de pantalla.
- Retoque de balance: primera avería 8 s, intervalo 20→8 s, hasta 3 averías simultáneas, 2→4 empleados, modificadores desde los 100 s. Calibrado con bots (pareja buena ≈ 5:45, solo ≈ 3:15).
- Se pierde con 10 enojos (10 % cada uno). Build `…v0.4.zip`.

## v0.3 — Testing exhaustivo y correcciones
- Se probó todo (menús, empleados, balance con bots, robustez con teclas al azar, rendimiento: nodos estables 70–100 en partidas de 12 min).
- **Bug real arreglado:** si un jugador seguía golpeando Enter al perder, el botón "Reintentar" se activaba y saltaba los resultados → los botones quedan bloqueados 1,2 s.
- Las pruebas dejaron de pisar el récord/ajustes reales (`persist_enabled`).
- Nuevas pruebas: `ui_test`, `employee_test` (32 combinaciones), `fuzz_test`, `balance_sim`. Build `…v0.3.zip`.

## v0.2 — Siete cambios pedidos por el equipo
1. **Gracia tras reparar** (5 s → 3 s con el tiempo) y **protección** mientras un empleado va a la máquina.
2. **3 idiomas** (ES/EN/PT-BR) con selector en Ajustes; idioma del sistema al primer arranque (`Lang`).
3. **Timer de modificadores** visible + *suelo resbaladizo*.
4. **Dificultad por fases** (máquinas rotas simultáneas 1→2→3).
5. **Puntuación individual** al final (arreglos, limpiezas, errores y títulos de broma).
6. **Jugo:** efectos de sonido sintetizados (`Sfx`), partículas, texto flotante, squash al completar tareas, sacudida de cámara al enojarse un empleado, barra de paciencia que late, caras de empleados.
7. Build `…v0.2.zip`.

## v0.1 — Primera build jugable
- **Menús** (principal, ajustes, créditos, salir) y gameplay base con placeholders nativos de Godot.
- **Mapa rediseñado según un boceto del equipo:** grilla de pasillos, 4 máquinas en las esquinas, 4 puestos, 5 puntos de suciedad.
- Empleados con puesto fijo que salen a máquinas al azar por **rutas aleatorias** (grafo `AStar2D` con ruido), con **colisión**: los jugadores los bloquean.
- Papel lanzado en arco a puntos fijos; paneles de minijuego **sobre el jugador** (se separan solos); 4 minijuegos (2 reparar, 2 limpiar).
- **Barra de paciencia compartida**; salidas escalonadas (el primer tramo solo 1 a la vez); dificultad por tiempo.
- Configuración de exportación a Windows (`export_presets.cfg`) y primera build.
- Pruebas automáticas: `smoke_test`.

## v0.0 — Arranque del proyecto
- Carpeta vacía → proyecto Godot 4.7.2 optimizado para 2D en PC: renderer GL Compatibility, 1280×720, estructura de carpetas, `.gitignore`, `.editorconfig`, `.gitattributes`.
- Análisis del documento de diseño del juego ("Better Together", game jam de 48 h) y plan base.
- Decisiones iniciales con el equipo: 2D cenital, estética Flash 2000s, empleados con puesto fijo, paciencia compartida, dificultad solo por tiempo.
