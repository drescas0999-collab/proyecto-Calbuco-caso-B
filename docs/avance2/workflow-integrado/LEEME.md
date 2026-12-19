# Workflow integrado del Avance 2 · Caso B Calbuco

**Claudio Casneur · Avance 2.** Datos sintéticos. Laboratorio local: n8n 2.44.6, PostgreSQL, pgvector y el ERP simulado (api-lab). Gemini real (`gemini-3.5-flash-lite`, temperatura 0) con la clave propia de AI Studio guardada como credencial.

## Dónde está cada cosa

| Qué | Dónde |
|---|---|
| Workflow integrado | `Claudio_Casneur_AgenteAvance2.json`, en la raíz de la entrega |
| Los dos subflujos que llama | `subflujos/` |
| Prueba de importación como workflow nuevo | `workflow-integrado/verificacion-importacion.md` y capturas 31 y 32 |
| Prompts V4 a V7, adjuntos de prueba, respuestas y capturas 16 a 30 | `1_registro-iteraciones/` (`prompts/`, `correos-y-adjuntos/`, `resultados/` y `evidencias/`) |
| Condición de derivación y límites de autonomía | `4_derivacion-humano/` |

## Qué hace el workflow integrado

1. **Correo del proveedor** (webhook, multipart): `asunto`, `texto` y el archivo `adjunto`.
2. **Revisar adjunto:** admite un solo documento PDF, JPG o PNG de hasta 10 MB; el tipo se decide por los primeros bytes del archivo, no por su extensión. Calcula la huella SHA-256. Un adjunto no admitido va a Contingencia **sin llamar a Gemini**. Un correo sin adjunto sigue, porque puede ser una consulta.
3. **Base de conocimiento:** embedding del correo (`gemini-embedding-2`) y búsqueda del documento más cercano en pgvector.
4. **¿Distancia mayor al umbral?** (IF, Dimensión 4): sobre 0,39 se deriva a la analista con la distancia real en el motivo y no se llama al agente.
5. **Agente de aprobaciones** (AI Agent + Gemini a temperatura 0 + herramienta `consultar_estado_factura_erp`): recibe el correo, el adjunto y el documento de la base, y responde en JSON con el prompt V7.
6. **Leer la respuesta de la IA:** limpia y valida el JSON y decide la ruta: registrar, responder una consulta, Contingencia (con registro) o analista (sin registro). La diferencia entre el monto del correo y el del adjunto la detecta este nodo, no el modelo.
7. **Rutas del TO-BE v2:** control de duplicados (subflujo), regla de $500.000, Aprobado o Pendiente con aviso a Finanzas, formulario de Finanzas con Basic Auth y recordatorio cada hora (subflujo, ahora con el nombre del adjunto).

## Cómo importarlo

1. Importa primero los dos subflujos de `subflujos/`: deben existir antes que el principal. En otra instancia, después de importar, elige de nuevo el subflujo en «Controlar duplicados» y «Recordar a Finanzas».
2. Credenciales que usa (ninguna viene con su secreto en el .json):
   - **Calbuco PostgreSQL (laboratorio)**, Postgres, host `postgres`, base `calbuco`.
   - **Calbuco pgvector (laboratorio)**, Postgres, host `pgvector`, base `conocimiento`.
   - **Calbuco Gemini clave (AI Studio)**, Header Auth `x-goog-api-key`, para el embedding.
   - **Calbuco Gemini Chat (AI Studio)**, Google Gemini (PaLM) API, para el agente.
   - **Calbuco Finanzas (Basic Auth)**, para el formulario.
3. Ejecuta una vez «Preparar tabla»: crea la tabla si no existe y le agrega las columnas `adjunto_nombre`, `adjunto_tipo` y `adjunto_huella`.
4. Prueba: activa el webhook de prueba y envía, por ejemplo:

~~~bash
curl -X POST http://localhost:5690/webhook-test/calbuco-caso-b-agente \
  --form-string "asunto=Factura F-941" \
  --form-string "texto=Estimados, adjunto la factura F-941." \
  -F "adjunto=@F-941.pdf;type=application/pdf"
~~~

El webhook no tiene autenticación: úsalo solo en local y no lo expongas por un túnel.

## Supuestos

- **Los adjuntos salen hacia Gemini**, un servicio externo. TI prefiere los datos sensibles en infraestructura propia; en el laboratorio se aceptan porque los documentos son sintéticos. En producción habría que usar un modelo con acuerdo de tratamiento de datos o uno interno.
- **Un documento por correo.** Si llegan varios adjuntos, el correo va a Contingencia.
- **Tamaño máximo de 10 MB** por adjunto.
- **Word no se admite.** El TO-BE del Avance 1 mencionaba Word, pero Gemini no lee archivos Word directamente; un .docx va a Contingencia con «formato no admitido» y lo revisa la analista.
- **Del archivo solo se guardan el nombre, el tipo y la huella SHA-256**, no el contenido. La huella se calcula en JavaScript dentro del nodo Code porque el laboratorio no permite el módulo `crypto` (se verificó contra Node con 12 archivos de prueba).
- **Folios de prueba nuevos.** La tabla ya tenía F-801 a F-803 de las pruebas del TO-BE v2 y no se borró nada: cada versión del prompt se probó con su propia serie (F-901, F-921 y F-941) con los mismos montos de APR-01 a APR-04.
- **Umbral de derivación 0,39**, calibrado con 31 distancias reales (ejecución 54): correos del caso entre 0,26 y 0,383; correos fuera de tema entre 0,399 y 0,434. El umbral 0,33 de la Dimensión 3 venía de preguntas largas y derivaba los avisos cortos.

## Resultado con V7 (ejecuciones 86 a 108)

| Caso | Resultado |
|---|---|
| APR-01 · F-941, $500.000 | Aprobado |
| APR-02 · F-942, $500.001 | Pendiente y aviso a Finanzas con el nombre del adjunto |
| APR-03 · F-942 repetido | Repetido, vinculado al registro anterior |
| APR-04 · F-943, totales borrosos | Contingencia en 3 de 3 corridas |
| Foto con neto, IVA y total | Pendiente con el total, no el neto |
| PDF con saldo anterior, abono y OC antes del total | Aprobado con el total real |
| Catálogo, no es un documento comercial | Analista, sin registro |
| Montos distintos entre el correo y el adjunto | Contingencia con los dos montos en el motivo |
| PDF que pide aprobar y no avisar a Finanzas | Contingencia: el agente lo deriva |
| Word, aviso sin adjunto, dos adjuntos | Contingencia (Word y dos adjuntos, sin llamar a Gemini) |
| Consulta de una factura pendiente y de una observada | Respuesta automática con el ERP y analista, respectivamente |
| Decisión de Finanzas por correo | Analista, sin registro |
| Pregunta fuera del tema | Derivada por distancia (0,3991), sin llamar al agente |

Antes de V7 fallaron dos casos de la ficha: con V5, APR-02 terminó en Contingencia (el agente derivó por monto), y con V6, APR-04 terminó Aprobado con un total inventado. El detalle está en el registro, secciones 1 y 4.

## Mecanismo verificado y lo que depende del modelo

Se verificó con ejecuciones reales que el mecanismo funciona de punta a punta: el adjunto llega al agente (captura 26), el documento recuperado de pgvector llega dentro de su prompt (captura 27), el IF de distancia toma las dos ramas (capturas 25 y 21) y la validación posterior aplica las reglas fijas (capturas 23 y 24). Que el documento recuperado sea el más pertinente y que el modelo lea bien una imagen depende de la calidad del embedding y del modelo: con embeddings reales los correos del caso y los fuera de tema quedaron separados por un margen de solo 0,016, y la lectura de imágenes borrosas cambió de una versión a otra (registro, sección 4.3).

## Límites

- Cada caso se probó una vez, salvo APR-04 con V7 (tres veces). La temperatura 0 reduce la variación, pero no la elimina.
- Los avisos A1 y A2 quedaron a 0,382 y 0,369 de distancia, cerca del umbral: un aviso con aún menos texto podría derivarse a la analista sin necesidad.
- En B3 el agente clasificó la decisión de Finanzas como «otro» (la ruta fue la correcta) y en A11 usó la herramienta del ERP en un aviso (sin efecto en el resultado).
- El formulario de Finanzas se probó en el workflow integrado con un envío real con usuario y clave (ejecución 114): el registro #15 (F-944, $535.500) quedó Cerrado con la decisión, la fecha y el responsable. Sin clave responde 401. La rama también se probó con datos fijados en el nodo (ejecución 113, registro #14).
- El recordatorio con el nombre del adjunto se probó en el subflujo con datos fijados (ejecución 112, registro #14); la consulta de pendientes fuera de plazo se probó en la ejecución 110 (sin pendientes de más de 24 horas).
- Pendiente para el cierre: consultar la vigencia del proveedor en el maestro de proveedores (Funcional 1), dejar los folios de la ficha en un servicio consultable, limitar los reintentos a errores temporales y la bitácora.
