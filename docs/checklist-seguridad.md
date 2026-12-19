# Checklist de seguridad · Calbuco caso B

Cada ítem se marcó solo después de una verificación real, descrita en la columna «Cómo se verificó».

| # | Verificación | Cómo se verificó | Resultado |
|---|---|---|---|
| 1 | **Sin secretos en los .json exportados.** | Búsqueda de `key`, `token`, `password`, `secret`, `lab-key`, `AIza` y `Bearer` en los 7 workflows de `workflows/`. Las coincidencias que quedan son nombres de campos o de credenciales, no valores. | ✅ Logrado |
| 2 | **La clave del ERP vive en el gestor de credenciales.** | La clave del laboratorio, que en el Avance 2 estaba escrita en el código de la herramienta, se movió a la credencial «Calbuco ERP API Key» (Header Auth `X-API-Key`). La herramienta ahora llama a un subflujo con nodo HTTP Request y esa credencial. | ✅ Logrado |
| 3 | **Mecanismo de autenticación documentado por integración.** | Tabla «Autenticación de cada integración» en el README §2: webhook (token en cabecera), ERP (API Key), Gemini (API Key), formulario (Basic Auth), SMTP (contraseña de aplicación), PostgreSQL (usuario y contraseña). | ✅ Logrado |
| 4 | **Webhook protegido antes de abrir el túnel.** | Header Auth con la credencial «Calbuco Webhook Token» (`X-Calbuco-Token`). Prueba real: sin cabecera → 403, token equivocado → 403, token correcto → 200 (registro de pruebas §3). | ✅ Logrado |
| 5 | **Ningún receptor abierto expuesto por el túnel.** | Se desactivó el workflow de práctica «prueba api mas webhook» (webhook sin autenticación) antes de iniciar ngrok. Workflows publicados: solo los 6 del proyecto. | ✅ Logrado |
| 6 | **Formulario de Finanzas con usuario y contraseña.** | El formulario «Decisión de Finanzas» responde 401 sin credenciales. | ✅ Logrado |
| 7 | **`.env` fuera del repositorio.** | `.gitignore` excluye `.env` y `ngrok.yml`; el repositorio solo trae `.env.example` sin valores. El authtoken de ngrok queda en la configuración local de ngrok. | ✅ Logrado |
| 8 | **README y documentos sin secretos.** | La misma búsqueda del ítem 1 sobre los `.md`: los ejemplos usan `<tu token>` y `<tu-dominio>`. | ✅ Logrado |
| 9 | **Datos sintéticos.** | Proveedores del simulador (P-101 Ferretería Andes, P-103 Insumos Norte, P-500 Comercial Austral, P-999 Servicios Lagos), facturas F-9xx generadas para el curso, montos inventados. Los correos son alias de una cuenta del curso. | ✅ Logrado |
| 10 | **La clave de Gemini nunca sale de n8n.** | Solo está en las credenciales «Calbuco Gemini clave» y «Calbuco Gemini Chat». No aparece en ningún archivo. | ✅ Logrado |
