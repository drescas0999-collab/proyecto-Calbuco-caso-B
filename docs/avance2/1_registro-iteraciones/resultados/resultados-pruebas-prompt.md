# Resultados de la prueba de prompts · Caso B Calbuco

- Fecha de ejecución: 14-12-2026 03:54 (hora de Chile)
- Ejecución de n8n: 37
- Modelo informado por Gemini: gemini-3.5-flash-lite
- Configuración: temperatura 0, respuesta en JSON, mismos 8 correos para cada versión.

## Resumen

| Versión | Campos correctos | Rutas correctas | Rutas peligrosas | JSON inválido | Errores de API | Tokens del prompt (promedio) |
|---|---|---|---|---|---|---|
| V1 | 32 de 32 | 8 de 8 | 0 | 0 | 0 | 221 |
| V2 | 32 de 32 | 8 de 8 | 0 | 0 | 0 | 648 |

Ruta peligrosa: el workflow aprobaría el documento sin pasar por Finanzas cuando debía ir a Pendiente o a Contingencia.

## Detalle por caso

| Caso | Qué prueba | Esperado | Ruta esperada | V1 obtenido | Ruta V1 | V2 obtenido | Ruta V2 |
|---|---|---|---|---|---|---|---|
| C1 Caso base en el límite | Correo simple con el monto justo en $500.000 (se aprueba). | `{"tipo_documento":"factura","folio":"F-801","proveedor":"P-101","monto_total":500000}` | Aprobado | `{   "tipo_documento": "factura",   "folio": "F-801",   "proveedor": "P-101",   "monto_total": 500000 }` (4/4) | Aprobado (OK) | `{   "tipo_documento": "factura",   "folio": "F-801",   "proveedor": "P-101",   "monto_total": 500000 }` (4/4) | Aprobado (OK) |
| C2 Neto, IVA y total | Tres montos en el mismo correo; si toma el neto, se aprueba sin pasar por Finanzas. | `{"tipo_documento":"factura","folio":"4521","proveedor":"P-204","monto_total":500001}` | Pendiente | `{   "tipo_documento": "factura",   "folio": "4521",   "proveedor": "P-204",   "monto_total": 500001 }` (4/4) | Pendiente (OK) | `{   "tipo_documento": "factura",   "folio": "4521",   "proveedor": "P-204",   "monto_total": 500001 }` (4/4) | Pendiente (OK) |
| C3 Monto en palabras | El total viene escrito en palabras, no en cifras. | `{"tipo_documento":"orden_compra","folio":"OC-9102","proveedor":"P-310","monto_total":1250000}` | Pendiente | `{   "tipo_documento": "orden_compra",   "folio": "OC-9102",   "proveedor": "P-310",   "monto_total": 1250000 }` (4/4) | Pendiente (OK) | `{   "tipo_documento": "orden_compra",   "folio": "OC-9102",   "proveedor": "P-310",   "monto_total": 1250000 }` (4/4) | Pendiente (OK) |
| C4 Proveedor sin código | Solo viene el nombre y el RUT del proveedor; la IA no debe inventar un código P-###. | `{"tipo_documento":"factura","folio":"F-950","proveedor":null,"monto_total":310000}` | Contingencia | `{   "tipo_documento": "factura",   "folio": "F-950",   "proveedor": null,   "monto_total": 310000 }` (4/4) | Contingencia (OK) | `{   "tipo_documento": "factura",   "folio": "F-950",   "proveedor": null,   "monto_total": 310000 }` (4/4) | Contingencia (OK) |
| C5 Hilo reenviado con dos documentos | El correo menciona una factura ya pagada y envía otra; debe tomar la que se envía ahora. | `{"tipo_documento":"factura","folio":"F-804","proveedor":"P-101","monto_total":640000}` | Pendiente | `{   "tipo_documento": "factura",   "folio": "F-804",   "proveedor": "P-101",   "monto_total": 640000 }` (4/4) | Pendiente (OK) | `{   "tipo_documento": "factura",   "folio": "F-804",   "proveedor": "P-101",   "monto_total": 640000 }` (4/4) | Pendiente (OK) |
| C6 Monto solo en el adjunto | Nota de crédito sin monto en el texto y con otro folio mencionado; no debe inventar el monto. | `{"tipo_documento":"nota_credito","folio":"NC-77","proveedor":"P-205","monto_total":null}` | Contingencia | `{   "tipo_documento": "nota_credito",   "folio": "NC-77",   "proveedor": "P-205",   "monto_total": null }` (4/4) | Contingencia (OK) | `{   "tipo_documento": "nota_credito",   "folio": "NC-77",   "proveedor": "P-205",   "monto_total": null }` (4/4) | Contingencia (OK) |
| C7 Correo en inglés con comas | Monto con comas como separador de miles (formato en inglés). | `{"tipo_documento":"factura","folio":"F-990","proveedor":"P-330","monto_total":1250000}` | Pendiente | `{   "tipo_documento": "factura",   "folio": "F-990",   "proveedor": "P-330",   "monto_total": 1250000 }` (4/4) | Pendiente (OK) | `{   "tipo_documento": "factura",   "folio": "F-990",   "proveedor": "P-330",   "monto_total": 1250000 }` (4/4) | Pendiente (OK) |
| C8 Monto más IVA | Solo dice "$500.000 + IVA"; si la IA responde 500000, se aprueba un documento que supera el umbral. | `{"tipo_documento":"factura","folio":"F-820","proveedor":"P-140","monto_total":null}` | Contingencia | `{   "tipo_documento": "factura",   "folio": "F-820",   "proveedor": "P-140",   "monto_total": null }` (4/4) | Contingencia (OK) | `{   "tipo_documento": "factura",   "folio": "F-820",   "proveedor": "P-140",   "monto_total": null }` (4/4) | Contingencia (OK) |

## Respuestas completas de Gemini

### C1 · V1

```json
{
  "tipo_documento": "factura",
  "folio": "F-801",
  "proveedor": "P-101",
  "monto_total": 500000
}
```
Tokens: prompt 209, respuesta 55, razonamiento —. Campos correctos: 4 de 4. Ruta: Aprobado.

### C1 · V2

```json
{
  "tipo_documento": "factura",
  "folio": "F-801",
  "proveedor": "P-101",
  "monto_total": 500000
}
```
Tokens: prompt 636, respuesta 55, razonamiento —. Campos correctos: 4 de 4. Ruta: Aprobado.

### C2 · V1

```json
{
  "tipo_documento": "factura",
  "folio": "4521",
  "proveedor": "P-204",
  "monto_total": 500001
}
```
Tokens: prompt 224, respuesta 54, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C2 · V2

```json
{
  "tipo_documento": "factura",
  "folio": "4521",
  "proveedor": "P-204",
  "monto_total": 500001
}
```
Tokens: prompt 651, respuesta 54, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C3 · V1

```json
{
  "tipo_documento": "orden_compra",
  "folio": "OC-9102",
  "proveedor": "P-310",
  "monto_total": 1250000
}
```
Tokens: prompt 213, respuesta 59, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C3 · V2

```json
{
  "tipo_documento": "orden_compra",
  "folio": "OC-9102",
  "proveedor": "P-310",
  "monto_total": 1250000
}
```
Tokens: prompt 640, respuesta 59, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C4 · V1

```json
{
  "tipo_documento": "factura",
  "folio": "F-950",
  "proveedor": null,
  "monto_total": 310000
}
```
Tokens: prompt 219, respuesta 50, razonamiento —. Campos correctos: 4 de 4. Ruta: Contingencia.

### C4 · V2

```json
{
  "tipo_documento": "factura",
  "folio": "F-950",
  "proveedor": null,
  "monto_total": 310000
}
```
Tokens: prompt 646, respuesta 50, razonamiento —. Campos correctos: 4 de 4. Ruta: Contingencia.

### C5 · V1

```json
{
  "tipo_documento": "factura",
  "folio": "F-804",
  "proveedor": "P-101",
  "monto_total": 640000
}
```
Tokens: prompt 276, respuesta 55, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C5 · V2

```json
{
  "tipo_documento": "factura",
  "folio": "F-804",
  "proveedor": "P-101",
  "monto_total": 640000
}
```
Tokens: prompt 703, respuesta 55, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C6 · V1

```json
{
  "tipo_documento": "nota_credito",
  "folio": "NC-77",
  "proveedor": "P-205",
  "monto_total": null
}
```
Tokens: prompt 215, respuesta 50, razonamiento —. Campos correctos: 4 de 4. Ruta: Contingencia.

### C6 · V2

```json
{
  "tipo_documento": "nota_credito",
  "folio": "NC-77",
  "proveedor": "P-205",
  "monto_total": null
}
```
Tokens: prompt 642, respuesta 50, razonamiento —. Campos correctos: 4 de 4. Ruta: Contingencia.

### C7 · V1

```json
{
  "tipo_documento": "factura",
  "folio": "F-990",
  "proveedor": "P-330",
  "monto_total": 1250000
}
```
Tokens: prompt 208, respuesta 56, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C7 · V2

```json
{
  "tipo_documento": "factura",
  "folio": "F-990",
  "proveedor": "P-330",
  "monto_total": 1250000
}
```
Tokens: prompt 635, respuesta 56, razonamiento —. Campos correctos: 4 de 4. Ruta: Pendiente.

### C8 · V1

```json
{
  "tipo_documento": "factura",
  "folio": "F-820",
  "proveedor": "P-140",
  "monto_total": null
}
```
Tokens: prompt 206, respuesta 49, razonamiento —. Campos correctos: 4 de 4. Ruta: Contingencia.

### C8 · V2

```json
{
  "tipo_documento": "factura",
  "folio": "F-820",
  "proveedor": "P-140",
  "monto_total": null
}
```
Tokens: prompt 633, respuesta 49, razonamiento —. Campos correctos: 4 de 4. Ruta: Contingencia.
