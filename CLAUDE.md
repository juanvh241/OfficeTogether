# Office Together — instrucciones para Claude Code

Juego cooperativo 2D de dos jugadores en Godot 4.7.2 (game jam de 48 h). **Antes de hacer nada, leé `docs/CONTEXTO.md`**
(arquitectura, decisiones del equipo, trampas conocidas). El historial está en `docs/CHANGELOG.md`, las ideas en
`docs/PENDIENTES.md` y la guía de backups en `docs/BACKUPS.md`.

## Flujo de trabajo obligatorio para cada cambio
1. **Backup antes:** `powershell -ExecutionPolicy Bypass -File tools\backup.ps1 -Message "antes: <qué voy a hacer>"`
2. Hacer el cambio (tipado estricto, textos vía `Lang.t()` en ES/EN/PT, estilo visual de `UIStyle`/`GameDraw`).
3. **Probar:** importar (`--import`) y correr las baterías relevantes de `scenes/dev/` (ver `docs/CONTEXTO.md` §10). Si algo falla, arreglarlo; no dar por terminado con pruebas rojas.
4. **Documentar:** agregar la entrada arriba en `docs/CHANGELOG.md` (qué, por qué/decisión del equipo, verificación, archivos). Si cambia la arquitectura, un modo o una regla, actualizar `docs/CONTEXTO.md`. Mover/marcar lo resuelto en `docs/PENDIENTES.md`.
5. **Backup después:** `tools\backup.ps1 -Message "después: <qué quedó>"`.

Volver atrás: `tools\restore.ps1 -List` / `-Number N [-InPlace]` (ver `docs/BACKUPS.md`).

## Reglas del equipo
- **Bitácora:** al empezar, leé `docs/BITACORA.md` (qué se habló en los chats de cada integrante). Al cerrar cada tarea o charla con pedidos, decisiones o dudas, sumá el resumen con fecha y autor en la entrada del día (lo más nuevo arriba), actualizá "Dónde estamos" y commitealo. El repo es público: sin datos personales.
- Hablar en español rioplatense (voseo) y avisar con claridad qué se probó y qué no.
- **No exportar builds** salvo que el equipo lo pida. Cuando se pida, usar el comando de `docs/CONTEXTO.md` §11 y guardar el zip en `build/`.
- No tocar el récord/ajustes reales: las pruebas usan `Game.persist_enabled = false`.
- Cambios de balance en `resources/tuning.tres` / `resources/levels/*.tres`, no en el código (ojo: `make_levels.gd` pisa los niveles).
- Lo estructural nuevo (clases, autoloads) puede requerir que el equipo haga *Proyecto → Recargar proyecto actual* en el editor: avisarlo.

## Comandos útiles
```powershell
$g = "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe"
& $g --headless --path . --import --quit
& $g --headless --fixed-fps 60 --path . res://scenes/dev/smoke_test.tscn      # también ui_test, level_test, employee_test, fuzz_test
```
