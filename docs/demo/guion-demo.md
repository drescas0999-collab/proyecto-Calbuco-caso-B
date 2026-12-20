# Guion de la demo en vivo · lunes 21 de diciembre, 18:00

Duración objetivo: 10 minutos. La falla que se muestra en vivo es **E1, falla transitoria del maestro de proveedores (P-500)**, ensayada y registrada en el registro de pruebas.

## Antes de entrar (30 minutos antes)

1. Completar la columna del 21-12 en [`docs/checklist-demo-lista.md`](../checklist-demo-lista.md): `docker ps`, workflows publicados, ngrok `online`, Postman sin token → 403.
2. Dejar abiertas estas pestañas, en este orden:
   - la presentación (`docs/presentacion/`, 9 diapositivas con notas del orador);
   - n8n en el workflow principal;
   - n8n en *Executions*;
   - Gmail en la bandeja de `cursoskillnest@gmail.com`;
   - Postman con la colección «Calbuco caso B · webhook protegido», con `url_publica` y `token` completos.
3. Tener a mano la consulta de trazabilidad (en n8n, workflow de consultas, o en cualquier cliente de PostgreSQL):
   ```sql
   SELECT caso_id, paso, dato_clave, creado_en FROM registro_logs ORDER BY id DESC LIMIT 12;
   ```
4. Usar folios nuevos en la demo para que no choquen con las pruebas: F-981 (P-101, $480.000) para el camino principal y F-982 (P-500) para la falla. Los adjuntos están en `docs/demo/adjuntos/`.

## Minuto a minuto

| Tiempo | Qué muestro | Qué digo |
|---|---|---|
| 0:00 – 1:30 | Diapositivas 1 y 2: portada, problema, AS-IS y TO-BE | 220 pendientes al mes a 10 minutos cada uno; el seguimiento a Finanzas es manual y nadie controla los repetidos. |
| 1:30 – 3:00 | Diapositivas 3 y 4: arquitectura y diagrama de la documentación técnica | Webhook protegido por ngrok, base de conocimiento, agente con herramienta del ERP, maestro de proveedores, reglas fijas, PostgreSQL, Error Workflow. |
| 3:00 – 5:00 | Diapositiva 5. **Camino principal en vivo.** Postman → «Demo F-981». Respuesta 200 con el `caso_id`. En n8n, la ejecución en verde. | El proveedor está vigente y el monto no supera $500.000: queda Aprobado sin que nadie lo toque. Cada paso dejó una fila con el mismo `caso_id`. |
| 5:00 – 7:00 | **Falla en vivo.** Postman → «Demo F-982 (P-500)». Respuesta 500. En n8n, «Consultar proveedor» con 3 intentos y «Detener: ERP no disponible» en rojo. En *Executions*, la ejecución del Error Workflow en verde. En Gmail, el correo «falla transitoria». En `registro_logs`, la fila de la falla con el mismo `caso_id`. | No escondo la falla: el ERP no respondió y la solución reintentó tres veces, se detuvo sin registrar datos a medias, clasificó la falla como transitoria y avisó a la analista con el caso para reintentar. |
| 7:00 – 8:00 | Diapositivas 6 y 7: pruebas y ROI | 5 pruebas funcionales y 2 de error, con resultado esperado escrito antes. ROI de 105 % a 12 meses. |
| 8:00 – 9:00 | Diapositiva 8: retrospectiva | Qué funcionó mejor de lo esperado, qué costó más, qué haría distinto. |
| 9:00 – 10:00 | Diapositiva 9: roadmap | Tres mejoras ligadas a lo que quedó abierto en el backlog. |

## Si algo sale mal

- **ngrok no responde:** revisar `docker ps`; reiniciar solo ngrok con el mismo comando. Si no conecta, plan B: Postman contra `http://localhost:5690/webhook/calbuco-caso-b-agente` con el mismo token, y decirlo en voz alta.
- **Gemini tarda o falla:** la respuesta puede demorar hasta 20 segundos. Si el agente falla, el caso va a Contingencia y llega un correo a la analista: también es una falla manejada, se muestra igual.
- **El correo tarda en llegar:** mostrar el nodo de envío en la ejecución, con el destinatario aceptado por el servidor SMTP.
