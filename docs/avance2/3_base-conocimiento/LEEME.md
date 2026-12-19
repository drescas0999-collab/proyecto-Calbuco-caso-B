# 3. Base de conocimiento · Caso B Calbuco

**Qué es:** cuatro documentos cortos del proceso del caso B, guardados con su vector en pgvector, para que el agente responda con las reglas de Calbuco y no con suposiciones.

## Documentos

1. **Umbral de aprobación y quién decide** (94 palabras)
2. **Evidencia válida de un documento** (125 palabras)
3. **Seguimiento de un documento pendiente** (105 palabras)
4. **Motivos de Contingencia y quién los revisa** (99 palabras)

Los cuatro salen de la ficha del caso B y del diseño TO-BE v2. El de motivos de Contingencia responde a la recomendación del Avance 1 de llevar esos motivos a documentos para el asistente.

## Cómo se construyó

- **Servicio:** pgvector del laboratorio (`compose.pgvector.yaml`, imagen `pgvector/pgvector:pg17`). Usa la base `conocimiento` y la extensión `vector` 1.0.0.
- **Embeddings:** reales, con `gemini-embedding-2` y la clave propia de AI Studio, de 3072 dimensiones. Cada documento se envía como `title: {título} | text: {texto}` y cada pregunta como `task: search result | query: {pregunta}`, que es el formato que recomienda Google para búsquedas con este modelo.
- **Tabla:** `conocimiento_caso_b`; el script está en `sql/01_crear_extension_y_tabla.sql`.
- **Carga:** workflow «Calbuco Caso B - Base de conocimiento (carga)», ejecución 39. Los 4 documentos quedaron guardados con vectores de 3072 dimensiones.
- **Consulta:** workflow «Calbuco Caso B - Consulta de similitud (prueba)», ejecución 40. El SQL con el resultado real está en `sql/03_consulta_similitud.sql`.

## Qué se verificó y qué no

- **Mecanismo:** funciona de punta a punta, con embeddings reales, la consulta en pgvector y el orden por distancia.
- **Pertinencia:** con embeddings reales sí se puede evaluar. En 2 de las 3 preguntas del caso, el primer documento es el correcto. En la tercera, el correcto quedó segundo, a 0,0147. La pregunta fuera del tema quedó más lejos (0,3872) que todas las del caso (0,21 a 0,27). El detalle está en `resultados/consulta-similitud-resultado.md`.

## Credenciales que usan los workflows

- Postgres **Calbuco pgvector (laboratorio)**: host `pgvector`, puerto 5432, base `conocimiento`, usuario `rag`.
- Header Auth **Calbuco Gemini clave (AI Studio)**: Name `x-goog-api-key`. Los .json no traen la clave.

## Conexión con el agente en el workflow integrado

En `Claudio_Casneur_AgenteAvance2.json` (raíz de la entrega), cada correo pasa por la base antes de llegar al agente:

1. **Embedding de la pregunta:** el asunto y el texto del correo se envían a `gemini-embedding-2` con el formato `task: search result | query: …`.
2. **Buscar en la base de conocimiento:** es la misma consulta de similitud de `sql/03_consulta_similitud.sql`. Devuelve el documento más cercano y su distancia.
3. **¿Distancia mayor al umbral?:** si la distancia supera 0,39, el caso se deriva a una persona (Dimensión 4). Si no, el título y el texto del documento entran al mensaje del agente, entre las etiquetas `<conocimiento>`.

**Evidencia:**

- `evidencias/27_A1_documento_de_la_base_en_el_prompt_ej89.jpg`: en la ejecución 89 (aviso F-941) el documento recuperado aparece dentro del prompt que recibió Gemini.
- `evidencias/26_A1_agente_recibe_pdf_ej89.jpg`: el mismo agente recibe el PDF adjunto.

## Medición de distancias con los correos reales de prueba (ejecución 54)

Para fijar el umbral del workflow integrado se midieron 31 distancias reales con correos completos, no con preguntas largas. El detalle está en `resultados/medicion_distancias_ejecucion_54.txt` y en la captura `evidencias/19_medicion_distancias_31_correos.jpg`.

| Grupo | Distancia al documento más cercano |
|---|---|
| Correos del caso B: avisos, consultas y respuesta de Finanzas (15) | 0,2608 a 0,3830 |
| Correos fuera de tema (4) | 0,3991 a 0,4337 |

**Qué muestra la medición:**

- El umbral inicial de 0,33 (`resultados/consulta-similitud-resultado.md`) se había calibrado con preguntas largas y derivaba avisos normales: A1 quedó a 0,376. Por eso el workflow integrado usa 0,39.
- El mecanismo de consulta funciona con datos reales.
- La pertinencia del documento recuperado depende del embedding: los dos grupos quedaron separados por solo 0,016.
