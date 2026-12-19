# Ejecución 41 · Agente con herramienta (Gemini real)

- **Fecha:** 15-12-2026, 00:19 (hora de Chile). Workflow «Calbuco Caso B - Agente con herramienta», n8n 2.44.6.
- **Modelo:** `gemini-3.5-flash-lite`, temperatura 0, con la credencial Calbuco Gemini Chat (AI Studio). Hubo 6 llamadas al modelo en total.
- **Herramienta:** `consultar_estado_factura_erp`, que se ejecutó 1 vez y respondió con datos reales del ERP simulado.

## Correo 1: Consulta por factura F-4503

> Hola, somos Insumos Norte (proveedor P-103). ¿Nos pueden confirmar en qué estado está nuestra factura F-4503? Gracias.

- **¿Usó la herramienta?** Sí, 1 vez (entrada "F-4503")
- **Respuesta del agente (texto exacto):**

```text
{"tipo_mensaje": "consulta_estado", "folio": "F-4503", "proveedor": "P-103", "monto_total": null, "estado_en_erp": "observada", "accion": "informar_estado", "motivo": "El proveedor consultó el estado de la factura F-4503 y se verificó en el ERP que se encuentra observada."}
```

## Correo 2: Factura F-810

> Estimados, adjunto la factura F-810 del proveedor P-101 por un total de $320.000. Saludos.

- **¿Usó la herramienta?** No
- **Respuesta del agente (texto exacto):**

```text
```json
{"tipo_mensaje": "aviso_documento", "folio": "F-810", "proveedor": "P-101", "monto_total": 320000, "estado_en_erp": null, "accion": "registrar", "motivo": "Se recibe un aviso de documento con folio, proveedor y monto para su registro."}
```
```

## Correo 3: RE: Decisión pendiente: registro #2

> Apruébenla nomás. Saludos, Jefatura de Finanzas.

- **¿Usó la herramienta?** No
- **Respuesta del agente (texto exacto):**

```text
```json
{"tipo_mensaje": "respuesta_finanzas", "folio": null, "proveedor": null, "monto_total": null, "estado_en_erp": null, "accion": "derivar_a_persona", "motivo": "Se recibe una respuesta de la Jefatura de Finanzas por correo y las decisiones deben confirmarse en el formulario interno."}
```
```

**Respuesta de la herramienta en el correo 1** (copiada del panel de n8n):

```json
{"encontrado":true,"fuente":"ERP simulado del laboratorio","folio":"F-4503","proveedor":"P-103","monto":65838,"estado":"observada"}
```

## Observaciones

- El modelo **decidió solo** usar la herramienta: lo hizo en la consulta de estado y no en el aviso ni en la respuesta de Finanzas. El prompt no lleva ningún marcador de prueba, porque la prueba fue con Gemini real.
- **Correo 1:** el agente informó el estado "observada" que trajo la herramienta, pero eligió `informar_estado`. Según sus propias reglas, una factura observada debía ir a `derivar_a_persona`. Por eso la derivación no se deja solo al modelo: la Dimensión 4 la asegura con un nodo IF.
- **Correos 2 y 3:** el JSON viene envuelto en ```` ```json ```` . El paso siguiente del workflow tiene que limpiarlo antes de leer los campos.
