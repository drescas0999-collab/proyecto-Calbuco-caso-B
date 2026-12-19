# Informe · Dimensión 3: Base de conocimiento propia

**Avance 2 · Caso B Calbuco: seguimiento de aprobaciones pendientes de Finanzas (datos sintéticos)**

## 1. Qué pide la dimensión

La dimensión pide entre dos y cinco documentos cortos del dominio propio, con vectores reales generados contra un endpoint de embeddings y guardados en una tabla vectorial. También pide el script SQL de creación de la tabla y una consulta de similitud con un resultado real.

## 2. Qué se construyó

**Documentos.** Son cuatro textos cortos del proceso del caso B, escritos a partir de la ficha del caso y del diseño TO-BE v2:

| Documento | Palabras | Qué responde |
|---|---|---|
| Umbral de aprobación y quién decide | 94 | Qué monto se aprueba sin Finanzas, cuál queda Pendiente para la Jefatura de Finanzas y dónde se registra la decisión |
| Evidencia válida de un documento | 125 | Qué datos debe traer un documento válido, de dónde se toman y qué monto vale como total |
| Seguimiento de un documento pendiente | 105 | Recordatorios cada 24 horas, correos repetidos sobre el mismo folio y qué se informa ante una consulta |
| Motivos de Contingencia y quién los revisa | 99 | Cuándo un documento queda en Contingencia y quién lo revisa |

El cuarto documento responde a la retroalimentación del Avance 1, que recomendaba llevar los motivos de Contingencia a documentos para el asistente. Los cuatro están reunidos en `documentos/documentos-base-de-conocimiento.pdf`, con el mismo texto que se guardó en la base.

**Tabla vectorial.** Se usó el servicio pgvector del laboratorio (imagen `pgvector/pgvector:pg17`, base `conocimiento`, extensión `vector`). La tabla `conocimiento_caso_b` guarda el título, el texto, el vector de 3072 dimensiones, el modelo y la fecha de carga. El script con `CREATE EXTENSION` y `CREATE TABLE` está en `sql/01_crear_extension_y_tabla.sql`.

**Embeddings reales.** Se generaron con `gemini-embedding-2` y la clave propia de AI Studio. Cada documento se envía como `title: {título} | text: {texto}` y cada pregunta como `task: search result | query: {pregunta}`, el formato que recomienda Google para búsquedas con este modelo.

**Carga y consulta.**

- **Carga:** el workflow «Base de conocimiento (carga)» guardó los 4 documentos con sus vectores (ejecución 39).
- **Consulta:** el workflow «Consulta de similitud (prueba)» genera el vector de la pregunta y ordena los documentos por distancia coseno (`embedding <=> vector`). Una distancia menor indica un documento más parecido (ejecución 40).

## 3. Resultado real de la consulta (ejecución 40)

| Pregunta | Documento más cercano | Distancia | ¿Es el que elegiría una persona? |
|---|---|---|---|
| Llegó una factura de $650.000 del proveedor P-101. ¿Quién la aprueba y dónde queda registrada la decisión? | Umbral de aprobación y quién decide | 0,2142 | Sí |
| La factura dice $500.000 + IVA. ¿Ese monto sirve para aprobarla? | Umbral de aprobación y quién decide | 0,2289 | No: el correcto, «Evidencia válida», quedó segundo, a 0,0147 |
| Finanzas no ha respondido sobre la factura F-802 desde ayer. ¿Qué pasa con ese pendiente? | Seguimiento de un documento pendiente | 0,2699 | Sí |
| ¿Cuál es el horario de atención de la bodega de Puerto Montt? | Umbral de aprobación y quién decide | 0,3872 | No aplica: pregunta fuera del tema |

**Lectura de los resultados.**

- **El mecanismo funciona de punta a punta:** vectores reales, consulta en pgvector y documentos ordenados por distancia, sin errores.
- **Pertinencia:** en 2 de las 3 preguntas del caso, el primer documento es el correcto. En la tercera, los dos documentos hablan de $500.000 y quedan casi a la misma distancia.
- **Fuera del tema:** la pregunta ajena al caso quedó más lejos que todas las del caso. Esa diferencia sirve para la derivación de la Dimensión 4.

FIGURA: 3_base-conocimiento/evidencias/06 Documentos guardados en pgvector.jpg | Figura 1. Los 4 documentos guardados en pgvector con vectores de 3072 dimensiones (ejecución 39).

FIGURA: 3_base-conocimiento/evidencias/08 Resultado de la consulta preguntas 1 y 2.jpg | Figura 2. Resultado real de la consulta de similitud (ejecución 40).

## 4. Uso de la base en el workflow integrado

En el workflow integrado, cada correo pasa por la base antes de llegar al agente:

1. **Embedding de la pregunta:** el asunto y el texto del correo se convierten en un vector.
2. **Buscar en la base de conocimiento:** se ejecuta la misma consulta de similitud y se obtienen el documento más cercano y su distancia.
3. **¿Distancia mayor al umbral?:** si la distancia supera 0,39, el caso va a una persona. Si no, el título y el texto del documento entran al mensaje del agente entre las etiquetas `<conocimiento>`.

En la ejecución 89 (aviso F-941), el documento recuperado aparece dentro del prompt que recibió Gemini (figura 3).

**Calibración con correos reales (ejecución 54).** El primer umbral, 0,33, se había calibrado con preguntas largas y derivaba avisos normales: A1 quedó a 0,376. Por eso se midieron 31 distancias reales con los correos de prueba:

| Grupo | Distancia al documento más cercano |
|---|---|
| Correos del caso B: avisos, consultas y respuesta de Finanzas (15) | 0,2608 a 0,3830 |
| Correos fuera de tema: bodega, seminario, cambio de ejecutivo, postulación (4) | 0,3991 a 0,4337 |

Con esa medición, el umbral quedó en 0,39.

FIGURA: 3_base-conocimiento/evidencias/27_A1_documento_de_la_base_en_el_prompt_ej89.jpg | Figura 3. El documento recuperado de la base, dentro del mensaje que recibe el agente (ejecución 89).

## 5. Hallazgos y límites

- **La separación depende del embedding.** Entre los correos del caso y los fuera de tema hay un margen de solo 0,016. Con correos reales habría que volver a medirlo.
- **El documento de la base también influye en el modelo.** Con V6, la misma imagen borrosa se leyó bien sin el documento y mal con él: el agente inventó un total. V7 lo corrigió con una regla precisa sobre la línea TOTAL (Dimensión 1).
- **La muestra es pequeña:** 4 documentos y 4 preguntas en la prueba, y 19 correos en la calibración. Los números orientan, pero no son una medición de calidad.

## 6. Archivos de la carpeta

| Archivo o carpeta | Contenido |
|---|---|
| `sql/01_crear_extension_y_tabla.sql` | `CREATE EXTENSION` y `CREATE TABLE` de la tabla vectorial |
| `sql/02_insertar_documento.sql` | Inserción de cada documento con su vector |
| `sql/03_consulta_similitud.sql` | Consulta de similitud con el resultado real de la ejecución 40 |
| `documentos/documentos-base-de-conocimiento.pdf` | Los 4 documentos de la base |
| `workflows/` | Workflows de carga y de consulta |
| `resultados/` | Resultados de la carga (ejecución 39), de la consulta (ejecución 40) y de la medición de distancias (ejecución 54) |
| `LEEME.pdf` | Cómo se construyó la base y qué credenciales usa |
| `evidencias/` | Capturas 01 a 09 de la carga y la consulta, y 19, 26 y 27 del workflow integrado |
