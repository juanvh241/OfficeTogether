# Backups: cómo guardar y cómo volver atrás

Cada cambio importante del proyecto tiene un **backup numerado** para poder deshacerlo. Hay dos capas,
que se crean juntas con un solo comando:

1. **Un `.zip` con el código y los recursos** en `backups/` (sin la caché de Godot ni las builds). Pesa unos cientos de KB.
2. **Un commit y una etiqueta en un git local** (`backup-0001`, `backup-0002`, …). Sirve para ver exactamente qué cambió entre dos puntos.

La lista legible está en `backups/INDEX.md` (número, fecha, mensaje, archivo, commit).

## Crear un backup
Desde la carpeta del proyecto (PowerShell):

```powershell
powershell -ExecutionPolicy Bypass -File tools\backup.ps1 -Message "antes: sumar nivel 4"
```

Costumbre del proyecto: **uno antes** de empezar un cambio (`antes: …`) y **uno después** de terminarlo y probarlo (`después: …`). Así siempre hay un punto limpio al que volver.

## Ver los backups
```powershell
powershell -ExecutionPolicy Bypass -File tools\restore.ps1 -List
```

## Volver atrás

**Opción A — mirar un backup sin tocar nada (la más segura):**
```powershell
powershell -ExecutionPolicy Bypass -File tools\restore.ps1 -Number 3
```
Extrae el backup 3 en `restored\0003\`. Se puede abrir esa carpeta como proyecto en Godot o copiar archivos sueltos.

**Opción B — volver el proyecto entero a ese estado:**
```powershell
powershell -ExecutionPolicy Bypass -File tools\restore.ps1 -Number 3 -InPlace
```
Antes de pisar nada hace **un backup de seguridad del estado actual**, y al terminar crea otro que dice "restaurado al estado del backup 0003". Después: cerrar Godot y reabrir el proyecto (o *Proyecto → Recargar proyecto actual*). Todo lo que se hizo después del backup elegido se pierde del proyecto, **pero queda en el backup de seguridad**, así que siempre se puede ir "hacia adelante" de nuevo.

**Opción C — con git (para recuperar un solo archivo o ver diferencias):**
```powershell
git log --oneline                            # historial
git diff backup-0002 backup-0003 --stat      # qué cambió entre dos backups
git show backup-0003:scripts/gameplay/hud.gd # ver un archivo como estaba
git checkout backup-0003 -- scripts/gameplay/hud.gd   # recuperar solo ese archivo
```

## Qué incluye y qué no
- Incluye: `assets/`, `docs/`, `resources/`, `scenes/`, `scripts/`, `tools/`, `project.godot`, `export_presets.cfg`, `CLAUDE.md`, `README.md` y archivos de configuración.
- No incluye: `.godot/` (caché que Godot regenera), `build/` (las builds ya tienen sus propios zips), `backups/`, `restored/` y `.git/`.

## Consejos
- Los backups viven en la misma carpeta que el proyecto (OneDrive los sincroniza). Para una copia extra, copiá `backups\` a otro lado de vez en cuando.
- Si OneDrive se queja por `.git`, no pasa nada: los `.zip` son la copia principal.
- Después de restaurar, si Godot muestra errores de clases o autoloads, recargar el proyecto.
