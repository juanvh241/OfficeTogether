# Office Together

Arcade cooperativo 2D para dos jugadores en el mismo teclado: mantené una oficina funcionando reparando
máquinas y limpiando lo que ensucian, antes de que los empleados pierdan la paciencia.
Hecho en **Godot 4.7.2** para una game jam de 48 horas.

**Equipo:** Ham Austin (Producción y Game design) · Juan Martin Vianco (Arte y sonido) · Lautaro Perez (Producción y Game design)

## Jugar
Abrir la carpeta en Godot 4.7.2 y ejecutar (F5), o usar la build en `build/windows/OfficeTogether.exe`.
Controles: **J1** WASD + E (cancelar Q) · **J2** flechas + Enter (cancelar Retroceso) · Pausa Esc/P.
Mandos: mando 0 = J1, mando 1 = J2 (cruceta o stick izquierdo, A interactuar, B cancelar, Start pausa).
Modos: **infinito**, **niveles** (3 por ahora), **1 contra 1** (pantalla dividida) y **sabotaje**.

## Documentación
| Archivo | Contenido |
|---|---|
| `docs/CONTEXTO.md` | Todo el contexto del proyecto: reglas, arquitectura, decisiones, pruebas, trampas. Empezar acá. |
| `docs/CHANGELOG.md` | Historial de cambios versión por versión. |
| `docs/PENDIENTES.md` | Ideas y tareas que faltan. |
| `docs/BACKUPS.md` | Cómo crear backups y volver atrás. |

## Backups
```powershell
powershell -ExecutionPolicy Bypass -File tools\backup.ps1 -Message "antes: lo que voy a hacer"
powershell -ExecutionPolicy Bypass -File tools\restore.ps1 -List
```
