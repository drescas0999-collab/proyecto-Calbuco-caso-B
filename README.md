# Calbuco caso B · Seguimiento de aprobaciones pendientes

Proyecto final del curso de automatización con n8n. **Autor:** Claudio Casneur. **Demo:** lunes 21 de diciembre de 2026.

Datos 100 % sintéticos. Ningún archivo de este repositorio contiene claves, tokens ni contraseñas: viven en el gestor de credenciales de n8n y en el `.env` local, que no se sube.

## Índice

1. [Descripción](#1-descripción)
2. [Diagrama de la solución](#2-diagrama-de-la-solución)
3. [Instalación](#3-instalación)
4. [Uso](#4-uso)
5. [Limitaciones conocidas](#5-limitaciones-conocidas)

**Contenido del repositorio**

| Carpeta o archivo | Qué contiene |
|---|---|
| `workflows/` | Los 7 workflows exportados de n8n (principal, 4 subflujos, Error Workflow y carga de la base de conocimiento). |
| `docker-compose.yml`, `.env.example` | Entorno completo: n8n, PostgreSQL, pgvector y el ERP simulado, con la URL pública del túnel. |
| `sql/schema.sql`, `sql/schema-conocimiento.sql` | Tablas `aprobaciones` y `registro_logs` (base `calbuco`) y `conocimiento_caso_b` (pgvector). |
| `pruebas/` | Registro de pruebas `Claudio_Casneur_RegistroPruebas.md`, capturas de evidencia y adjuntos de prueba. |
| `postman/` | Colección para llamar al webhook protegido (el token va en una variable que completas tú). |
| `docs/` | Diagrama, requerimientos, backlog de 16 componentes, checklists de seguridad y «demo lista», presentación, guion de la demo y los documentos del Avance 2 en Markdown. |

---

## 1. Descripción

**Qué resuelve.** En Distribuidora Calbuco, la analista de Adquisiciones recibe por correo las facturas de proveedores. Las de más de $500.000 necesitan la decisión de la Jefatura de Finanzas, y hoy ese seguimiento es manual: registrar en una planilla, avisar por correo, volver a consultar y cruzar la respuesta. Son unos 220 pendientes al mes, a 10 minutos cada uno.

**Qué hace la solución.** Un workflow de n8n recibe el correo del proveedor con su adjunto y:

1. revisa el adjunto (formato, tamaño y huella SHA-256);
2. busca en una base de conocimiento propia (pgvector) la regla del caso B más parecida, y deriva a una persona si el correo no se parece a ninguna;
3. un agente de IA (Gemini, temperatura 0) lee el correo y el documento, y usa una herramienta para consultar el estado de facturas en el ERP;
4. reglas fijas validan la respuesta de la IA, y el maestro de proveedores confirma que el proveedor esté vigente;
5. registra el documento en PostgreSQL como **Aprobado** (hasta $500.000), **Pendiente** (más de $500.000) o **Contingencia** (datos dudosos), sin duplicar correos repetidos;
6. avisa por correo real a Finanzas, que decide en un formulario protegido, o a la analista cuando hay que revisar algo;
7. recuerda a Finanzas los pendientes sin decisión después de 24 horas.

Cada paso deja una fila en `registro_logs` con un `caso_id` (`CB-` + número de ejecución). Las fallas técnicas van a un Error Workflow que las clasifica y avisa.

**A quién sirve.** A la analista, que solo revisa las excepciones, y a Finanzas, que decide desde un enlace con usuario y contraseña. Según el cálculo del Avance 1, ahorra unos $179.667 netos al mes y recupera la inversión en 5,8 meses (ROI de 105 % a 12 meses).

## 2. Diagrama de la solución

Diagrama de la arquitectura real, tal como está construida. La fuente editable es [`docs/diagrama/arquitectura.mmd`](docs/diagrama/arquitectura.mmd). Hay dos imágenes del mismo diagrama: [`arquitectura.png`](docs/diagrama/arquitectura.png), vertical, y [`arquitectura-horizontal.png`](docs/diagrama/arquitectura-horizontal.png), la que usa la presentación.

```mermaid
flowchart TD
  PROV([Proveedor o Postman<br/>POST multipart con adjunto]) -->|HTTPS por ngrok,<br/>dominio fijo| WH[1 · Webhook «Correo del proveedor»<br/>Header Auth: X-Calbuco-Token]
  WH --> ADJ{¿Adjunto admitido?<br/>PDF, JPG o PNG · 1 archivo · 10 MB}
  ADJ -->|sí| KB[Embedding Gemini + búsqueda en pgvector<br/>base de conocimiento del caso B]
  KB --> DIST{2 · ¿Distancia > 0,39?}
  DIST -->|no| AG[Agente de aprobaciones<br/>Gemini, temperatura 0]
  AG <-.->|herramienta| TOOL[[Subflujo Consultar factura en el ERP]]
  AG --> VAL[Leer la respuesta de la IA<br/>reglas fijas del caso B]
  VAL --> RUTA{3 · ¿Qué ruta sigue?}
  RUTA -->|registrar| MP[Consultar proveedor en el maestro<br/>3 intentos]
  MP -->|vigente| DUP[[Subflujo Controlar duplicados]]
  DUP -->|nuevo| MONTO{¿Monto > $500.000?}
  MONTO -->|no| APR[Registrar Aprobado]:::ok
  MONTO -->|sí| PEN[Registrar Pendiente]:::ok
  DUP -->|repetido| VINC[Vincular al registro existente]:::ok
  RUTA -->|consulta| RESP[Responder la consulta<br/>respuesta simulada]:::ok
  ADJ -->|no| CONT[Registrar Contingencia]:::warn
  AG -->|falla de la IA| CONT
  RUTA -->|contingencia| CONT
  MP -->|suspendido o 404| CONT
  DIST -->|sí| ANA[Correo real a la analista]:::warn
  RUTA -->|analista| ANA
  CONT --> ANA
  MP -->|500 o sin respuesta<br/>después de 3 intentos| STOP[Detener: ERP no disponible]:::err
  STOP ==>|5 · ruta de error| EW[[Error Workflow<br/>clasifica: transitoria, datos, negocio]]:::err
  EW --> ANA
  PEN --> MAILF[Correo real a Finanzas<br/>con enlace al formulario]
  MAILF -.-> FORM[Formulario Decisión de Finanzas<br/>Basic Auth]
  FORM --> DEC[Registrar decisión → Cerrado]:::ok
  SCH[Revisar plazos cada hora] --> REC[[Subflujo Recordar a Finanzas<br/>correo real]]
  subgraph EXT[Servicios del laboratorio en Docker]
    ERP[4 · api-lab, ERP simulado<br/>API Key X-API-Key]
    DB[(6 · PostgreSQL calbuco<br/>aprobaciones + registro_logs)]
    VEC[(pgvector<br/>conocimiento_caso_b)]
    SMTP[SMTP Gmail<br/>alias +finanzas y +analista]
  end
  TOOL --> ERP
  MP --> ERP
  KB --> VEC
  LOG[[Subflujo Registrar log<br/>se llama en cada paso con caso_id]] --> DB
  EW --> DB
  classDef ok fill:#e6f4ea,stroke:#2e7d32,color:#1b3d1f
  classDef warn fill:#fff4e0,stroke:#e08a00,color:#4a3000
  classDef err fill:#fde8e8,stroke:#c62828,color:#4a0e0e
```

Los números siguen la guía del curso: disparador (1), decisión por similitud (2), rutas de resultado (3), ERP con API Key (4), ruta de error (5) y persistencia (6). Verde: el caso termina registrado. Naranja: va a una persona. Rojo: falla técnica.

**Autenticación de cada integración**

| Integración | Mecanismo | Dónde vive el secreto |
|---|---|---|
| Webhook de entrada | Token en cabecera `X-Calbuco-Token` (Header Auth) | Credencial n8n «Calbuco Webhook Token» |
| ERP simulado (facturas y maestro de proveedores) | API Key en cabecera `X-API-Key` | Credencial n8n «Calbuco ERP API Key» |
| Gemini (embeddings) | API Key en cabecera `x-goog-api-key` | Credencial n8n «Calbuco Gemini clave (AI Studio)» |
| Gemini (modelo del agente) | API Key de AI Studio | Credencial n8n «Calbuco Gemini Chat (AI Studio)» |
| Formulario de Finanzas | Basic Auth (usuario y contraseña) | Credencial n8n «Calbuco Finanzas (Basic Auth)» |
| Correo saliente | SMTP con contraseña de aplicación de Gmail | Credencial n8n «Calbuco Gmail SMTP» |
| PostgreSQL y pgvector | Usuario y contraseña | Credenciales n8n y `.env` local |

## 3. Instalación

Requisitos: Docker Desktop, Git, una cuenta de ngrok con dominio de desarrollo, una clave de Google AI Studio, una cuenta de Gmail con contraseña de aplicación y la carpeta del laboratorio del curso (para el simulador `servidor.py`).

**Paso 1. Clonar y preparar el entorno**

```bash
git clone https://github.com/drescas0999-collab/proyecto-Calbuco-caso-B.git
cd proyecto-Calbuco-caso-B
cp .env.example .env
mkdir api-lab
cp "<carpeta del laboratorio>/api-lab/servidor.py" api-lab/
```

Abre `.env` y completa las cuatro variables. Cada una tiene un comentario con el tipo de valor que espera. En Windows, revisa que el archivo se llame `.env` y no `.env.txt`.

**Paso 2. Levantar los servicios**

```bash
docker compose up -d
docker compose ps
```

Espera a que `postgres` y `pgvector` aparezcan como `healthy` antes de seguir.

**Paso 3. Crear las bases y las tablas**

```bash
docker compose exec postgres createdb -U n8n calbuco
docker compose exec -T postgres psql -U n8n -d calbuco < sql/schema.sql
docker compose exec -T pgvector psql -U rag -d conocimiento < sql/schema-conocimiento.sql
```

**Paso 4. Abrir el túnel** (en otra terminal, que queda abierta)

```bash
ngrok http --url=<tu-dominio>.ngrok-free.dev 5690
```

Usa el mismo dominio que pusiste en `URL_PUBLICA`.

**Paso 5. Crear las credenciales en n8n**

Entra a `http://localhost:5690`, crea tu cuenta de propietario y luego estas 8 credenciales (menú *Credentials*):

| Nombre | Tipo | Datos |
|---|---|---|
| Calbuco PostgreSQL (laboratorio) | Postgres | host `postgres`, base `calbuco`, usuario `n8n`, contraseña de `.env` |
| Calbuco pgvector (laboratorio) | Postgres | host `pgvector`, base `conocimiento`, usuario `rag`, contraseña de `.env` |
| Calbuco ERP API Key | Header Auth | nombre `X-API-Key`, valor = `API_KEY_LAB` de `.env` |
| Calbuco Gemini clave (AI Studio) | Header Auth | nombre `x-goog-api-key`, valor = tu clave de AI Studio |
| Calbuco Gemini Chat (AI Studio) | Google Gemini (PaLM) API | tu clave de AI Studio |
| Calbuco Finanzas (Basic Auth) | Basic Auth | usuario y contraseña que usará Finanzas |
| Calbuco Gmail SMTP | SMTP | `smtp.gmail.com`, puerto 465, SSL, tu correo y su contraseña de aplicación |
| Calbuco Webhook Token | Header Auth | nombre `X-Calbuco-Token`, valor = un token largo y aleatorio |

**Paso 6. Importar los workflows en este orden**

Menú *Workflows → Import from File*, uno por uno:

1. `workflows/02_Subflujo_Registrar_log.json`
2. `workflows/03_Subflujo_Consultar_factura_en_el_ERP.json`
3. `workflows/04_Subflujo_Controlar_duplicados.json`
4. `workflows/05_Subflujo_Recordar_a_Finanzas.json`
5. `workflows/06_Error_Workflow.json`
6. `workflows/01_Claudio_Casneur_AgenteAvance2.json` (el principal)
7. `workflows/07_Base_de_conocimiento_carga.json`

Al importar, n8n asigna IDs nuevos. Por eso, en cada workflow:

- abre cada nodo con un candado rojo y elige su credencial de la tabla anterior;
- en los nodos que llaman a un subflujo (`Log: …`, `Controlar duplicados`, `Recordar a Finanzas`, `consultar_estado_factura_erp`) elige el subflujo de la lista;
- en *Settings → Error Workflow* de los 5 workflows de proceso, elige «Calbuco Caso B - Error Workflow»;
- en los nodos de correo, cambia `cursoskillnest@gmail.com` y sus alias por tu correo.

**Paso 7. Cargar la base de conocimiento**

Abre «Base de conocimiento (carga)» y pulsa *Execute workflow*. Debe terminar con 4 documentos y vectores de 3072 valores.

**Paso 8. Publicar**

Publica (*Publish*), en este orden: los 4 subflujos, el Error Workflow y el workflow principal. Los subflujos tienen que estar publicados: la herramienta del agente no llama a un subflujo sin publicar.

**Comprobar que quedó bien**

```bash
curl -i -X POST "https://<tu-dominio>.ngrok-free.dev/webhook/calbuco-caso-b-agente" -F "asunto=prueba" -F "texto=prueba"
```

Debe responder `403 Authorization data is wrong!`: el webhook está protegido. La misma llamada con `-H "X-Calbuco-Token: <tu token>"` debe responder 200.

## 4. Uso

**Qué dispara el flujo.** Un `POST` a `https://<tu-dominio>.ngrok-free.dev/webhook/calbuco-caso-b-agente`, en `multipart/form-data`, con la cabecera `X-Calbuco-Token` y tres campos: `asunto`, `texto` y `adjunto` (opcional en una consulta, obligatorio en un aviso de documento). Representa el correo del proveedor.

```bash
curl -X POST "https://<tu-dominio>.ngrok-free.dev/webhook/calbuco-caso-b-agente" \
  -H "X-Calbuco-Token: <tu token>" \
  -F "asunto=Factura F-961" \
  -F "texto=Estimados, adjunto la factura F-961. Saludos, Ferretería Andes." \
  -F "adjunto=@pruebas/adjuntos/F-961.pdf"
```

También sirve la colección `postman/Calbuco_caso_B.postman_collection.json`: define las variables `url_publica` y `token`, y elige el archivo en el campo `adjunto`.

**Qué responde.** Un JSON con el `caso_id` y el último paso del caso, por ejemplo:

```json
{"caso_id": "CB-152", "paso": "decisión del negocio", "dato_clave": "registro #24 · Pendiente · F-974 · $500001 supera $500.000: decide la Jefatura de Finanzas (aviso enviado)"}
```

**Qué resultado produce**

| Situación | Resultado |
|---|---|
| Factura válida hasta $500.000, proveedor vigente | Registro **Aprobado** |
| Factura de más de $500.000 | Registro **Pendiente** y correo a Finanzas con el enlace al formulario |
| Finanzas responde el formulario | Registro **Cerrado** con decisión, fecha y responsable |
| Mismo folio y proveedor otra vez | Se vincula al registro existente; no se duplica |
| Proveedor suspendido o inexistente, adjunto ilegible, montos que no cuadran, formato no admitido | Registro **Contingencia** y correo a la analista |
| Consulta por el estado de una factura | El agente consulta el ERP y responde (respuesta simulada); una factura observada va a la analista |
| Correo que no se parece a ninguna regla del caso | Correo a la analista, sin llamar al agente |
| ERP caído (500 después de 3 intentos) | El webhook responde 500; el Error Workflow registra una falla transitoria y avisa a la analista |
| Pendiente sin decisión después de 24 horas | Recordatorio por correo a Finanzas (se revisa cada hora) |

**Ver la historia de un caso**

```sql
SELECT paso, dato_clave, creado_en FROM registro_logs WHERE caso_id = 'CB-152' ORDER BY id;
```

Las pruebas ejecutadas, con su resultado esperado y obtenido, están en [`pruebas/Claudio_Casneur_RegistroPruebas.md`](pruebas/Claudio_Casneur_RegistroPruebas.md).

## 5. Limitaciones conocidas

- **La entrada no es un buzón real.** El correo del proveedor llega como un `POST` al webhook (desde Postman o `curl`). Conectar la casilla de Adquisiciones (IMAP o Gmail) queda en el roadmap.
- **La respuesta al proveedor es simulada.** Cuando el agente responde una consulta, el texto queda armado en el nodo, pero no se envía. Solo se envían los correos internos (Finanzas y analista).
- **El ERP es el simulador del laboratorio** (`api-lab`): 45 facturas fijas y 5 códigos de proveedor. No es un ERP real.
- **Umbral de similitud ajustado al límite.** La derivación por distancia usa 0,39, calibrado con 31 correos. Hay solo 0,016 entre los correos del caso y los fuera de tema, y un correo muy corto del caso llegó a 0,3929 y fue a la analista. Falta una banda de duda (por ejemplo 0,37 a 0,41) medida con más correos.
- **El Error Workflow solo corre en ejecuciones de producción.** En una ejecución manual desde el editor, la falla se ve en el lienzo pero no se registra.
- **Un solo correo con alias.** Finanzas y la analista son alias de la misma cuenta de Gmail (`+finanzas`, `+analista`). Con personas reales, cada una tendría su casilla.
- **Gemini es un servicio externo.** Se acepta porque los datos son sintéticos. Con datos reales haría falta un acuerdo de tratamiento de datos o un modelo propio.
- **Un documento por correo, hasta 10 MB, en PDF, JPG o PNG.** Word y los correos con varios adjuntos van a Contingencia.
- **El túnel depende del equipo.** El dominio de ngrok es fijo, pero el agente de ngrok y Docker tienen que estar abiertos en el notebook para que la URL responda.
- **Pruebas manuales.** Las 7 pruebas del registro se ejecutaron a mano contra la URL pública; no hay una batería automática.

El estado de cada componente está en [`docs/backlog-16-componentes.md`](docs/backlog-16-componentes.md).
