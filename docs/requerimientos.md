# Requerimientos · Calbuco caso B

Requerimientos del seguimiento de aprobaciones pendientes, armados desde la ficha del caso B, el Avance 1 (reglas, AS-IS, TO-BE y ROI) y el Avance 2 (agente, base de conocimiento y derivación). La columna «Estado» describe la solución construida, no la planeada.

## Índice

1. [Reglas del negocio](#1-reglas-del-negocio)
2. [Requerimientos funcionales](#2-requerimientos-funcionales)
3. [Requerimientos no funcionales](#3-requerimientos-no-funcionales)
4. [Fuera de alcance](#4-fuera-de-alcance)

## 1. Reglas del negocio

| Regla | Origen |
|---|---|
| R1. Un documento válido de **hasta $500.000 inclusive** queda Aprobado sin intervención de la Jefatura. | Ficha B |
| R2. Un documento de **más de $500.000** queda Pendiente hasta que Finanzas decide. | Ficha B |
| R3. Un documento sin monto, con monto ilegible o con montos que no cuadran va a **Contingencia**. | Ficha B y Avance 2 |
| R4. Finanzas confirma su decisión por un **canal interno verificable**, no por un correo cualquiera. | Ficha B |
| R5. El mismo aviso (mismo folio y proveedor) **no abre un segundo registro**. | Avance 1, registro APR-03 |
| R6. Solo se registran documentos de proveedores **vigentes** en el maestro de proveedores. | Ficha B (sistemas: maestro de proveedores) |
| R7. Un pendiente sin decisión recibe un **recordatorio** después de 24 horas. | Avance 1, TO-BE |

## 2. Requerimientos funcionales

| ID | Requerimiento | Cómo lo cumple la solución | Estado |
|---|---|---|---|
| RF1 | Recibir el correo del proveedor con su adjunto. | Webhook `POST /webhook/calbuco-caso-b-agente` con `asunto`, `texto` y `adjunto`, publicado por ngrok. | Cumplido (la casilla real queda en el roadmap) |
| RF2 | Aceptar solo adjuntos que se puedan leer. | «Revisar adjunto»: PDF, JPG o PNG, un archivo, hasta 10 MB, con huella SHA-256. | Cumplido |
| RF3 | Extraer tipo de documento, folio, proveedor y monto. | Agente de IA (Gemini, temperatura 0) con el prompt V7 del Avance 2. | Cumplido |
| RF4 | No dejar que la IA decida sola un caso que las reglas no cubren. | Búsqueda en la base de conocimiento: si la distancia supera 0,39, va a la analista sin llamar al agente. | Cumplido |
| RF5 | Validar la salida de la IA antes de registrar. | «Leer la respuesta de la IA» con reglas fijas (montos, legibilidad, decisión por correo, factura observada). | Cumplido |
| RF6 | Consultar el estado de una factura cuando el proveedor pregunta. | Herramienta `consultar_estado_factura_erp` → subflujo «Consultar factura en el ERP» (API con paginación y API Key). | Cumplido (la respuesta al proveedor es simulada) |
| RF7 | Confirmar que el proveedor esté vigente (R6). | «Consultar proveedor» en `/api/v1/proveedores/{código}`: suspendido o inexistente → Contingencia. | Cumplido |
| RF8 | Aplicar R1, R2, R3 y R5. | Subflujo «Controlar duplicados» e IF «¿Monto > $500.000?» → Aprobado, Pendiente o Contingencia. | Cumplido |
| RF9 | Avisar a Finanzas de cada pendiente. | Correo real (SMTP) con el número de registro y el enlace público al formulario. | Cumplido |
| RF10 | Registrar la decisión de Finanzas con fecha y responsable (R4). | Formulario con Basic Auth → registro Cerrado con `decision`, `decidido_por` y `fecha_decision`. | Cumplido |
| RF11 | Recordar los pendientes vencidos (R7). | Disparador cada hora → subflujo «Recordar a Finanzas» con correo real. | Cumplido |
| RF12 | Avisar a la analista de cada excepción. | Correo real a la analista desde Contingencia, derivaciones y el Error Workflow. | Cumplido |
| RF13 | Dejar la historia completa de cada caso. | Subflujo «Registrar log» en cada paso: tabla `registro_logs` con `caso_id`. | Cumplido |

## 3. Requerimientos no funcionales

| ID | Requerimiento | Cómo lo cumple la solución | Estado |
|---|---|---|---|
| RNF1 | **Seguridad de credenciales:** ninguna clave en nodos, JSON ni documentación. | Todas las claves en el gestor de credenciales de n8n; `.env` fuera del repositorio; búsqueda de key, token, password y secret en los JSON exportados. | Cumplido |
| RNF2 | **Webhook protegido** antes de exponerlo por el túnel. | Header Auth con `X-Calbuco-Token`: sin token o con token equivocado responde 403. | Cumplido |
| RNF3 | **Confiabilidad ante fallas transitorias.** | Reintentos (3 intentos) en las llamadas al ERP y al embedding de Gemini; si el maestro de proveedores sigue fallando, Error Workflow. Si falla el agente, el caso va a Contingencia. | Cumplido |
| RNF4 | **Ninguna falla silenciosa.** | Error Workflow asignado a los 5 workflows de proceso: clasifica la falla (transitoria, datos, negocio), la guarda en `registro_logs` y avisa a la analista. | Cumplido |
| RNF5 | **Trazabilidad.** | `caso_id = 'CB-' + número de ejecución`, presente en `aprobaciones`, en `registro_logs` y en el mensaje de error. | Cumplido |
| RNF6 | **Datos sintéticos.** | Proveedores P-101 a P-103, P-500 y P-999 del simulador; facturas F-9xx generadas; correos con alias de una cuenta del curso. | Cumplido |
| RNF7 | **Resultados repetibles de la IA.** | Temperatura 0 y salida JSON validada por código. | Cumplido |
| RNF8 | **Instalación reproducible.** | `docker-compose.yml`, `.env.example`, `sql/` y los pasos exactos del README. | Cumplido |
| RNF9 | **Disponible el día de la demo** por una URL pública estable. | ngrok con dominio de desarrollo fijo y `N8N_WEBHOOK_URL` configurada. | Cumplido (depende de que el notebook esté encendido) |

## 4. Fuera de alcance

- El pago de las facturas.
- La conexión con la casilla real de Adquisiciones (la entrada se simula con el webhook).
- El envío de la respuesta al proveedor (queda armada, no se envía).
- Un ERP real: se usa el simulador del laboratorio.
