# Pendientes e ideas

Lo que el equipo pidió o se habló pero **todavía no está hecho**. Marcar con ✅ al terminar (y pasarlo al changelog).

## A prueba (rama local `local/modos-nuevos`)
- [ ] Jugar con amigos el 1 contra 1, el sabotaje, el corte de luz, la esponja, los cables y el servidor, y decidir qué queda antes de subirlo.
- [ ] Ajustar el balance del 1 contra 1 (`tuning_versus.tres`) y las trampas (grupo Sabotaje de `tuning.tres`).
- [ ] Falta recordar qué más tenía la versión perdida de Lautaro.

## Próximos pasos probables
- [ ] Niveles 4 y 5: sumar *movimiento invertido* y *sobrecarga* (los modificadores ya existen en `Modifiers.POOL`).
- [ ] Exportar build de la v0.9 (modo niveles) cuando el equipo lo pida.
- [ ] Probar a mano los 3 niveles con jugadores reales y ajustar `resources/levels/*.tres`.
- [x] Soporte de mando (v0.12). - [ ] Remapeo de teclas y de mandos en Ajustes (hoy fijo: mando 0 = J1, mando 1 = J2).
- [ ] Reemplazar la hoja grande del menú por la ilustración final (`scripts/ui/desk_background.gd`, objeto `sheet`).

## Arte y sonido (responsable: Juan Martin)
- [ ] Sprites reales: jugadores, empleados, máquinas, escritorios, papeles (hoy son formas dibujadas por código).
- [ ] Audio real: música (tranquila + más tensa con poca paciencia), ambiente de oficina, sonidos por máquina, pasos, voces cortas. Los sonidos actuales son sintéticos (`Sfx`).
- [ ] Ícono, metadatos del `.exe` (hace falta `rcedit`) y pantalla de arranque.

## Mecánicas y diseño (ideas listadas con el equipo)
- [ ] **Cooperación real:** ayuda opcional (uno sostiene mientras el otro repara), acción sincronizada en averías especiales, rescate de tarea, marcar "voy a esta máquina".
- [ ] Más tipos de falla por máquina (atasco, sobrecalentamiento, fuga) con minijuegos propios.
- [ ] Más minijuegos (cables por color, llave con ritmo, trazar un camino…). El equipo dijo "después seguimos con ese apartado".
- [ ] Empleados con personalidad (impaciente, glotón, desastre, jefe).
- [ ] Modificadores: apagón parcial, sirena, hora pico.
- [ ] Power-ups, mejoras entre rondas, eventos raros (inspector).
- [ ] Selector de dificultad y modo diario.
- [ ] Más mapas / mapa asimétrico por nivel.
- [ ] Más "jugo": humo/chispas más variados, animaciones de caminar y sentarse, papeles que rebotan, cambios de luz, transiciones con hoja que cruza la pantalla, números que suben en la pantalla final.
- [ ] Tutorial sin texto más completo y señales de urgencia fuera de pantalla.
- [ ] Accesibilidad: modo daltónico, reducir movimiento.

## Deuda técnica / limpieza
- [ ] Borrar `scripts/ui/ui_kit.gd` (ya no se usa) y `scenes/main.tscn` (sin uso; el editor lo recrea).
- [ ] Medir rendimiento en una PC más débil.
- [ ] Versionar el archivo de guardado (por si cambia el formato).
- [ ] Ampliar pruebas automáticas con cada mecánica nueva.

## Feedback recibido y cómo se resolvió
| Feedback | Resolución |
|---|---|
| Minijuegos se superponen con 2 jugadores | Panel sobre cada jugador con reubicación automática (v0.1). |
| Curva muy agresiva / repetitivo | Tiempos más lentos, fases, ritmo por minuto (v0.1–v0.5). |
| Curva muy lenta, poco caos | Más modificadores y averías, curva más rápida (v0.4). |
| La interfaz parece hecha con IA | Estilo Flash 2000s propio, menús asimétricos, fuentes y paneles de papel (v0.6). |
| Los jugadores se quedan cada uno en su mitad / campean la máquina cercana | Sesgo del director, papeles lejanos (v0.9); v0.9.12: 6 máquinas en el infinito, lugares por nivel y mesas por cuadrante. |
