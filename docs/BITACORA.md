# Bitácora de charlas — Office Together

Resumen, con fecha, de lo que cada integrante va hablando con su Claude: qué pidió, qué se decidió, por qué y
qué quedó abierto. Sirve para que otro integrante baje el repo, le diga a su Claude *"leé `docs/BITACORA.md`"* y
siga sin haber visto el chat.

- **Qué va acá:** pedidos, decisiones, ideas descartadas, dudas abiertas. El detalle técnico va en `CHANGELOG.md`, las reglas del juego en `CONTEXTO.md` y las tareas en `PENDIENTES.md`.
- **Cómo se escribe:** una entrada por día y persona, lo más nuevo **arriba**, con quién habló y en qué rama. Es un resumen, no una transcripción.
- **El repo es público:** nada de datos personales, contraseñas ni charlas ajenas al juego.
- Las entradas viejas cuentan lo que se pensaba ese día. Si contradicen a una más nueva, vale la más nueva.

---

## Dónde estamos (actualizado: 29/12/2026)
- `main` tiene la **v0.12** (soporte de mandos).
- Los cambios de Lautaro están en GitHub en la rama `local/modos-nuevos-l6eu2t`, **a prueba y sin pasar a `main`**: íconos de modo, corte de luz, esponja, cables y servidor de a dos.
- **Falta:** que los prueben personas (y con mandos) y decidir qué queda.

---

## 29/12/2026 — Ham Austin
- **Contexto:** pidió que su Claude lea siempre la bitácora antes de trabajar y le pasó el instructivo del equipo. Se leyó la rama `local/modos-nuevos-l6eu2t` sin cambiar el juego.
- **Probar lo nuevo:** pidió una guía para abrir la rama en Godot 4.7.2. Se le pasaron los pasos; **todavía no contó resultados**.

## 29/12/2026 — Lautaro
- **Cables, cambio de mecánica:** pidió que el juego vaya dando los cables de arriba hacia abajo y que uno solo mueva la punta, sin apretar nada. Hecho: se conecta sola al llegar al enchufe de su color. Se le mandó un gif; **todavía no dijo si quedó como quería**.
- **Duda abierta:** así no se puede fallar, y los bots lo resuelven en menos de 4 segundos. Se propuso sumar un tiempo límite si resulta muy fácil; sin decidir.
- **Descripción del juego:** pidió un texto completo (modos, controles, música, HUD) para pegar en un documento de Google. Describe la versión de esta rama, no la de `main`.
- **Trabajar entre varios:** preguntó si otra cuenta de Claude podía escribir en el mismo chat. No se puede; cada uno usa su Claude sobre el repo, en ramas separadas.
- **Sesión en la nube:** el chat pasó de su PC a la nube para seguirlo desde otros dispositivos. Ahí no está instalado Godot ni están los zips de `backups/`.
- **Esta bitácora:** pidió llevar registro de las charlas en el repo para que el resto del equipo tenga el contexto y no solo los cambios.
- **Subida a GitHub:** autorizó subir la rama aparte con la bitácora y los cambios del juego, para que el equipo pueda verlos y probarlos. `main` no se toca.
- **Instructivo para el equipo:** pidió un archivo para que cada compañero se lo pase a su Claude, con el contexto de la bitácora y cómo bajar la rama, leerla y escribir en ella. Se le entregó por el chat. Propuesta: cada uno trabaja en su propia rama y después se juntan.

## 28/12/2026 — Lautaro
- **Punto de partida:** había hecho cambios que perdió al formatear la PC y pidió rehacerlos a partir de su descripción: íconos en los modos, 1 contra 1 con pantalla dividida, sabotaje, corte de luz tipo Among Us, limpiar con esponja, reparar cables y una máquina que se arregla entre los dos. Se rehízo todo.
- **No subir todavía:** pidió dejarlo fuera de GitHub hasta probarlo con amigos, por si había que sacar algo.
- **Descartados el mismo día:** pidió sacar primero el **sabotaje** y después el **1 contra 1**. Quedan solo infinito y niveles.
- **Decidido por Claude, a validar:** el corte de luz y el servidor aparecen solo en el infinito; la esponja y los cables, también en los niveles.
- **Duda abierta:** Lautaro cree que la versión perdida tenía algo más, pero no se acuerda qué.
