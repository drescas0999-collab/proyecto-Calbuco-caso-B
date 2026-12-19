# Resultado real de la consulta de similitud

- Ejecución 39 (carga): 4 documentos guardados en `conocimiento_caso_b`, cada uno con un vector de 3072 dimensiones generado con `gemini-embedding-2` y la clave propia de AI Studio.
- Ejecución 40 (consulta): 4 preguntas, cada una con su embedding real, y los 3 documentos más cercanos por distancia coseno.

| Pregunta | Documento más cercano | Distancia | Documento que elegiría una persona | ¿Coincide? |
|---|---|---|---|---|
| Llegó una factura de $650.000 del proveedor P-101. ¿Quién la aprueba y dónde queda registrada la decisión? | Umbral de aprobación y quién decide | 0.2142 | Umbral de aprobación y quién decide | Sí |
| La factura dice $500.000 + IVA. ¿Ese monto sirve para aprobarla? | Umbral de aprobación y quién decide | 0.2289 | Evidencia válida de un documento | No (queda 2.º) |
| Finanzas no ha respondido sobre la factura F-802 desde ayer. ¿Qué pasa con ese pendiente? | Seguimiento de un documento pendiente | 0.2699 | Seguimiento de un documento pendiente | Sí |
| ¿Cuál es el horario de atención de la bodega de Puerto Montt? | Umbral de aprobación y quién decide | 0.3872 | ninguno (pregunta fuera del tema) | No aplica |

## Lectura

- **El mecanismo funciona de punta a punta.** Se generó el embedding real de cada pregunta, la consulta devolvió los documentos ordenados por distancia y no hubo errores.
- **Pertinencia:** en 2 de las 3 preguntas del caso, el documento más cercano es el que elegiría una persona. En la pregunta del "$500.000 + IVA", el documento correcto (Evidencia válida) quedó segundo, a 0,0147 del primero (Umbral). Los dos hablan de $500.000, y por eso quedan casi a la misma distancia.
- **La pregunta fuera del tema quedó más lejos** que cualquier respuesta correcta: 0,3872, contra 0,21 a 0,27 de las preguntas del caso. Esa diferencia sirve para fijar el umbral de derivación de la Dimensión 4. Un valor razonable para empezar es **0,33**, que hay que calibrar con más preguntas.
- Con solo 4 documentos y 4 preguntas, la muestra es pequeña. Estos números orientan, pero no son una medición de calidad.
