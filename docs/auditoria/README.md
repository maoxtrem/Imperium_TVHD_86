# Auditoría de Imperium TVHD

Este documento reúne el diagnóstico previo a la refactorización. El código de referencia es [95eb469](https://github.com/maoxtrem/Imperium_TVHD_86/tree/95eb4695c8c5985927a2907478669240ee228884) de `auth-unificada-86`. Fecha de revisión 27 de diciembre de 2026. APK de referencia 0.0.3, código 93.

La revisión parte del código fuente. Las fases 4, 5, 6 y 9 incluyen además comprobaciones aisladas con datos ficticios. La fase 7 identifica la versión 86 en el manifiesto base. La fase 8 coteja hashes, manifiestos y certificados JAR de las APK guardadas 91–93. Queda pendiente validar la firma con apksigner y la descarga activa del VPS. Los esquemas corresponden al repositorio. Faltan el inventario de la base desplegada, las pruebas en Fire TV y la validación con proveedores reales. Ninguna propuesta implica que se haya migrado producción.

**Alcance desde la fase 5.** El trabajo se concentra en la APK, Pair y el panel. El bloqueo de la IP del VPS por el proveedor en el Web Player sigue pendiente de investigación separada.

**Estado de cierre.** Las diez fases están documentadas. La fase 10 incluye pruebas locales con SQLite. La validación en MariaDB, la carga de los servicios desplegables y la reversión en dispositivos siguen pendientes.

## Plan de implementación propuesto

[Plan maestro de refactorización de la APK, Pair y el panel](PLAN-MAESTRO-REFACTORIZACION.md). Consolida las fases F1–F10 en el modelo lógico, la migración y las etapas E0–E8. La primera etapa propuesta es verificar la restauración y medir la versión estable en un laboratorio aislado. La [implementación de la fase 1 original](FASE-01-IMPLEMENTACION.md) añade el modelo paralelo de laboratorio. La activación en producción sigue pendiente.

### Investigación complementaria para E0–E3

[Múltiples DNS, sincronización de usuarios por API y resolución de duplicados](investigacion-multiples-dns.md). Incluye proveedores sin API, seis comprobaciones aisladas y 18 casos de aceptación propuestos.

## Índice y estado

| Fase | Tema | Estado |
|---|---|---|
| 1 | Arquitectura y datos | Documentada aquí |
| 2 | [Autenticación, MAC, DNS y QR](fase-02-autenticacion.md) | Diagnóstico y criterios de prueba |
| 3 | [Usuarios, listas, revocación y vencimientos](fase-03-usuarios-listas-vencimientos.md) | Diagnóstico y 16 pruebas propuestas |
| 4 | [Catálogo, categorías, películas y series](fase-04-catalogo-categorias-peliculas-series.md) | Diagnóstico, comprobaciones aisladas y 16 pruebas propuestas |
| 5 | [Reproducción y rendimiento de la APK y el panel](fase-05-reproduccion-rendimiento-apk-panel.md) | Simulaciones aisladas y 18 pruebas propuestas |
| 6 | [Sincronización del panel, Pair y la APK](fase-06-sincronizacion-panel-pair-apk.md) | Diagnóstico, comprobaciones aisladas y 16 pruebas propuestas |
| 7 | [Permisos, credenciales y seguridad](fase-07-permisos-credenciales-seguridad.md) | Manifiesto base, diagnóstico y 16 pruebas propuestas |
| 8 | [Versiones y distribución de la APK](fase-08-versiones-distribucion-apk.md) | Cotejo de APK 91–93 y 18 pruebas propuestas |
| 9 | [Navegación, control remoto y accesibilidad de la APK](fase-09-navegacion-control-remoto-accesibilidad.md) | 4 comprobaciones aisladas y 20 pruebas propuestas |
| 10 | [Pruebas integrales, carga y reversión](fase-10-pruebas-integrales-carga-reversion.md) | Ensayo local, 16 recorridos y 6 perfiles de carga propuestos |

## Fase 1 · Arquitectura y modelo actual

La APK llama a `/api/services` del panel. El panel delega en Pair. El móvil entrega los datos de acceso mediante una sesión QR temporal. El Web Player tiene su propia sesión y comparte la resolución de proveedores con Pair. Los dos servicios usan la misma base MariaDB según [Compose](../../deploy/docker-compose.prod-86.yml).

### Inventario de datos

| Tabla | Clave y responsabilidad actual |
|---|---|
| devices | MAC primaria, device único, proof, seen, mode, expires, payload, client y revision. Guarda asignaciones administrativas. |
| imperium_device_profiles | MAC primaria y tipo de equipo. Ambos servicios declaran esta tabla. |
| tv_lists | Clave compuesta (device, id). Guarda listas cifradas de la APK, incluidas las de inicio de sesión. |
| tv_settings | id y configuración JSON. El catálogo de DNS sincronizado está en id 2. |
| panel_records | id, kind y data en JSON. Incluye dns, user, login y settings. El índice (kind, mac_key) extrae mac, mientras los accesos automáticos usan deviceMac. |
| demo_windows | device, inicio y fin de la prueba. |
| trials | Códigos de prueba, habilitación, dispositivo y vencimiento. |
| web_login_limits | Intentos y periodo por identificador. |
| imperium_releases | Compilaciones publicadas, hash, obligatoriedad y revisión. Se crea desde el módulo de versiones. |

Fuentes: [esquema de Pair](../../pair/mariadb.sql), [esquema del panel](../../source/mariadb.sql), [versiones](../../android/release.mjs). Las relaciones principales se mantienen mediante código y campos JSON. No hay claves foráneas declaradas entre estas tablas en los dos esquemas revisados.

### Hallazgos y consecuencias posibles

| ID | Prioridad | Evidencia en código | Efecto a comprobar |
|---|---|---|---|
| F1-01 | Alta | [Pair](../../pair/pair-worker.mjs) guarda tv_lists y login sin cambiar necesariamente devices.mode. [El panel](../../source/page.html) muestra “Acceso desde APK” según observaciones. | Una MAC pendiente puede tener listas válidas. No deducir permisos de mode. |
| F1-02 | Alta | devices.expires y el until de cada lista se consultan por separado. | Un solo vencimiento en la pantalla puede confundir a quien tiene varias cuentas. |
| F1-03 | Alta | [loginProvider](../../pair/public-host.mjs) recibe usuario y proveedores, sin dispositivo. | Un nombre repetido puede resolver al proveedor de otra cuenta o quedar ambiguo. |
| F1-04 | Alta | Un usuario sin coincidencia recibe una indicación de usar QR. | El administrador no recibe una solicitud persistente por usuario y equipo. |
| F1-05 | Alta | [tv.html](../../android/assets/tv.html) usa storeKey por base Xtream o manual, e historyKey deriva de esa clave. | Favoritos e historial pueden cruzarse entre cuentas de un mismo equipo. |
| F1-06 | Media | Pair exige coincidencia de ID y URL original para devolver una lista vinculada. | Cambiar URL puede ocultarla. Revalidar el nuevo destino antes de trasladar credenciales. |
| F1-07 | Alta | Las asignaciones de devices.payload y las de tv_lists se combinan al leer. La acción revoke limpia las del panel. | Desvincular las listas del panel no equivale a cerrar todas las sesiones del equipo. |
| F1-08 | Media | La búsqueda por username extrae JSON y el esquema no declara un índice específico para esa expresión. | Medir con EXPLAIN y datos representativos antes de elegir índices. |

### Modelo propuesto para discusión

```mermaid
erDiagram
    PROVIDERS ||--o{ ACCOUNTS : contiene
    DEVICES ||--o{ DEVICE_ACCOUNTS : vincula
    ACCOUNTS ||--o{ DEVICE_ACCOUNTS : admite
    DEVICE_ACCOUNTS ||--o{ PLAYLISTS : habilita
    DEVICES ||--o{ LOGIN_REQUESTS : solicita
    DEVICES ||--o| DEMO_WINDOWS : utiliza
```

- **providers** mantiene una identidad estable aunque cambie la URL. Registrar por separado la revisión del destino autorizado.
- **accounts** identifica una cuenta por proveedor e ID externo estable. Si falta ese ID, usar proveedor y usuario con las reglas de mayúsculas del proveedor. El vencimiento del servicio pertenece a la cuenta.
- **device_accounts** mantiene una fila única por dispositivo y cuenta con estado de vinculación, origen y último acceso. Una cuenta vencida no desactiva las demás.
- **login_requests** identifica el intento pendiente por equipo y usuario, con caducidad y proveedor opcional. No guardar la contraseña. Todavía puede no existir una cuenta.
- **playlists** necesita una clave estable para preservar selección, favoritos e historial. Definir en fase 3 el tratamiento de listas M3U independientes y de las demos. La sincronización de historial entre equipos sigue abierta.
- Conservar el identificador interno, la MAC visible y la configuración de versiones existente. No usar la MAC como prueba de identidad.

### Antes de migrar

1. Comparar el esquema desplegado con el repositorio. Contar por origen, detectar huérfanos y duplicados sin exportar secretos.
2. Probar la restauración de un respaldo aislado. Preservar las claves de cifrado y derivación fuera del repositorio.
3. Crear relaciones nuevas de forma aditiva. Comparar resultados antiguos y nuevos por equipo, incluyendo varias cuentas y listas vencidas.
4. Mantener lectura anterior y reversión durante la transición. No borrar datos originales hasta validar paridad y una restauración completa.
5. Registrar cada decisión con su hallazgo, prueba, resultado y versión. No mezclar cambios de comportamiento con esta auditoría.
