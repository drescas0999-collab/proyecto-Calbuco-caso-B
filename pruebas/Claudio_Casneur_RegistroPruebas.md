# Registro de pruebas · Calbuco caso B

**Proyecto:** seguimiento de aprobaciones pendientes (Finanzas), caso B de Calbuco.
**Instancia probada:** n8n 2.44.6 del laboratorio, publicada con ngrok en `https://coeditor-undocked-spindle.ngrok-free.dev`.
**Cómo se llama:** `POST /webhook/calbuco-caso-b-agente` (multipart: `asunto`, `texto`, `adjunto`) con la cabecera `X-Calbuco-Token`. El valor del token vive en la credencial de n8n «Calbuco Webhook Token» y no se copia aquí.
**Datos:** todos sintéticos (proveedores P-101, P-103, P-500 y P-999 del simulador; facturas F-961 a F-966 generadas para estas pruebas).

> Regla de este registro: la columna «Resultado esperado» se escribió **antes** de ejecutar cada prueba. La columna «Resultado obtenido» se completó después, con la ejecución real.

## Índice

1. [Pruebas funcionales (5)](#1-pruebas-funcionales)
2. [Casos de error (2)](#2-casos-de-error)
3. [Prueba de seguridad del webhook](#3-prueba-de-seguridad-del-webhook)
4. [Tabla de evidencias: captura, ejecución, caso y folio](#4-tabla-de-evidencias)
5. [Ajustes hechos durante las pruebas](#5-ajustes-hechos-durante-las-pruebas)

## 1. Pruebas funcionales

| # | Caso | Resultado esperado (escrito antes) | Resultado obtenido |
|---|---|---|---|
| F1 | **Camino principal y caso límite.** Factura F-961 de P-101 (vigente) por **$500.000 exactos**. | HTTP 200. P-101 vigente en el maestro. $500.000 no supera el umbral (la regla es «mayor que $500.000»), así que el registro queda **Aprobado** sin intervención. Pasos en `registro_logs` con el mismo `caso_id`: entrada, base de conocimiento, decisión de la IA, maestro de proveedores, resultado. | **Coincide.** HTTP 200 en 4,5 s. Ejecución 198, `CB-198`: P-101 vigente, registro **#26 Aprobado** por $500.000. 5 pasos en `registro_logs` (entrada, base de conocimiento con distancia 0,3854, decisión de la IA, maestro de proveedores, resultado). |
| F2 | **Decisión del negocio.** Factura F-962 de P-101 por **$500.001**. | HTTP 200. Registro **Pendiente**. Correo real a Finanzas (`+finanzas`) con el número de registro y el enlace público al formulario. Paso «decisión del negocio» en `registro_logs`. | **Coincide.** HTTP 200 en 7,7 s. Ejecución 207, `CB-207`: registro **#27 Pendiente** por $500.001. Correo real aceptado por Gmail para `+finanzas`, con asunto «Decisión pendiente: registro #27» y el enlace `https://coeditor-undocked-spindle.ngrok-free.dev/form/…`. Paso «decisión del negocio» en el log. |
| F3 | **Decisión humana.** Finanzas abre el enlace del correo de F2 (formulario con usuario y contraseña) y aprueba el registro. | El formulario pide credenciales. Al enviarlo, el registro de F2 pasa a **Cerrado** con `decision = Aprobada`, `decidido_por` y `fecha_decision`. Paso «decisión de Finanzas» en `registro_logs` con el **mismo `caso_id` de F2**. | **Coincide.** El enlace del correo pidió usuario y contraseña (sin ellos, 401 en el inspector de ngrok). Formulario enviado con registro 27, Aprobada, Jefatura de Finanzas. Ejecución 246: registro #27 **Cerrado**, `decision = Aprobada`, `decidido_por = Jefatura de Finanzas`, `fecha_decision` 13:04:39. Paso «decisión de Finanzas» con el **mismo `CB-207`**: la historia del caso tiene 6 pasos. |
| F4 | **Correo repetido.** El proveedor reenvía F-962 (mismo folio y proveedor). | HTTP 200. **No** se crea un registro nuevo; se vincula al de F2 y suma `correos_repetidos`. Paso «resultado» con «correo repetido vinculado». | **Coincide.** HTTP 200 en 4,5 s. Ejecución 216, `CB-216`: «registro #27 · correo repetido vinculado, sin registro nuevo». No se creó registro; `correos_repetidos` de #27 pasó a 1. |
| F5 | **Proveedor suspendido.** Factura F-963 de P-103 (suspendido en el maestro) por $350.000. | HTTP 200. Registro **Contingencia** con motivo «falla de datos: el proveedor P-103 (Insumos Norte) está suspendido». Correo real a la analista (`+analista`). | **Coincide.** HTTP 200 en 9,8 s. Ejecución 224, `CB-224`: el maestro respondió P-103 suspendido; registro **#28 Contingencia** con motivo «falla de datos: el proveedor P-103 (Insumos Norte) está suspendido en el maestro de proveedores». Correo real aceptado para `+analista`. |

## 2. Casos de error

| # | Categoría | Caso provocado | Resultado esperado (escrito antes) | Resultado obtenido |
|---|---|---|---|---|
| E1 | **Transitoria** | Factura F-965 de **P-500**: el maestro de proveedores del simulador responde 500 siempre. | «Consultar proveedor» hace **3 intentos** (reintento con espera de 1 s). Como la falla persiste y no es un 404, el flujo va a «Detener: ERP no disponible», que falla con el mensaje `[CB-n] falla transitoria…`. El webhook responde 500. El **Error Workflow** se activa, clasifica la falla como **transitoria**, guarda una fila en `registro_logs` con el `caso_id` del caso y envía un correo real a la analista. No se crea registro en `aprobaciones`. | **Coincide.** HTTP 500 en 7,3 s. Ejecución 231 en error: «Consultar proveedor» tardó 2,0 s (3 intentos con 1 s de espera entre ellos) y «Detener: ERP no disponible» falló con `[CB-231] falla transitoria: el maestro de proveedores no respondió después de 3 intentos (500 …)`. El Error Workflow corrió solo (ejecución 235): clasificó **falla transitoria**, guardó la fila 71 en `registro_logs` con `CB-231` y envió el correo real a `+analista`. No se creó registro de F-965 en `aprobaciones`. |
| E2 | **De datos** | Factura F-964 enviada como **foto borrosa** (JPG ilegible). | HTTP 200. La IA marca el adjunto como no legible; la validación posterior agrega «adjunto ilegible» y manda el caso a **Contingencia**. Correo real a la analista. En `registro_logs`, el paso «decisión de la IA» muestra la ruta contingencia y el motivo. | **Coincide.** HTTP 200 en 7,4 s. Ejecución 238, `CB-238`: la IA devolvió `adjunto_legible: false` y `monto_total: null`; la validación agregó «adjunto ilegible / monto ausente o ilegible» y la ruta fue contingencia. Registro **#29 Contingencia**, correo real a `+analista`. El paso «decisión de la IA» guarda la ruta y el motivo. |

## 3. Prueba de seguridad del webhook

| Llamada a la URL pública | Esperado | Obtenido |
|---|---|---|
| Sin cabecera `X-Calbuco-Token` | 403 «Authorization data is wrong!» | **403** «Authorization data is wrong!» (1,0 s) |
| Con un token equivocado | 403 | **403** (1,1 s) |
| Con el token correcto | 200 y resultado del caso | **200**: consulta F-4504 respondida por el agente con la herramienta del ERP, «pendiente» (`CB-190`) |

## 4. Tabla de evidencias

Cada captura muestra la ejecución que indica la tabla (número «ID#» arriba del lienzo de n8n). El `caso_id` es `CB-` + número de ejecución del correo y une esa ejecución con su registro en `aprobaciones` y con sus filas en `registro_logs`. Todas las pruebas se enviaron a la URL pública el 19-12-2026 entre 12:46 y 13:05 (hora de Chile).

| Prueba | Captura (carpeta `evidencias/`) | Ejecución n8n | caso_id | Folio · registro |
|---|---|---|---|---|
| F1 | `01_F1_ejecucion_198_Aprobado.jpg` | 198 | CB-198 | F-961 · #26 Aprobado |
| F2 | `02_F2_ejecucion_207_aviso_a_Finanzas.jpg` | 207 | CB-207 | F-962 · #27 Pendiente |
| F3 | `03a` a `03e` (correo, aviso de ngrok, usuario y clave, formulario, envío) y `03f_F3_ejecucion_246_registro_Cerrado.jpg` | 246 | CB-207 | F-962 · #27 Cerrado |
| F4 | `04a_F4_ejecucion_216_correo_repetido.jpg`, `04b_F4_vinculado_al_registro_27.jpg` | 216 | CB-216 | F-962 · #27 (sin registro nuevo) |
| F5 | `05_F5_ejecucion_224_proveedor_suspendido.jpg` | 224 | CB-224 | F-963 · #28 Contingencia |
| E1 | `06a_E1_ejecucion_231_falla_transitoria.jpg`, `06b_E1_Error_Workflow_ejecucion_235.jpg` | 231 (y 235 del Error Workflow) | CB-231 | F-965 · sin registro |
| E2 | `07_E2_ejecucion_238_adjunto_ilegible.jpg` | 238 | CB-238 | F-964 · #29 Contingencia |
| Seguridad | `08a_ngrok_peticiones_publicas_formulario.jpg`, `08b_ngrok_peticiones_publicas_403_y_200.jpg` | 190 (consulta con token) | CB-190 | F-4504 (consulta) |
| Trazabilidad | `09_base_calbuco_registros_y_logs.jpg`: registros #26 a #29 y la historia completa de CB-207 y CB-231 | — | CB-207, CB-231 | — |

Las capturas 08a y 08b son del inspector local de ngrok (`http://localhost:4040`): muestran cada petición que entró por la dirección pública, con su código de respuesta (403, 403, 200…, 500, 401, 200).

## 5. Ajustes hechos durante las pruebas

Todas las pruebas coincidieron con lo esperado en el primer intento contra la URL pública. Los ajustes salieron de las pruebas de humo en modo prueba, antes de publicar:

1. **La herramienta del agente no llamaba al subflujo** («Workflow is not active»): una herramienta de tipo workflow exige que el subflujo esté publicado. Se publicaron los subflujos antes de las pruebas.
2. **Un texto con «revisión y aprobación» hizo que el agente derivara el caso** a una persona, como si fuera una solicitud de aprobación. Los textos de prueba se dejaron neutros («Estimados, adjunto la factura…»). Queda como limitación del prompt.
3. **Hora corrida en `registro_logs`.** La columna `creado_en` era `timestamp` sin zona y n8n la mostraba 3 horas adelantada. Se cambió a `timestamptz` sin perder filas (ver `sql/schema.sql`).
4. **Fila de prueba con el mismo caso.** Una prueba manual del Error Workflow de la fase de construcción había guardado una fila con los datos de ejemplo de n8n, que usan la ejecución 231. Esa fila se renombró a `CB-PRUEBA-EW`, con autorización, para que la historia real de CB-231 quedara limpia.

**Observación sobre el umbral de similitud:** las distancias de las 7 llamadas con token fueron de 0,3576 a 0,3854, todas bajo 0,39, pero cinco quedaron sobre 0,37: el margen es estrecho. En una prueba de humo, un texto corto llegó a 0,3929 y fue a la analista. Ver limitaciones en el README.
