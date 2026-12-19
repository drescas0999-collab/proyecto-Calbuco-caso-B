# Informe · Dimensión 2: Agente con herramienta externa

**Avance 2 · Caso B Calbuco: seguimiento de aprobaciones pendientes de Finanzas (datos sintéticos)**

## 1. Qué pide la dimensión

La dimensión pide un agente de IA conectado a un modelo real y a una herramienta que invoque un servicio externo. También hay que mostrar una ejecución en la que el agente usa la herramienta con un dato real.

En el caso B, la pregunta de la ficha es: ¿qué consulta al registro de pendientes o al ERP simulado le permitiría informar el estado que consta en el sistema?

## 2. Qué se construyó

El workflow «Calbuco Caso B - Agente con herramienta» tiene tres piezas conectadas:

| Pieza | Configuración |
|---|---|
| **AI Agent** «Agente de aprobaciones» | Tools Agent. Lee el correo, lo clasifica en aviso de documento, consulta de estado o respuesta de Finanzas, y responde con un JSON de 7 campos |
| **Modelo** | Google Gemini Chat Model, `gemini-3.5-flash-lite`, temperatura 0, con la credencial «Calbuco Gemini Chat (AI Studio)» (clave propia, guardada solo en n8n) |
| **Herramienta** | Code Tool `consultar_estado_factura_erp` |

**Cómo funciona la herramienta.**

1. Recibe del agente el folio de la factura y comprueba que tenga el formato `F-####`. Si no lo tiene, responde «no encontrado» sin llamar al servicio.
2. Llama a `GET http://api-lab:8080/api/v1/facturas`, el **ERP simulado del laboratorio**. Como la API entrega las facturas por páginas, las recorre hasta encontrar el folio.
3. Devuelve el proveedor, el monto y el estado (pendiente, pagada u observada), con la fuente indicada como «ERP simulado del laboratorio».

**Por qué este servicio.** El proyecto todavía no tiene una API propia, y la guía permite usar una ruta del laboratorio que tenga sentido para el caso. Para el seguimiento de aprobaciones, el ERP es justo donde consta el estado de una factura. La clave del laboratorio iba en el código de la herramienta (en la entrega final pasó a la credencial «Calbuco ERP API Key»), como permite la actividad. Ningún .json trae una clave real.

**Cuándo debe usarla el agente.** Solo cuando el correo pregunta por el estado de una factura y trae el folio. En los avisos y en las respuestas de Finanzas no la usa. Si falta el folio, pide el dato en vez de consultar.

## 3. Cómo se probó

**Ejecución 41, primera prueba.** Se usaron 3 correos con Gemini real: una consulta por F-4503, un aviso de factura y una respuesta de Finanzas. El prompt no tiene ningún marcador de prueba: el modelo decide solo si usa la herramienta.

- **Consulta por F-4503:** el agente llamó a la herramienta con `F-4503`. El ERP devolvió el proveedor P-103, el monto 65.838 y el estado «observada». El agente copió ese estado en su respuesta.
- **Aviso y respuesta de Finanzas:** no usó la herramienta, como corresponde.
- **Hallazgo:** con la factura observada, el agente eligió «informar estado», aunque su propia regla decía derivar. Esto llevó a dos cambios. El prompt V4 corrige la acción, y la Dimensión 4 asegura la derivación con reglas del workflow, sin dejarla solo al modelo.

**Ejecución 42, V3 frente a V4.** Con 8 correos, la herramienta se usó bien en 7 de 8 casos con V3 (la usó en una consulta sin folio) y en 8 de 8 con V4.

**Workflow integrado, prompt V7.**

- **Ejecución 105, consulta por F-4504:** la herramienta devolvió «pendiente» y el workflow respondió la consulta en forma automática.
- **Ejecución 106, consulta por F-4503:** la herramienta devolvió «observada». El agente derivó el caso y el workflow lo mandó a la analista sin crear un registro.

FIGURA: 2_agente-herramienta/evidencias/02 Agente con modelo y herramienta conectados.jpg | Figura 1. Agente con el modelo Gemini y la herramienta del ERP conectados.

FIGURA: 2_agente-herramienta/evidencias/04 Herramienta ejecutada con dato real del ERP.jpg | Figura 2. La herramienta ejecutada con F-4503 devuelve el dato real del ERP simulado (ejecución 41).

FIGURA: 2_agente-herramienta/evidencias/28_B4_herramienta_erp_ej105.jpg | Figura 3. La misma herramienta en el workflow integrado: F-4504 está pendiente (ejecución 105).

## 4. Resultado

La respuesta a la pregunta de la ficha es esta. El agente consulta el estado de la factura por su folio en el ERP simulado e informa **solo lo que el ERP devuelve**:

- si está pendiente o pagada, se responde al remitente;
- si está observada, el caso lo revisa una persona;
- si el correo no trae folio, se pide el dato.

La conexión funciona de punta a punta con un modelo real y datos reales del simulador.

## 5. Límites

- El servicio es el ERP simulado del laboratorio, no un ERP de producción. Sus folios van de F-4501 a F-4545.
- En el caso A11 del workflow integrado, el agente consultó el ERP en un aviso, aunque la regla limita la herramienta a las consultas. No cambió el resultado, porque el workflow valida la respuesta antes de actuar.
- Las respuestas al proveedor son simuladas: el workflow arma el texto, pero no envía el correo.

## 6. Archivos de la carpeta

| Archivo o carpeta | Contenido |
|---|---|
| `Calbuco Caso B Agente con herramienta.json` | Workflow del agente con el modelo y la herramienta |
| `prompt-del-agente.txt` | Prompt usado en la ejecución 41 |
| `LEEME.pdf` | Descripción de las piezas, el servicio externo y cómo importar |
| `resultados/ejecucion-41.pdf` | Respuestas exactas del agente y de la herramienta en la ejecución 41 |
| `evidencias/` | Capturas 01 a 06 de la ejecución 41, 28 (ejecución 105) y 34 (ejecución 106) |
