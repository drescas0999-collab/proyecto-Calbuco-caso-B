# Checklist «demo lista» · Calbuco caso B (ngrok)

Herramienta de túnel: **ngrok** con dominio de desarrollo fijo `coeditor-undocked-spindle.ngrok-free.dev`, que no cambia entre sesiones.

Cada ítem se marca solo después de verificarlo con una acción real. La columna del lunes se completa el mismo día de la demo, antes de presentar.

| # | Ítem | Acción que lo verifica | 19-12 (cierre de pruebas) | 21-12 (día de la demo) |
|---|---|---|---|---|
| 1 | Instancia de Docker levantada | `docker ps` muestra `n8n`, `postgres`, `api-lab` y `pgvector` en marcha | Logrado: n8n, postgres, pgvector y api-lab respondieron en las 7 pruebas (el `.bat` muestra `docker ps`) | ☐ |
| 2 | Workflow principal publicado, no solo guardado | En n8n, «Claudio_Casneur_AgenteAvance2» aparece como publicado, igual que los 4 subflujos y el Error Workflow | Logrado: la API de n8n muestra publicados el principal, los 4 subflujos y el Error Workflow | ☐ |
| 3 | Túnel iniciado y dirección pública confirmada | La ventana de ngrok muestra `Session Status online` y `Forwarding https://coeditor-undocked-spindle.ngrok-free.dev -> http://localhost:5690` | Logrado: `https://coeditor-undocked-spindle.ngrok-free.dev/healthz` → `{"status":"ok"}`; inspector de ngrok «online» | ☐ |
| 4 | Variables de entorno aplicadas | `URL_PUBLICA` en `.env`, aplicada con `docker compose -f compose.yaml -f compose.pgvector.yaml -f compose.tunel.yaml up -d`; el nodo Webhook muestra la URL de producción con el dominio de ngrok | Logrado: n8n anuncia `https://coeditor-undocked-spindle.ngrok-free.dev/` como base de webhooks | ☐ |
| 5 | Prueba real desde Postman contra la dirección pública | `POST https://coeditor-undocked-spindle.ngrok-free.dev/webhook/calbuco-caso-b-agente` sin token → 403 y con token → 200 | Logrado con peticiones reales a la URL pública: sin token 403, token equivocado 403, con token 200 (capturas 08a y 08b). Se repite en Postman el lunes | ☐ |

## Arranque del lunes, en orden

1. Encender el notebook y abrir Docker Desktop. Esperar a que el motor esté en marcha.
2. En PowerShell, en `C:\Users\Dres999\Desktop\laborario n8n`:
   ```
   docker compose -f compose.yaml -f compose.pgvector.yaml -f compose.tunel.yaml up -d
   docker ps
   ```
3. En otra ventana de PowerShell, que queda abierta durante la demo:
   ```
   ngrok http --url=coeditor-undocked-spindle.ngrok-free.dev 5690
   ```
4. Abrir `http://localhost:5690` y revisar que los 6 workflows del proyecto estén publicados.
5. En Postman, correr «S1 Sin token» (403) y «Consulta F-4504» (200).
6. Marcar la columna del 21-12.

**Si el túnel deja de responder:** revisar `docker ps`. Si los contenedores están bien, cerrar solo la ventana de ngrok y volver a abrirla con el mismo comando; el dominio no cambia.

**Plan B:** si ngrok no conecta por un problema de red, presentar contra `http://localhost:5690/webhook/calbuco-caso-b-agente` (mismo token) y dejar anotado aquí que la exposición pública falló ese día por una causa puntual.
