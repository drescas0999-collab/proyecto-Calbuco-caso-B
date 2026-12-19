# Avance 2 en Markdown · base de la entrega final

Esta carpeta reúne, en Markdown editable, los documentos del Avance 2 («Agente de IA del caso B»), que es la base sobre la que se construyó la entrega final. Las capturas de pantalla quedaron en el .zip del Avance 2 y no se copian aquí para mantener liviano el repositorio.

## Índice

| Documento | Contenido |
|---|---|
| [`README-avance2.md`](README-avance2.md) | Resumen original del Avance 2 |
| [`informes/`](informes/) | Un informe por dimensión de la rúbrica del Avance 2 |
| [`1_registro-iteraciones/`](1_registro-iteraciones/) | Las 7 versiones del prompt, con el cambio, el principio aplicado y el efecto observado |
| [`2_agente-herramienta/`](2_agente-herramienta/) | El agente con la herramienta del ERP |
| [`3_base-conocimiento/`](3_base-conocimiento/) | Los 4 documentos de la base de conocimiento y la consulta de similitud |
| [`4_derivacion-humano/derivacion-y-limites.md`](4_derivacion-humano/derivacion-y-limites.md) | La condición de derivación y los límites del agente |
| [`workflow-integrado/`](workflow-integrado/) | El workflow integrado y la verificación de su importación |

## Qué cambió desde el Avance 2 (retroalimentación aplicada)

| Retroalimentación del Avance 2 | Qué se hizo en la entrega final | Dónde verlo |
|---|---|---|
| Entrega grande y difícil de recorrer; pedía un índice y texto editable. | Repositorio con índice de una página en el README y todo el texto en Markdown. | `README.md`, esta carpeta |
| Los números de ejecución y folio (F-4503, F-4504) no se podían cruzar con las capturas. | Tabla de evidencias con captura, ejecución, `caso_id` y folio por prueba; el `caso_id` une la ejecución con su registro y sus logs. | `pruebas/Claudio_Casneur_RegistroPruebas.md` §4 |
| La clave del laboratorio estaba escrita en el código de la herramienta. | Credencial «Calbuco ERP API Key» (Header Auth). La herramienta ahora llama a un subflujo con HTTP Request y esa credencial. | `workflows/03_…`, `docs/checklist-seguridad.md` ítem 2 |
| Umbral de derivación calibrado con pocos correos; sugería una banda de decisión. | Se mantiene 0,39 y se declara el margen estrecho como limitación, con la banda de duda como primera mejora del roadmap. | README §5, `docs/backlog-16-componentes.md` §5 |
| Los avisos a Finanzas y a la analista no se enviaban. | Envío real por SMTP: aviso a Finanzas con enlace al formulario, aviso a la analista, recordatorio y aviso del Error Workflow. | Pruebas F2, F5, E1 y E2 |

Además se agregaron el maestro de proveedores, el Error Workflow, la tabla `registro_logs`, la protección del webhook con token y el despliegue con ngrok.
