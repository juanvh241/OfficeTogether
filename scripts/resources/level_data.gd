class_name LevelData
extends Resource
## Ficha de un nivel del modo por niveles. Cada nivel pisa solo lo que quiere cambiar
## del balance base (GameTuning); lo demás queda igual que en el modo infinito.
## Los archivos están en resources/levels/ y se editan desde el inspector de Godot.

@export_group("Identidad")
## Clave de traducción del nombre (ej. "level.name.1").
@export var name_key: String = "level.name.1"
## Segundos que tardaría un equipo perfecto en llenar la productividad (ver `time_limit_factor`).
@export var duration: float = 90.0
## Pistas sin texto largo: claves de traducción que se muestran una por una al inicio.
@export var hint_keys: Array[String] = []
## En qué esquina de la pantalla aparecen las tarjetas de pistas (donde menos estorban): 0 arriba-izquierda, 1 arriba-derecha.
@export_enum("Arriba izquierda", "Arriba derecha") var hint_corner: int = 1
## Segundos entre pistas.
@export var hint_interval: float = 13.0

@export_group("Oficina")
## Tipos de máquina del nivel: 0 impresora, 1 expendedora, 2 cafetera, 3 dispenser de agua. Solo existen estas.
@export var machine_ids: Array[int] = [0, 1, 2, 3]
## Lugar del mapa de cada máquina (mismo orden que `machine_ids`): 0 arriba-izq., 1 arriba-der., 2 abajo-izq., 3 abajo-der., 4 centro arriba, 5 centro abajo.
@export var machine_slots: Array[int] = [0, 1, 2, 3]
@export var employees_start: int = 1
@export var employees_max: int = 2
@export var employee_step_seconds: float = 45.0
@export var employee_speed: float = 75.0
@export var work_time_min: float = 7.0
@export var work_time_max: float = 14.0
@export var trips_grace_seconds: float = 40.0
@export var trips_after_grace: int = 2

@export_group("Averías")
@export var first_break_delay: float = 6.0
@export var break_interval_start: float = 20.0
@export var break_interval_min: float = 12.0
@export var break_interval_decay_per_sec: float = 0.05
## Máquinas rotas a la vez como máximo durante todo el nivel.
@export var max_broken: int = 1
@export var mess_interval: float = 8.0
@export var max_mess_per_machine: int = 2
## Aviso mínimo entre que se rompe una máquina y puede llegar un empleado (ver GameTuning.break_warning_time).
@export var break_warning: float = 7.0

@export_group("Paciencia")
@export var anger_penalty: float = 10.0
## Descuido (ver GameTuning): paciencia por segundo que resta cada problema que lleva mucho sin atenderse.
@export var neglect_drain: float = 0.3

@export_group("Meta")
## `duration` es lo que tardaría un equipo perfecto en llenar el medidor de productividad.
## El tiempo máximo del nivel es `duration * time_limit_factor`; si se acaba sin llenarlo, se pierde.
@export var time_limit_factor: float = 1.6
## Segundos que un problema puede estar sin atender antes de frenar (y hacer retroceder) la productividad.
@export var goal_grace: float = 8.0
@export_group("Paciencia")
## Con este porcentaje de paciencia restante al ganar se obtienen 2 y 3 estrellas.
@export var star2_patience: float = 50.0
@export var star3_patience: float = 80.0

@export_group("Eventos")
## Claves de los modificadores permitidos ("mod.slippery", "mod.reversed", "mod.overload", "mod.blackout"). Vacío = sin eventos.
@export var modifiers: Array[String] = []
@export var modifier_first_delay: float = 60.0
@export var modifier_interval: float = 40.0
## Si está activo, los empleados se apuran cada minuto como en el modo infinito.
@export var pace_enabled: bool = false


## Copia estos valores sobre un balance (GameTuning). No toca el recurso original.
func apply_to(t: GameTuning) -> void:
	t.employees_start = employees_start
	t.employees_max = employees_max
	t.employee_step_seconds = employee_step_seconds
	t.employee_speed = employee_speed
	t.work_time_min = work_time_min
	t.work_time_max = work_time_max
	t.trips_grace_seconds = trips_grace_seconds
	t.trips_after_grace = trips_after_grace
	t.first_break_delay = first_break_delay
	t.break_interval_start = break_interval_start
	t.break_interval_min = break_interval_min
	t.break_interval_decay_per_sec = break_interval_decay_per_sec
	t.max_broken_phase1 = max_broken
	t.max_broken_phase2 = max_broken
	t.max_broken_phase3 = max_broken
	t.max_broken_phase4 = max_broken
	t.max_broken_phase5 = max_broken
	t.max_broken_phase6 = max_broken
	t.min_problems_cap = max_broken
	t.mess_interval = mess_interval
	t.max_mess_per_machine = max_mess_per_machine
	t.break_warning_time = break_warning
	t.anger_penalty = anger_penalty
	t.neglect_drain_per_second = neglect_drain
	t.modifier_first_delay = modifier_first_delay
	t.modifier_interval = modifier_interval
	if not pace_enabled:
		t.pace_speed_step = 0.0
		t.pace_wait_step = 0.0


## Estrellas ganadas según la paciencia que quedó (en %).
func stars_for(patience_percent: float) -> int:
	if patience_percent >= star3_patience:
		return 3
	if patience_percent >= star2_patience:
		return 2
	return 1
