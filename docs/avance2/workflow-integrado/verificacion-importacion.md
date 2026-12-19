# Prueba de importación del workflow integrado

Fecha: 15-12-2026. n8n 2.44.6 del laboratorio (Docker, localhost:5690).

## Qué se hizo

1. Se abrió un workflow nuevo y vacío en n8n.
2. Se importó el archivo `Claudio_Casneur_AgenteAvance2.json` de esta entrega con **Import from File**, sin cambios.
3. Se revisó la copia importada en el editor.
4. La copia se renombró «Claudio_Casneur_AgenteAvance2 (prueba de importación)» y se archivó al terminar. Así no queda un segundo workflow con el mismo webhook.

## Resultado

| Revisión | Archivo | Copia importada |
|---|---|---|
| Nombre | Claudio_Casneur_AgenteAvance2 | Claudio_Casneur_AgenteAvance2 |
| Nodos | 37 | 37 |
| Nodos con conexiones de salida | 23 | 23 |
| Nodos con advertencias (issues) | | 0 |
| Prompt del agente (V7) | 5.345 caracteres | 5.345 caracteres |
| El agente recibe PDF e imágenes | sí | sí |
| Condición de derivación | `distancia > 0.39` | `distancia > 0.39` |
| Condición de monto | `monto_total > 500000` | `monto_total > 500000` |
| Webhook | `calbuco-caso-b-agente` | `calbuco-caso-b-agente` |
| Formulario de Finanzas | Basic Auth | Basic Auth |
| Subflujo Controlar duplicados | lX7PAvlpnPbOOjkZ | lX7PAvlpnPbOOjkZ, reconocido con sus entradas folio y proveedor |
| Subflujo Recordar a Finanzas | 0Q39lM1J3tAOkPmp | 0Q39lM1J3tAOkPmp |

Las 10 referencias a credenciales apuntan a credenciales que existen en esta instancia:

- Postgres `calbuco`: 6 nodos.
- pgvector: 1 nodo.
- Gemini Header Auth (embeddings): 1 nodo.
- Gemini Chat (agente): 1 nodo.
- Basic Auth del formulario: 1 nodo.

El .json guarda solo el id y el nombre de cada credencial, nunca la clave.

**Conclusión: el workflow se importa sin errores desde el .json como workflow nuevo.**

## Cómo importarlo en otra instancia de n8n

En otra instancia los ids de credenciales y de subflujos no existen. Hay que hacer cuatro cosas:

1. Importar primero los dos subflujos de `subflujos/`.
2. Crear las credenciales que indica el README.
3. En los nodos «Controlar duplicados» y «Recordar a Finanzas», elegir el subflujo de la lista.
4. En cada nodo con credencial, elegir la credencial recién creada.

## Evidencias

- `evidencias/31 Workflow integrado importado desde el json como workflow nuevo.jpg`
- `evidencias/32 Copia importada reconoce el subflujo Controlar duplicados.jpg`
