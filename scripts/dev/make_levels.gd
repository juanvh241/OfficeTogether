extends SceneTree
## Genera los archivos de nivel en resources/levels/. Se corre una vez (o para regenerar):
##   godot --headless --script res://scripts/dev/make_levels.gd
## Después se editan desde el inspector de Godot.

const DIR: String = "res://resources/levels/"


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_save(1, _level_1())
	_save(2, _level_2())
	_save(3, _level_3())
	quit()


func _save(number: int, level: LevelData) -> void:
	var path: String = "%slevel_%02d.tres" % [DIR, number]
	print(path, " -> ", ResourceSaver.save(level, path))


## Nivel 1: pocas máquinas ((arriba a la izquierda y centro abajo)), un solo oficinista, sin eventos.
func _level_1() -> LevelData:
	var l := LevelData.new()
	l.name_key = "level.name.1"
	l.duration = 90.0
	l.hint_keys = ["hint.goal", "hint.l1a", "hint.l1b", "hint.l1c", "hint.l1d"]
	l.hint_corner = 1
	l.machine_ids = [3, 0]
	l.machine_slots = [0, 5]
	l.employees_start = 1
	l.employees_max = 2
	l.employee_step_seconds = 50.0
	l.employee_speed = 60.0
	l.work_time_min = 10.0
	l.work_time_max = 18.0
	l.trips_grace_seconds = 9999.0
	l.trips_after_grace = 1
	l.first_break_delay = 4.0
	l.break_interval_start = 22.0
	l.break_interval_min = 16.0
	l.break_interval_decay_per_sec = 0.06
	l.max_broken = 1
	l.mess_interval = 9.0
	l.max_mess_per_machine = 1
	l.break_warning = 9.0
	l.neglect_drain = 0.15
	l.anger_penalty = 8.0
	return l


## Nivel 2: más máquinas y más gente, todavía sin eventos.
func _level_2() -> LevelData:
	var l := LevelData.new()
	l.name_key = "level.name.2"
	l.duration = 120.0
	l.hint_keys = ["hint.l2a"]
	l.hint_corner = 1
	l.machine_ids = [0, 1, 3]
	l.machine_slots = [4, 2, 3]
	l.employees_start = 2
	l.employees_max = 3
	l.employee_step_seconds = 40.0
	l.employee_speed = 70.0
	l.work_time_min = 8.0
	l.work_time_max = 15.0
	l.trips_grace_seconds = 25.0
	l.trips_after_grace = 2
	l.first_break_delay = 5.0
	l.break_interval_start = 17.0
	l.break_interval_min = 11.0
	l.break_interval_decay_per_sec = 0.07
	l.max_broken = 2
	l.mess_interval = 8.0
	l.max_mess_per_machine = 2
	l.break_warning = 7.5
	l.neglect_drain = 0.3
	l.anger_penalty = 10.0
	return l


## Nivel 3: toda la oficina y llega el primer evento (suelo resbaladizo).
func _level_3() -> LevelData:
	var l := LevelData.new()
	l.name_key = "level.name.3"
	l.duration = 150.0
	l.hint_keys = ["hint.l3a"]
	l.hint_corner = 0
	l.machine_ids = [0, 1, 3, 2]
	l.machine_slots = [4, 1, 2, 5]
	l.employees_start = 3
	l.employees_max = 4
	l.employee_step_seconds = 40.0
	l.employee_speed = 75.0
	l.work_time_min = 7.0
	l.work_time_max = 14.0
	l.trips_grace_seconds = 20.0
	l.trips_after_grace = 3
	l.first_break_delay = 5.0
	l.break_interval_start = 15.0
	l.break_interval_min = 9.0
	l.break_interval_decay_per_sec = 0.08
	l.max_broken = 3
	l.mess_interval = 7.0
	l.max_mess_per_machine = 3
	l.break_warning = 6.0
	l.neglect_drain = 0.45
	l.anger_penalty = 10.0
	l.modifiers = ["mod.slippery"]
	l.modifier_first_delay = 55.0
	l.modifier_interval = 40.0
	return l
