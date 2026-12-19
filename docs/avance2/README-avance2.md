# Avance 2: Claudio Casneur

## Mi agente

Mi agente sirve a la analista de Adquisiciones y Cuentas por Pagar de Distribuidora Calbuco (caso B, datos sintéticos). Lee cada correo que llega con su adjunto y lo clasifica en aviso de documento, consulta de estado o respuesta de Finanzas. Según el caso, deja el documento registrado, lo deja pendiente para la Jefatura de Finanzas o lo deriva a una persona.

## Contenido de la entrega

1. **Registro de iteraciones**
   - Archivo: `1_registro-iteraciones/Claudio_Casneur_registro-iteraciones.md`.
   - Tiene 7 versiones del prompt. Cada versión indica el cambio, el principio aplicado y el efecto observado en ejecuciones reales con Gemini.
   - La versión más reciente es **V7**, la del agente que lee el adjunto. Es la que usa el workflow integrado.
   - En la misma carpeta están los prompts, los correos y adjuntos de prueba, los resultados, los 3 workflows de prueba y las capturas 01 a 30.

2. **Agente con herramienta**
   - Archivo: `2_agente-herramienta/Calbuco Caso B Agente con herramienta.json`.
   - La herramienta es un Code Tool, `consultar_estado_factura_erp`, que llama al **ERP simulado del laboratorio** (`GET http://api-lab:8080/api/v1/facturas`) y devuelve el proveedor, el monto y el estado de una factura.
   - Se probó con un dato real del ERP en la ejecución 41 (F-4503, «observada»). En el workflow integrado se usó en las ejecuciones 105 y 106.

3. **Base de conocimiento**
   - Cuatro documentos propios del caso B: «Umbral de aprobación y quién decide», «Evidencia válida de un documento», «Seguimiento de un documento pendiente» y «Motivos de Contingencia y quién los revisa».
   - Están en pgvector con vectores reales de 3072 dimensiones, generados con `gemini-embedding-2`.
   - Pregunta de ejemplo: «Llegó una factura de $650.000 del proveedor P-101. ¿Quién la aprueba y dónde queda registrada la decisión?». Devolvió «Umbral de aprobación y quién decide» a 0,2142 (ejecución 40).
   - La carpeta incluye el SQL de creación (`sql/01_crear_extension_y_tabla.sql`), la consulta con su resultado real y la medición de 31 distancias con los correos de prueba (ejecución 54).

4. **Derivación a humano**
   - Condición: el IF «¿Distancia mayor al umbral?» con `{{ $json.distancia }} > 0.39`. Si el correo no se parece a ningún documento de la base, va a la analista sin llamar al agente.
   - Protege la decisión de qué hacer con un correo que las reglas del caso B no cubren. Se verificó en la ejecución 108.
   - Reglas fijas después del agente derivan los avisos sin respaldo: montos distintos, documento ilegible, decisión de Finanzas por correo y factura observada en el ERP.
   - La aprobación sobre $500.000 la decide siempre la Jefatura de Finanzas en su formulario con usuario y clave. En la ejecución 114 se cerró el registro #15 con un envío real; sin clave, el formulario responde 401.
   - Todo está en `4_derivacion-humano/derivacion-y-limites.md`.

## Workflow integrado

`Claudio_Casneur_AgenteAvance2.json`, en la raíz. Conecta de punta a punta, en un solo flujo:

1. el correo con su adjunto (webhook);
2. el control del adjunto;
3. la consulta a la base de conocimiento (embedding y pgvector);
4. la condición de derivación;
5. el AI Agent con Gemini y la herramienta del ERP;
6. la validación de la respuesta;
7. el registro en PostgreSQL, el aviso y el formulario de Finanzas, y el recordatorio por plazo.

Se probó con 16 casos en las ejecuciones 86 a 108, y los 16 terminaron en la ruta esperada.

También se importó sin errores desde el .json como workflow nuevo, con 37 nodos, credenciales y subflujos reconocidos (`workflow-integrado/verificacion-importacion.md`). Necesita los dos subflujos de `subflujos/`. Su descripción completa está en `workflow-integrado/LEEME.md`.

## Simulador y servicios usados

- **ERP simulado del laboratorio (api-lab).** El proyecto no tiene una API propia, así que la herramienta usa esta ruta del laboratorio, como permite la guía. No es un ERP real. Se verificó que la herramienta:
  - recorre las páginas de `/api/v1/facturas` hasta encontrar el folio (F-4501 a F-4545);
  - devuelve el proveedor, el monto y el estado (pendiente, pagada u observada);
  - responde «no encontrado» si el folio no existe o no tiene el formato F-####.

  La clave del laboratorio iba en el código de la herramienta (en la entrega final pasó a la credencial «Calbuco ERP API Key»), como permite la actividad.
- **Gemini real** (`gemini-3.5-flash-lite` a temperatura 0 y `gemini-embedding-2`), con la clave propia de AI Studio guardada solo en credenciales de n8n.
- **PostgreSQL** (tabla `aprobaciones`) y **pgvector** (tabla `conocimiento_caso_b`) del laboratorio en Docker.
- **Simulados:**
  - la llegada del correo (un webhook que recibe el asunto, el texto y el adjunto);
  - los avisos a Finanzas y a la analista (nodos que arman el correo, pero no lo envían).

## Credenciales que hay que crear antes de importar

Ningún .json trae secretos.

| Credencial | Tipo | Uso |
|---|---|---|
| Calbuco PostgreSQL (laboratorio) | Postgres, host `postgres`, base `calbuco` | Registro de aprobaciones |
| Calbuco pgvector (laboratorio) | Postgres, host `pgvector`, base `conocimiento` | Base de conocimiento |
| Calbuco Gemini clave (AI Studio) | Header Auth, nombre `x-goog-api-key` | Embeddings |
| Calbuco Gemini Chat (AI Studio) | Google Gemini (PaLM) API | Modelo del agente |
| Calbuco Finanzas (Basic Auth) | Basic Auth | Formulario de decisión de Finanzas |

Orden recomendado:

1. Importar los dos subflujos.
2. Importar el workflow integrado.
3. Elegir de nuevo el subflujo en «Controlar duplicados» y «Recordar a Finanzas».
4. Elegir la credencial en cada nodo.
5. Ejecutar una vez «Preparar tabla».

## Supuestos

- **Gemini es un servicio externo.** TI prefiere los datos sensibles en infraestructura propia. En el laboratorio se acepta porque los documentos son sintéticos. En producción haría falta un modelo con acuerdo de tratamiento de datos o un modelo interno.
- **Un documento por correo.** Si llegan dos o más adjuntos, el correo va a Contingencia.
- **Tamaño máximo de 10 MB** por adjunto.
- **Word no se admite:** un .docx va a Contingencia con «formato no admitido», sin llamar a Gemini. Se admiten PDF, JPG y PNG.
- **Folios de prueba F-9xx:**
  - F-901 a F-908: comparación de versiones;
  - F-921 a F-928: V6 integrado;
  - F-941 a F-949: V7 integrado.

  Usan los mismos montos de APR-01 a APR-04. No se borró ningún registro anterior de la tabla.
- **Del adjunto solo se guardan** el nombre, el tipo y la huella SHA-256.
- **Umbral de derivación de 0,39**, calibrado con 31 distancias reales.

## Qué no pude completar

- **Correo real.** No se conectó un buzón: la entrada se simula con un webhook, y los avisos a Finanzas y a la analista no se envían.
- **Margen del umbral.** Entre los correos del caso y los fuera de tema hay solo 0,016. Con correos reales habría que volver a medirlo.
- **Quedan para el cierre:**
  - la vigencia del proveedor en el maestro de proveedores (Funcional 1);
  - la prueba de Error 2 (servicio de registro no disponible);
  - limitar los reintentos a errores temporales;
  - la bitácora del recorrido.
