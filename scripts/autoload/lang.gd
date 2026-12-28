extends Node
## Textos del juego en 3 idiomas: español (es), inglés (en) y portugués de Brasil (pt).
## Uso: Lang.t("clave"). Si el texto lleva datos: Lang.t("clave") % [valor].

const LANGS: Array[String] = ["es", "en", "pt"]
const NAMES: Dictionary = {
	"es": "Español",
	"en": "English",
	"pt": "Português (Brasil)",
}

var language: String = "es"

const TEXT: Dictionary = {
	# --- Menú principal
	"menu.subtitle": {
		"es": "Mantengan la oficina funcionando... juntos",
		"en": "Keep the office running... together",
		"pt": "Mantenham o escritório funcionando... juntos",
	},
	"menu.play": {"es": "Jugar", "en": "Play", "pt": "Jogar"},
	"menu.settings": {"es": "Ajustes", "en": "Settings", "pt": "Configurações"},
	"menu.credits": {"es": "Créditos", "en": "Credits", "pt": "Créditos"},
	"menu.exit": {"es": "Salir", "en": "Exit", "pt": "Sair"},
	"menu.best": {"es": "Mejor tiempo: %s", "en": "Best time: %s", "pt": "Melhor tempo: %s"},
	# --- Ajustes
	"settings.title": {"es": "AJUSTES", "en": "SETTINGS", "pt": "CONFIGURAÇÕES"},
	"settings.volume": {"es": "Volumen", "en": "Volume", "pt": "Volume"},
	"settings.fullscreen": {"es": "Pantalla completa", "en": "Fullscreen", "pt": "Tela cheia"},
	"settings.language": {"es": "Idioma", "en": "Language", "pt": "Idioma"},
	"settings.controls": {"es": "CONTROLES (teclado)", "en": "CONTROLS (keyboard)", "pt": "CONTROLES (teclado)"},
	"settings.p1": {
		"es": "Jugador 1: WASD mover · E interactuar · Q cancelar",
		"en": "Player 1: WASD move · E interact · Q cancel",
		"pt": "Jogador 1: WASD mover · E interagir · Q cancelar",
	},
	"settings.p2": {
		"es": "Jugador 2: Flechas mover · Enter interactuar · Retroceso cancelar",
		"en": "Player 2: Arrows move · Enter interact · Backspace cancel",
		"pt": "Jogador 2: Setas mover · Enter interagir · Backspace cancelar",
	},
	"settings.pause": {"es": "Esc / P: pausa", "en": "Esc / P: pause", "pt": "Esc / P: pausar"},
	"settings.menus": {"es": "Menús: flechas + Enter", "en": "Menus: arrows + Enter", "pt": "Menus: setas + Enter"},
	"settings.back": {"es": "Volver", "en": "Back", "pt": "Voltar"},
	# --- Créditos
	"credits.title": {"es": "CRÉDITOS", "en": "CREDITS", "pt": "CRÉDITOS"},
	"credits.music": {"es": "Música", "en": "Music", "pt": "Música"},
	"credits.source": {"es": "Fuente: %s", "en": "Source: %s", "pt": "Fonte: %s"},
	"credits.license": {"es": "Licencia: %s", "en": "License: %s", "pt": "Licença: %s"},
	"credits.tagline": {
		"es": "Juego cooperativo para game jam de 48 horas",
		"en": "Co-op game for a 48-hour game jam",
		"pt": "Jogo cooperativo para game jam de 48 horas",
	},
	# --- HUD
	"hud.patience": {"es": "PACIENCIA", "en": "PATIENCE", "pt": "PACIÊNCIA"},
	"hud.time": {"es": "Tiempo %s", "en": "Time %s", "pt": "Tempo %s"},
	"hud.hint_j1_kb": {"es": "J1: WASD · E interactuar · Q cancelar", "en": "P1: WASD · E interact · Q cancel", "pt": "J1: WASD · E interagir · Q cancelar"},
	"hud.hint_j2_kb": {"es": "J2: Flechas · Enter interactuar · Retroceso cancelar", "en": "P2: Arrows · Enter interact · Backspace cancel", "pt": "J2: Setas · Enter interagir · Backspace cancelar"},
	"hud.hint_j1_pad": {"es": "J1 (mando): stick/cruceta · A interactuar · B cancelar", "en": "P1 (gamepad): stick/D-pad · A interact · B cancel", "pt": "J1 (controle): analógico/direcional · A interagir · B cancelar"},
	"hud.hint_j2_pad": {"es": "J2 (mando): stick/cruceta · A interactuar · B cancelar", "en": "P2 (gamepad): stick/D-pad · A interact · B cancel", "pt": "J2 (controle): analógico/direcional · A interagir · B cancelar"},
	"hud.hint_pause": {"es": "Esc / Start: pausa", "en": "Esc / Start: pause", "pt": "Esc / Start: pausar"},
	"hud.pace": {
		"es": "¡Los empleados se apuran! (+%d%%)",
		"en": "Employees are getting hurried! (+%d%%)",
		"pt": "Os funcionários estão com pressa! (+%d%%)",
	},
	"hud.late1": {"es": "¡Se rompen más máquinas a la vez!", "en": "More machines break at once!", "pt": "Mais máquinas quebram ao mesmo tempo!"},
	"hud.late2": {"es": "¡Las manchas caen más seguido!", "en": "Messes pile up faster!", "pt": "A sujeira aparece mais rápido!"},
	"hud.late3": {"es": "¡Los enojos duelen más!", "en": "Angry bosses hurt more!", "pt": "As broncas doem mais!"},
	"hud.late4": {"es": "¡Los eventos vienen más seguido!", "en": "Events come more often!", "pt": "Os eventos vêm com mais frequência!"},
	"hud.next_event": {"es": "Próximo evento %s", "en": "Next event %s", "pt": "Próximo evento %s"},
	"mod.slippery": {"es": "¡SUELO RESBALADIZO!", "en": "SLIPPERY FLOOR!", "pt": "CHÃO ESCORREGADIO!"},
	"mod.reversed": {"es": "¡MOVIMIENTO INVERTIDO!", "en": "INVERTED MOVEMENT!", "pt": "MOVIMENTO INVERTIDO!"},
	"mod.overload": {"es": "¡SOBRECARGA DE OFICINA!", "en": "OFFICE OVERLOAD!", "pt": "SOBRECARGA NO ESCRITÓRIO!"},
	"mod.blackout": {"es": "¡CORTE DE LUZ!", "en": "POWER CUT!", "pt": "APAGÃO!"},
	# --- Modos y niveles
	"mode.title": {"es": "ELEGÍ UN MODO", "en": "CHOOSE A MODE", "pt": "ESCOLHA UM MODO"},
	"mode.infinite": {"es": "Modo infinito", "en": "Endless mode", "pt": "Modo infinito"},
	"mode.infinite_desc": {
		"es": "Aguantá todo lo que puedas. No tiene final: cada vez se complica más.",
		"en": "Hold out as long as you can. No end: it keeps getting harder.",
		"pt": "Aguente o máximo que puder. Sem fim: a cada vez fica mais difícil.",
	},
	"mode.levels": {"es": "Modo niveles", "en": "Level mode", "pt": "Modo níveis"},
	"mode.levels_desc": {
		"es": "Niveles cortos que empiezan tranquilos y se van complicando.",
		"en": "Short levels that start easy and get tougher.",
		"pt": "Níveis curtos que começam tranquilos e vão ficando difíceis.",
	},
	"mode.versus": {"es": "1 contra 1", "en": "1 vs 1", "pt": "1 contra 1"},
	"mode.versus_desc": {
		"es": "Pantalla dividida, una oficina cada uno. Pierde el primero que se queda sin paciencia.",
		"en": "Split screen, one office each. The first to run out of patience loses.",
		"pt": "Tela dividida, um escritório cada. Perde quem ficar sem paciência primeiro.",
	},
	"mode.sabotage": {"es": "Sabotaje", "en": "Sabotage", "pt": "Sabotagem"},
	"mode.sabotage_desc": {
		"es": "Infinito con trampas: hacé tareas para sumar puntos y arruinarle el día al otro.",
		"en": "Endless with dirty tricks: do tasks to score and ruin the other player's day.",
		"pt": "Infinito com armadilhas: faça tarefas para pontuar e atrapalhar o outro.",
	},
	"sab.banana": {"es": "¡Banana!", "en": "Banana!", "pt": "Banana!"},
	"sab.glue": {"es": "¡Pegamento!", "en": "Glue!", "pt": "Cola!"},
	"sab.dizzy": {"es": "¡Mareo!", "en": "Dizzy!", "pt": "Tontura!"},
	"sab.stapler": {"es": "¡Abrochado!", "en": "Stapled!", "pt": "Grampeado!"},
	"sab.blocked": {"es": "¡Zafó!", "en": "Dodged!", "pt": "Escapou!"},
	"duel.winner": {"es": "¡Gana %s!", "en": "%s wins!", "pt": "%s venceu!"},
	"duel.tie": {"es": "¡Empate!", "en": "It's a tie!", "pt": "Empate!"},
	"duel.points": {"es": "Puntos: %d a %d", "en": "Points: %d to %d", "pt": "Pontos: %d a %d"},
	"duel.out": {"es": "%s se quedó sin paciencia", "en": "%s ran out of patience", "pt": "%s ficou sem paciência"},
	"duel.both_out": {"es": "Se quedaron sin paciencia a la vez", "en": "Both ran out of patience at once", "pt": "Os dois ficaram sem paciência"},
	"duel.time": {"es": "Duró %s", "en": "It lasted %s", "pt": "Durou %s"},
	"hud.hint_trap": {"es": "Cancelar = tirar trampa", "en": "Cancel = throw trap", "pt": "Cancelar = jogar armadilha"},
	"levels.title": {"es": "NIVELES", "en": "LEVELS", "pt": "NÍVEIS"},
	"levels.back": {"es": "Niveles", "en": "Levels", "pt": "Níveis"},
	"levels.locked": {"es": "Bloqueado", "en": "Locked", "pt": "Bloqueado"},
	"level.n": {"es": "Nivel %d", "en": "Level %d", "pt": "Nível %d"},
	"level.survive": {"es": "Aguantá %s", "en": "Survive %s", "pt": "Aguente %s"},
	"level.name.1": {"es": "Primer día", "en": "First day", "pt": "Primeiro dia"},
	"level.name.2": {"es": "Se llena de gente", "en": "It gets crowded", "pt": "Fica cheio"},
	"level.name.3": {"es": "Hora pico", "en": "Rush hour", "pt": "Horário de pico"},
	"result.level_done": {"es": "¡Nivel completado!", "en": "Level complete!", "pt": "Nível concluído!"},
	"result.next": {"es": "Siguiente", "en": "Next", "pt": "Próximo"},
	"hud.level": {"es": "NIVEL %d", "en": "LEVEL %d", "pt": "NÍVEL %d"},
	"machine.closed": {"es": "Fuera de servicio", "en": "Out of order", "pt": "Fora de serviço"},
	"hint.goal": {
		"es": "La barra de arriba es la productividad: se frena si hay problemas sin atender. ¡Llenenla antes de que se acabe el tiempo!",
		"en": "The top bar is productivity: it stalls when problems are left alone. Fill it before time runs out!",
		"pt": "A barra do topo é a produtividade: ela trava se houver problemas sem atender. Encham antes que o tempo acabe!",
	},
	"hint.l1a": {
		"es": "Una máquina se rompió: acercate y apretá tu botón de interactuar.",
		"en": "A machine broke: get close and press your interact key.",
		"pt": "Uma máquina quebrou: chegue perto e aperte sua tecla de interagir.",
	},
	"hint.l1b": {
		"es": "Hacé el minijuego de la tarjeta. Si fallás, se reinicia.",
		"en": "Do the card's minigame. If you miss, it restarts.",
		"pt": "Faça o minijogo do cartão. Se errar, recomeça.",
	},
	"hint.l1c": {
		"es": "La suciedad no se va sola: limpiala donde ves la escoba.",
		"en": "Mess does not clean itself: sweep where you see the broom.",
		"pt": "A sujeira não some sozinha: limpe onde vir a vassoura.",
	},
	"hint.l1d": {
		"es": "Si un empleado encuentra un problema se enoja y baja la paciencia. ¡Cuidala!",
		"en": "If an employee finds a problem they get angry and patience drops. Watch it!",
		"pt": "Se um funcionário achar um problema, ele se irrita e a paciência cai. Fique de olho!",
	},
	"hint.l2a": {
		"es": "Más máquinas y más gente: repártanse el trabajo.",
		"en": "More machines and more people: split the work.",
		"pt": "Mais máquinas e mais gente: dividam o trabalho.",
	},
	"hint.l3a": {
		"es": "Ojo con los eventos: miren el cartel que aparece arriba.",
		"en": "Watch out for events: look at the sign that shows up at the top.",
		"pt": "Atenção aos eventos: olhem o aviso que aparece no topo.",
	},
	# --- Pausa y fin de partida
	"pause.title": {"es": "PAUSA", "en": "PAUSED", "pt": "PAUSADO"},
	"pause.continue": {"es": "Continuar", "en": "Resume", "pt": "Continuar"},
	"pause.restart": {"es": "Reiniciar", "en": "Restart", "pt": "Reiniciar"},
	"pause.menu": {"es": "Menú principal", "en": "Main menu", "pt": "Menu principal"},
	"over.title": {"es": "¡Se acabó la paciencia!", "en": "Patience ran out!", "pt": "A paciência acabou!"},
	"over.survived": {"es": "Sobrevivieron %s", "en": "You survived %s", "pt": "Vocês sobreviveram %s"},
	"over.timeup": {"es": "¡Se acabó el tiempo!", "en": "Time's up!", "pt": "O tempo acabou!"},
	"over.productivity": {"es": "Productividad: %d%%", "en": "Productivity: %d%%", "pt": "Produtividade: %d%%"},
	"hud.productivity": {"es": "Productividad %d%%", "en": "Productivity %d%%", "pt": "Produtividade %d%%"},
	"over.record_new": {"es": "¡Nuevo récord!", "en": "New record!", "pt": "Novo recorde!"},
	"over.record": {"es": "Récord: %s", "en": "Record: %s", "pt": "Recorde: %s"},
	"over.retry": {"es": "Reintentar", "en": "Retry", "pt": "Tentar de novo"},
	"stats.header": {"es": "RESULTADOS INDIVIDUALES", "en": "INDIVIDUAL RESULTS", "pt": "RESULTADOS INDIVIDUAIS"},
	"stats.player": {"es": "Jugador %d", "en": "Player %d", "pt": "Jogador %d"},
	"stats.repairs": {"es": "Arreglos", "en": "Repairs", "pt": "Reparos"},
	"stats.cleans": {"es": "Limpiezas", "en": "Cleanups", "pt": "Limpezas"},
	"stats.mistakes": {"es": "Errores", "en": "Mistakes", "pt": "Erros"},
	"award.repairs": {
		"es": "Manos de oro (más arreglos): %s",
		"en": "Golden hands (most repairs): %s",
		"pt": "Mãos de ouro (mais reparos): %s",
	},
	"award.cleans": {
		"es": "Rey de la escoba (más limpieza): %s",
		"en": "Broom king (most cleaning): %s",
		"pt": "Rei da vassoura (mais limpeza): %s",
	},
	"award.mistakes": {
		"es": "El más torpe (más errores): %s",
		"en": "Clumsiest (most mistakes): %s",
		"pt": "O mais desastrado (mais erros): %s",
	},
	"award.tie": {"es": "Empate", "en": "Tie", "pt": "Empate"},
	# --- Tareas y minijuegos
	"task.repair": {"es": "Reparar", "en": "Repair", "pt": "Reparar"},
	"task.repair_two": {"es": "Reparar (de a dos)", "en": "Repair (needs two)", "pt": "Reparar (em dupla)"},
	"task.help": {"es": "Ayudar", "en": "Help", "pt": "Ajudar"},
	"task.clean": {"es": "Limpiar", "en": "Clean", "pt": "Limpar"},
	"task.busy": {"es": "Ocupado", "en": "Busy", "pt": "Ocupado"},
	"task.cancel": {"es": "[%s] cancelar", "en": "[%s] cancel", "pt": "[%s] cancelar"},
	"key.backspace": {"es": "Retroceso", "en": "Backspace", "pt": "Backspace"},
	"mg.repair_hit": {
		"es": "REPARAR · tocá en la zona verde",
		"en": "REPAIR · tap in the green zone",
		"pt": "REPARAR · toque na zona verde",
	},
	"mg.repair_hold": {
		"es": "REPARAR · apretá y mantené en verde",
		"en": "REPAIR · hold the key, stay in green",
		"pt": "REPARAR · segure a tecla, fique no verde",
	},
	"mg.clean_seq": {
		"es": "LIMPIAR · seguí las flechas",
		"en": "CLEAN · follow the arrows",
		"pt": "LIMPAR · siga as setas",
	},
	"mg.clean_scrub": {
		"es": "LIMPIAR · fregá ← →",
		"en": "CLEAN · scrub ← →",
		"pt": "LIMPAR · esfregue ← →",
	},
	"mg.clean_sponge": {
		"es": "LIMPIAR · frotá las manchas",
		"en": "CLEAN · rub the stains away",
		"pt": "LIMPAR · esfregue as manchas",
	},
	"mg.repair_cables": {
		"es": "REPARAR · uní los colores (↑ ↓)",
		"en": "REPAIR · match the colors (↑ ↓)",
		"pt": "REPARAR · ligue as cores (↑ ↓)",
	},
	"mg.repair_coop": {
		"es": "ENTRE LOS DOS · uno y uno",
		"en": "TOGETHER · take turns",
		"pt": "EM DUPLA · um de cada vez",
	},
	"mg.coop_wait": {"es": "Falta tu compañero", "en": "Waiting for your partner", "pt": "Falta seu parceiro"},
	"mg.coop_now": {"es": "¡Dale! [%s]", "en": "Now! [%s]", "pt": "Vai! [%s]"},
	"mg.coop_mate": {"es": "Le toca al otro...", "en": "Partner's turn...", "pt": "Vez do outro..."},
	"mg.fail": {
		"es": "¡Fallaste! Reintentá...",
		"en": "Missed! Try again...",
		"pt": "Errou! Tente de novo...",
	},
	# --- Máquinas y empleados
	"machine.printer": {"es": "Impresora", "en": "Printer", "pt": "Impressora"},
	"machine.vending": {"es": "Expendedora", "en": "Vending machine", "pt": "Máquina de venda"},
	"machine.coffee": {"es": "Cafetera", "en": "Coffee machine", "pt": "Cafeteira"},
	"machine.water": {"es": "Dispenser de agua", "en": "Water cooler", "pt": "Bebedouro"},
	"machine.server": {"es": "Servidor", "en": "Server", "pt": "Servidor"},
	"emp.excuse": {"es": "¡Permiso!", "en": "Excuse me!", "pt": "Licença!"},
	# --- Efectos
	"fx.repaired": {"es": "+1 Arreglo", "en": "+1 Repair", "pt": "+1 Reparo"},
	"fx.cleaned": {"es": "+1 Limpieza", "en": "+1 Cleanup", "pt": "+1 Limpeza"},
	"fx.mistake": {"es": "¡Ups!", "en": "Oops!", "pt": "Ops!"},
}


func t(key: String) -> String:
	var entry: Dictionary = TEXT.get(key, {})
	if entry.is_empty():
		return key
	return String(entry.get(language, entry.get("es", key)))


## Idioma del sistema si es uno de los tres soportados; si no, español.
func detect_language() -> String:
	var code: String = OS.get_locale_language()
	if code in LANGS:
		return code
	return "es"


func set_language(code: String) -> void:
	language = code if code in LANGS else "es"
