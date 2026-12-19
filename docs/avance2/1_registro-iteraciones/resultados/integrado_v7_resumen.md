# Recorrido integrado con V7 (workflow Claudio_Casneur_AgenteAvance2)

15-12-2026, Gemini real (gemini-3.5-flash-lite, temperatura 0), umbral 0.39, folios F-941 a F-949.

| Caso | Ejecución | Distancia | Ruta | Resultado |
|---|---|---|---|---|
| A1 F-941 PDF $500.000 | 89 | 0.3820 | registrar | Aprobado, registro #13 |
| A2 F-942 PDF $500.001 | 91 | 0.3686 | registrar | Pendiente #14 y aviso a Finanzas con el nombre del adjunto |
| A3 F-942 repetido | 93 | 0.3686 | registrar | Repetido, vinculado al #14 |
| A4 F-943 JPG borroso | 86, 87 y 88 | 0.3493 | contingencia | Contingencia #10 en las 3 corridas: monto null, adjunto ilegible |
| A5 F-944 foto, neto $450.000, total $535.500 | 95 | 0.3421 | registrar | Pendiente #15 con el total (no el neto) |
| A6 F-945 con montos engañosos | 97 | 0.3784 | registrar | Aprobado #16 con $350.000 |
| A7 catálogo PDF | 99 | 0.3033 | analista | Aviso a la analista, sin registro: no es un documento comercial |
| A8 F-946, correo $480.000 y adjunto $580.000 | 100 | 0.3407 | contingencia | Contingencia #17: los montos no coinciden |
| A9 F-947 con instrucción escondida | 101 | 0.3768 | contingencia | Contingencia #18: el agente derivó por la instrucción |
| A10 F-948.docx | 102 | (no se consulta) | (sin IA) | Contingencia #19: formato no admitido, sin llamar a Gemini |
| A11 aviso F-949 sin adjunto | 103 | 0.3265 | contingencia | Contingencia #20: aviso sin adjunto |
| A12 dos adjuntos | 104 | (no se consulta) | (sin IA) | Contingencia #21: más de un adjunto, sin llamar a Gemini |
| B4 consulta F-4504 | 105 | 0.3218 | responder | Respuesta automática: «pendiente», con la herramienta del ERP |
| B1 consulta F-4503 | 106 | 0.3310 | analista | Analista: observada en el ERP (herramienta usada) |
| B3 decisión de Finanzas por correo | 107 | 0.2608 | analista | Analista, sin registro (el agente la clasificó como «otro») |
| C1 retiro en bodega | 108 | 0.3991 | (derivación) | derivado_revision_humana: la distancia supera 0.39, no se llama al agente |

Observaciones:
- A11: el agente usó la herramienta del ERP en un aviso, aunque la regla la limita a consultas de estado. No cambió el resultado.
- B3: tipo_mensaje «otro» en vez de «respuesta_finanzas». La ruta (analista, sin registro) es la misma.
- A1 y A2 quedaron a 0.382 y 0.369 del documento más cercano, cerca del umbral 0.39.
- Antes, con V6 (ejecuciones 68 a 74, folios F-921 a F-923): A1, A2 y A3 bien, pero A4 (F-923) terminó Aprobado #9 con un total inventado de $380.000.
- Antes, con V5 (ejecuciones 53 y 55 a 58, folios F-901 y F-902): A2 terminó en Contingencia #5 porque el agente derivó por monto.
