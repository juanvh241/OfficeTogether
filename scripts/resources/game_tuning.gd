class_name GameTuning
extends Resource
## Todos los valores de balance. Editables desde el inspector (resources/tuning.tres).

@export_group("Paciencia (barra compartida)")
@export var patience_max: float = 100.0
## Cuánto baja la barra cada vez que un empleado se enoja (10 enojos = derrota).
@export var anger_penalty: float = 10.0
## Segundos sin que ningún empleado se enoje antes de empezar a recuperar.
@export var regen_delay: float = 10.0
@export var regen_per_second: float = 1.5
## Descuido: cada problema (máquina rota o mancha) que lleva más de `neglect_delay` segundos sin atender
## le resta paciencia por segundo (hasta `neglect_drain_cap` en total). Mientras haya problemas activos
## la paciencia se regenera solo a esta fracción (0 = nada, 1 = como siempre).
@export var neglect_delay: float = 20.0
@export var neglect_drain_per_second: float = 0.3
@export var neglect_drain_cap: float = 2.0
@export var regen_with_problems_scale: float = 0.35

@export_group("Tareas")
## Cooldown al fallar un minijuego (después se reinicia la tarea).
@export var fail_cooldown: float = 1.0
@export var repair_steps: int = 3
## Ancho de la zona de acierto (0..1 de la barra).
@export var repair_zone_width: float = 0.22
## Barras recorridas por segundo.
@export var repair_marker_speed: float = 1.4
## Reparar (variante 2, estilo Stardew): segundos en la zona verde para llenar la barra desde 0.
@export var repair_hold_time: float = 2.5
## Cuánto tira hacia el principio cuando soltás la tecla (más alto = el punto reacciona más rápido).
@export var repair_hold_gravity: float = 1.8
## Cuánto empuja hacia la derecha la tecla apretada (la gravedad tira hacia el principio).
@export var repair_hold_lift: float = 4.4
## Amortiguación: frena el punto para que se controle fácil y no se pase de largo.
@export var repair_hold_damping: float = 1.0
## Progreso con el que arranca la barra (0.3 = 30 %). Si baja a 0 se pierde.
@export var repair_hold_start: float = 0.32
## Cuánto baja la barra por segundo mientras el punto está fuera de la franja verde.
@export var repair_hold_drain: float = 0.17
## Fuerza del rebote en los bordes (0 = se queda pegado).
@export var repair_hold_bounce: float = 0.35
## Ancho de la franja verde (0..1 de la barra).
@export var repair_hold_zone_width: float = 0.30
## Velocidad de la franja verde (barras por segundo; 0 = quieta). No frena: apenas llega a un destino sale hacia otro.
@export var repair_hold_zone_speed: float = 0.36
@export var clean_sequence_length: int = 4
@export var clean_time_limit: float = 5.0
## Limpiar (variante 2): alternar izquierda/derecha esta cantidad de veces.
@export var clean_scrub_count: int = 8
## Limpiar (variante 3, esponja): tiempo límite, velocidad de la esponja (px/s) y cuántos píxeles
## hay que frotar encima de una mancha para borrarla.
@export var clean_sponge_time: float = 7.0
@export var clean_sponge_speed: float = 190.0
@export var clean_sponge_rub: float = 60.0
## Reparar entre los dos (servidor): apretadas por turnos que hacen falta y tiempo para lograrlo.
@export var repair_coop_count: int = 10
@export var repair_coop_time: float = 8.0

@export_group("Máquinas")
@export var mess_interval: float = 7.0
@export var max_mess_per_machine: int = 3
## Manchas en la oficina a la vez, entre todas las máquinas.
@export var max_mess_total: int = 7
## El papel cae entre esta fracción de lugares más lejanos de la máquina (1 = en cualquier lado).
@export var mess_far_fraction: float = 0.4
## Segundos que una máquina recién reparada no puede volver a romperse.
@export var repair_grace_start: float = 4.0
## La gracia baja hasta este valor a medida que avanza la partida.
@export var repair_grace_late: float = 2.5
@export var repair_grace_shift_time: float = 120.0

@export_group("Modificadores")
## Segundos hasta el primer modificador.
@export var modifier_first_delay: float = 100.0
## Segundos de recuperación entre un modificador y el siguiente.
@export var modifier_interval: float = 45.0
@export var modifier_duration: float = 10.0
## Movimiento invertido dura menos porque es más molesto.
@export var modifier_duration_reversed: float = 7.0
## Suelo resbaladizo: aceleración y fricción del jugador (normal: 2200 y 2600).
@export var slippery_accel: float = 420.0
@export var slippery_friction: float = 260.0
## Sobrecarga: las máquinas ensucian y se rompen más rápido (multiplica los intervalos).
@export var overload_interval_scale: float = 0.5
## Sobrecarga: además se permite una máquina rota más a la vez y se ensucia ya, no recién en la próxima vuelta.
@export var overload_extra_broken: int = 1
## Corte de luz: radio (px) que se ve alrededor de cada jugador.
@export var blackout_radius: float = 125.0

@export_group("Sabotaje")
## Tareas que hay que completar para ganar una trampa.
@export var sabotage_tasks: int = 2
## Cuánto dura cada trampa sobre el rival (segundos).
@export var sabotage_banana_time: float = 6.0
@export var sabotage_glue_time: float = 5.0
@export var sabotage_dizzy_time: float = 5.0
@export var sabotage_stapler_time: float = 2.0
## Velocidad del jugador con pegamento (1 = normal).
@export var sabotage_glue_speed: float = 0.4
## Después de sufrir una trampa, segundos en los que no lo afecta otra.
@export var sabotage_shield_time: float = 4.0

@export_group("Ritmo creciente de empleados")
## Cada tantos segundos los empleados se apuran un escalón más.
@export var pace_step_seconds: float = 60.0
## Cuánto suben de velocidad por escalón (0.10 = +10 %).
@export var pace_speed_step: float = 0.10
## Tope de bonus de velocidad (0.6 = +60 %).
@export var pace_speed_max_bonus: float = 1.0
## Cuánto se acortan las esperas en su puesto por escalón (0.07 = -7 %).
@export var pace_wait_step: float = 0.07
## Las esperas nunca bajan de esta fracción de lo normal.
@export var pace_wait_min_scale: float = 0.4
## Con cada escalón de ritmo también: las manchas caen más seguido (se multiplica el intervalo, con piso),
## cada enojo duele más (con tope) y los eventos vienen más seguido (segundos menos, con piso). Solo si el ritmo está activo.
@export var late_mess_step: float = 0.04
@export var late_mess_min_scale: float = 0.55
@export var late_anger_step: float = 0.05
@export var late_anger_max_scale: float = 1.6
@export var late_modifier_step: float = 2.0
@export var late_modifier_min_interval: float = 25.0

@export_group("Empleados")
@export var employee_speed: float = 75.0
@export var work_time_min: float = 7.0
@export var work_time_max: float = 14.0
@export var use_time: float = 2.0
## Pesos del sorteo de máquina a visitar.
@export var weight_ok: float = 1.0
@export var weight_broken: float = 2.5
## Segundos que espera frente a un obstáculo (jugador) antes de enojarse.
@export var block_patience: float = 4.0
## Durante este tiempo solo sale un empleado a la vez.
@export var trips_grace_seconds: float = 40.0
@export var trips_after_grace: int = 3
## Aviso mínimo (segundos) que tiene el jugador desde que se rompe una máquina hasta que un empleado
## podría llegar a ella: un empleado no elige una máquina rota hasta que `tiempo roto + viaje` lo cumple.
@export var break_warning_time: float = 7.0
## Pausa de aviso antes de que un empleado salga hacia una máquina: la flecha y el punto de su color titilan.
@export var trip_telegraph_time: float = 2.4
## Qué tan distintas pueden ser las rutas (1 = siempre la más corta).
@export var route_noise_max: float = 2.2

@export_group("Director (dificultad por tiempo)")
@export var first_break_delay: float = 8.0
@export var break_interval_start: float = 20.0
@export var break_interval_min: float = 6.5
## Con estos valores el intervalo llega al mínimo a los ~2:45.
@export var break_interval_decay_per_sec: float = 0.06
## Cada tantos segundos sube en 1 el mínimo de problemas activos.
@export var min_problems_step_seconds: float = 60.0
@export var min_problems_cap: int = 3
@export var employees_start: int = 2
@export var employees_max: int = 4
@export var employee_step_seconds: float = 45.0
## Cuánto prefiere romper máquinas lejos de los jugadores libres (0 = al azar).
@export var cross_bias: float = 1.5
## Tras tantas averías seguidas del mismo lado, el otro lado pasa a ser mucho más probable.
@export var side_streak_limit: int = 2
## Máquinas rotas a la vez permitidas según la fase (segundos desde el inicio).
@export var phase2_start: float = 45.0
@export var phase3_start: float = 120.0
@export var phase4_start: float = 200.0
@export var max_broken_phase1: int = 1
@export var max_broken_phase2: int = 2
@export var max_broken_phase3: int = 3
@export var max_broken_phase4: int = 3
## Tramos tardíos del modo infinito: más máquinas rotas a la vez a medida que pasa el tiempo.
@export var phase5_start: float = 300.0
@export var max_broken_phase5: int = 4
@export var phase6_start: float = 480.0
@export var max_broken_phase6: int = 5
