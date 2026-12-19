# Correos y adjuntos de prueba

Documentos sintéticos generados para las pruebas (no son facturas reales). Cada serie tiene los mismos documentos y montos; solo cambia el folio, para no chocar con los registros de pruebas anteriores en la tabla `aprobaciones`.

- `serie-F-901/`: comparación de prompts (V4 a V7) y workflow integrado con V5. `casos-de-prueba.json` trae el asunto, el texto, los adjuntos y el resultado esperado de cada correo.
- `serie-F-921/`: workflow integrado con V6 (`casos-integrado.json`).
- `serie-F-941/`: workflow integrado con V7 (`casos-integrado.json`).
- `correos-fuera-de-tema.json`: tres correos más (C2 a C4) usados solo para medir distancias y calibrar el umbral.

Los casos B1, B3, B4 y C1 no llevan adjunto. A11 es un aviso sin adjunto y A12 lleva dos adjuntos (los PDF de A1 y A2).
