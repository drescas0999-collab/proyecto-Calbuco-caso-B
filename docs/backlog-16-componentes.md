# Backlog de los 16 componentes mínimos · Calbuco caso B

Estado real al 19 de diciembre de 2026, revisado de nuevo para la demo. Cada componente tiene su definición de terminado (qué tiene que pasar para darlo por cerrado) y la evidencia que lo muestra. Lo que queda abierto está declarado en la última columna, con por qué quedó así y qué haría para cerrarlo.

## Índice

1. [Resumen](#resumen)
2. [Diagnóstico y diseño (6)](#1-diagnóstico-y-diseño)
3. [Implementación (4)](#2-implementación)
4. [Confiabilidad (3)](#3-confiabilidad)
5. [Transferencia (3)](#4-transferencia)
6. [Roadmap que sale de este backlog](#5-roadmap)

## Resumen

| Categoría | Cerrados | Parciales | Pendientes |
|---|---|---|---|
| Diagnóstico y diseño | 5 | 1 (TO-BE) | 0 |
| Implementación | 4 | 0 | 0 |
| Confiabilidad | 3 | 0 | 0 |
| Transferencia | 2 | 1 (demo en vivo, el lunes) | 0 |
| **Total** | **14** | **2** | **0** |

## 1. Diagnóstico y diseño

| # | Componente | Definición de terminado | Prioridad | Cerrado en | Estado | Evidencia | Lo que queda abierto |
|---|---|---|---|---|---|---|---|
| 1 | Problema | El problema del caso B está descrito con actores, datos, sistemas e indicadores. | Alta | Avance 1 | Cerrado | `docs/presentacion`, README §1 | — |
| 2 | AS-IS | Modelo BPMN del trabajo manual con sus puntos de pérdida de tiempo. | Alta | Avance 1 | Cerrado | Modelo AS-IS base en Bizagi (Avance 1) | — |
| 3 | TO-BE | Modelo BPMN del proceso automatizado que coincide con lo construido. | Alta | Avance 2 (v2) | **Parcial** | TO-BE v2 con dos subprocesos (Avance 2) | El TO-BE v2 no muestra la consulta al maestro de proveedores ni el Error Workflow, que se agregaron en la entrega final. El diagrama de la solución (README §2) sí los muestra. Para cerrarlo: agregar esas dos tareas al modelo de Bizagi. |
| 4 | Requerimientos | Reglas del negocio, requerimientos funcionales y no funcionales con su estado real. | Alta | Entrega final | Cerrado | `docs/requerimientos.md` | — |
| 5 | ROI | Ahorro, inversión, payback y ROI a 12 meses con supuestos explícitos. | Alta | Avance 1 | Cerrado | $179.667 al mes, payback 5,8 meses, ROI 105 % (README §1) | Los 2 minutos por pendiente del TO-BE son un supuesto, no una medición. |
| 6 | Diagrama de workflow | Diagrama que refleja la arquitectura real, con autenticación de cada integración y ruta de error. | Alta | Entrega final | Cerrado | `docs/diagrama/arquitectura.mmd` y `.png` | — |

## 2. Implementación

| # | Componente | Definición de terminado | Prioridad | Cerrado en | Estado | Evidencia | Lo que queda abierto |
|---|---|---|---|---|---|---|---|
| 7 | Workflow n8n | Se ejecuta de punta a punta sin intervención manual, publicado y accesible por la URL pública, exportado a `workflows/`. | Alta | Entrega final | Cerrado | Pruebas F1 a F5 contra la URL pública | Dos piezas siguen simuladas: la entrada (webhook en vez de la casilla real) y la respuesta al proveedor. |
| 8 | Integración API | Llama al ERP con API Key guardada como credencial, maneja al menos un error documentado y devuelve un dato verificado. | Alta | Entrega final | Cerrado | Subflujo Consultar factura (paginación, consulta F-4504 → pendiente); maestro de proveedores con 3 intentos; prueba E1 | — |
| 9 | Uso funcional de IA | La IA extrae datos con salida JSON validada por código, y una condición deriva a una persona lo que no cubren las reglas. | Alta | Avance 2 | Cerrado | Agente con prompt V7, reglas fijas, derivación por distancia 0,39 | El umbral tiene un margen de solo 0,016; falta una banda de duda medida con más correos. |
| 10 | Persistencia | Cada caso queda en PostgreSQL con estado, fechas, `caso_id` y sin duplicados. | Alta | Avance 2 + final | Cerrado | Tabla `aprobaciones` (UNIQUE folio + proveedor, `caso_id`) | — |

## 3. Confiabilidad

| # | Componente | Definición de terminado | Prioridad | Cerrado en | Estado | Evidencia | Lo que queda abierto |
|---|---|---|---|---|---|---|---|
| 11 | Manejo de errores | Un Error Workflow registra flujo, nodo, mensaje y categoría de la falla, verificado con una falla provocada a propósito en producción. | Alta | Entrega final | Cerrado | Error Workflow asignado a 5 workflows; prueba E1 (P-500) | — |
| 12 | Logging | Cada paso deja una fila con `caso_id`, también si el caso falla. | Media | Entrega final | Cerrado | Tabla `registro_logs`; subflujo Registrar log | — |
| 13 | Seguridad | Sin secretos en JSON ni documentos; autenticación documentada por integración; webhook protegido y probado con 403; datos sintéticos. | Alta | Entrega final | Cerrado | `docs/checklist-seguridad.md` | — |

## 4. Transferencia

| # | Componente | Definición de terminado | Prioridad | Cerrado en | Estado | Evidencia | Lo que queda abierto |
|---|---|---|---|---|---|---|---|
| 14 | Documentación técnica | README con las 5 secciones y diagrama de la arquitectura real; instalación con comandos exactos. | Media | Entrega final | Cerrado | `README.md` | — |
| 15 | Pruebas funcionales | 5 pruebas funcionales y 2 de error con resultado esperado escrito antes y resultado obtenido, contra la URL pública. | Alta | Entrega final | Cerrado | `pruebas/Claudio_Casneur_RegistroPruebas.md` | Las pruebas se corren a mano; no hay una batería automática. |
| 16 | Demo final y repositorio verificable | Repositorio público con todo el proyecto; demo en vivo con una falla manejada. | Alta | Lunes 21-12 | **Parcial** | Repositorio en GitHub, guion `docs/demo/guion-demo.md` | La demo en vivo es el lunes 21 a las 18:00; el checklist «demo lista» se repite ese día. |

## 5. Roadmap

Tres mejoras concretas, cada una ligada a algo que este backlog deja abierto:

1. **Banda de duda en la derivación por similitud** (componente 9). Medir la distancia con al menos 60 correos (30 del caso y 30 fuera de tema) y reemplazar el umbral único de 0,39 por una banda: bajo 0,37 sigue al agente, sobre 0,41 va a la analista, y entre ambos el agente responde pero el caso queda marcado para revisión.
2. **Entrada y salida reales** (componente 7). Cambiar el webhook por un disparador de Gmail sobre la casilla de Adquisiciones y enviar de verdad la respuesta al proveedor, con la misma credencial SMTP. El resto del flujo no cambia, porque el webhook ya recibe asunto, texto y adjunto.
3. **Batería automática de las 7 pruebas** (componente 15). Un workflow que envía los 7 casos a la URL pública, compara cada respuesta con el resultado esperado y deja el resumen en una tabla. Sirve para repetir las pruebas antes de cada cambio de prompt o de umbral.
