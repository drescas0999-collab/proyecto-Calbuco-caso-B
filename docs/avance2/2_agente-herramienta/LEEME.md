# 2. Agente con herramienta externa · Caso B Calbuco

**Qué resuelve:** el agente lee los correos que llegan a Cuentas por Pagar y los clasifica en aviso de documento, consulta de estado o respuesta de Finanzas. Cuando alguien pregunta por el estado de una factura, consulta lo que consta en el sistema con su herramienta. Sirve a la analista de Adquisiciones y Cuentas por Pagar.

## Piezas

- **AI Agent** (Tools Agent): «Agente de aprobaciones». Su prompt completo está en `prompt-del-agente.txt`.
- **Modelo:** Google Gemini Chat Model con `gemini-3.5-flash-lite` y temperatura 0, como exige el caso B. Usa la credencial **Calbuco Gemini Chat (AI Studio)**, con la clave propia de AI Studio.
- **Herramienta:** Code Tool `consultar_estado_factura_erp`. Usa `this.helpers.httpRequest` para llamar a `GET http://api-lab:8080/api/v1/facturas`, el ERP simulado del laboratorio, y recorre sus páginas hasta encontrar el folio. Responde la pregunta de la ficha del caso B: «¿Qué consulta al registro de pendientes o al ERP simulado le permitiría informar el estado que consta en el sistema?».

## Servicio externo

El proyecto no tiene una API propia, así que la herramienta usa una ruta del laboratorio, el ERP simulado, como permite la guía de la actividad. La clave del laboratorio iba en el código de la herramienta (en la entrega final pasó a la credencial «Calbuco ERP API Key»). El .json no trae ninguna clave real: la de Gemini está solo en la credencial de n8n.

## Evidencia de que la herramienta se ejecutó

En la ejecución 41, con Gemini real, el agente recibió la consulta «¿en qué estado está nuestra factura F-4503?». **Decidió por su cuenta** llamar a `consultar_estado_factura_erp` con la entrada `F-4503`, y la herramienta devolvió el dato real del ERP: proveedor P-103, monto 65838 y estado `observada`. El agente copió ese estado en su respuesta. En los otros dos correos, que no preguntan un estado, no usó la herramienta. El prompt no lleva ningún marcador de prueba. Ver `evidencias/04`, `evidencias/06` y `resultados/ejecucion-41.md`.

## Para importar

Crear antes la credencial Google Gemini(PaLM) Api **Calbuco Gemini Chat (AI Studio)**. La herramienta necesita que el servicio `api-lab` del laboratorio esté arriba.

## La misma herramienta en el workflow integrado

En `Claudio_Casneur_AgenteAvance2.json` (raíz de la entrega), el agente usa la misma herramienta `consultar_estado_factura_erp` con el prompt V7:

- **Ejecución 105, B4:** consulta por F-4504. El agente llamó a la herramienta con `F-4504`. El ERP devolvió «pendiente» y el workflow respondió la consulta en forma automática (captura `evidencias/28_B4_herramienta_erp_ej105.jpg`).
- **Ejecución 106, B1:** consulta por F-4503. La herramienta devolvió «observada». El agente derivó el caso y el workflow lo envió a la analista sin registro (captura `evidencias/34 B1 factura observada en el ERP va a la analista ej106.jpg`).

La pregunta de la ficha («¿Qué consulta al registro de pendientes o al ERP simulado le permitiría informar el estado que consta en el sistema?») se responde así: el agente informa solo lo que devuelve el ERP, y una factura observada la revisa una persona.
