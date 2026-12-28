# Plan maestro de refactorización de Imperium TVHD

**APK Android y Fire TV · Pair · Panel**  
27 de diciembre de 2026 · Rama `auth-unificada-86` · [Base auditada 09ef04a](https://github.com/maoxtrem/Imperium_TVHD_86/tree/09ef04ab6e18ce36146b4074d0299137f5435daf) · [Índice de las diez fases](README.md)

**Estado: propuesta de diseño.** No se han ejecutado migraciones, publicado compilaciones ni cambiado servicios. El Web Player queda fuera del plan. La numeración F1–F10 identifica las auditorías. E0–E8 indica el orden propuesto de implementación.

## 1. Decisión de arquitectura

Empezar con un laboratorio recuperable y la identidad de los datos. Mantener el panel y Pair como dos servicios sobre MariaDB. Conservar el contrato de las APK instaladas mientras se introduce el nuevo por capacidades. Evitar una reescritura simultánea de los tres componentes.

| Responsable | Datos y decisiones a su cargo | Límite |
|---|---|---|
| Panel | Proveedores y destinos aprobados, políticas, asignaciones solicitadas, configuración deseada y publicaciones | Distingue guardado, recepción por Pair y aplicación en cada TV. |
| Pair | Registro de equipo, resolución de cuenta, validación, vínculos efectivos, listas autorizadas, vigencia y recibos | Es el único escritor del acceso efectivo. El panel solicita operaciones identificadas y consulta su resultado. |
| APK | Interacción, selección, preferencias, caché, catálogo, reproducción y revisión aplicada | Revalida el acceso antes de reutilizar datos. Una selección local no concede autorización. |
| Proveedor | Estado externo de la cuenta y contenido disponible | Consultar exclusivamente el destino aprobado para esa cuenta. |

Conservar inicialmente /api/services como entrada compatible y el puente interno hacia Pair. El panel recibe el QR móvil y entrega el canje a la misma lógica que el acceso manual. Mantener https://panel.imperiumtvhd.com/vs_vps.apk como descarga directa. Toda evolución de mensajes debe aceptar clientes antiguos sin interpretar campos ausentes como confirmaciones.

## 2. Acceso esperado en una TV compartida

[Investigación complementaria de múltiples DNS](investigacion-multiples-dns.md). Antes de E3, clasificar las API en E0, preparar el directorio por ámbito en E1 y ensayar su sincronización en E2. Una coincidencia única con cobertura parcial no basta para decidir el destino. Si hay ambigüedad, usar elección explícita o asignación del intento.

```mermaid
flowchart TD
    A["Abrir APK y reconocer equipo"] --> B{"¿Hay lista seleccionada autorizada?"}
    B -->|Sí| C["Restaurar el contexto de esa lista"]
    B -->|No o cambiar usuario| D["Usuario y contraseña o QR"]
    D --> E{"¿Existe destino fiable y único?"}
    E -->|Sí| F["Validar con ese proveedor"]
    E -->|No| G["Elegir servicio en móvil o solicitar asignación"]
    G --> H{"¿Destino confirmado e intento vigente?"}
    H -->|Sí| F
    H -->|No| I["Esperar o renovar el intento"]
    F --> J{"¿Acceso válido?"}
    J -->|Sí| K["Confirmar vínculo y lista en una transacción"]
    K --> C
    J -->|No| L["Informar sin alterar otros accesos"]
```

- **Primer contacto.** Registrar el equipo de forma idempotente. Mostrarlo como conocido sin acceso si carece de vínculos. Una solicitud pendiente pertenece al intento de ese usuario. La TV puede seguir teniendo otras cuentas válidas.
- **Resolución con 1 o 100 DNS.** Usar elección explícita autorizada, vínculo confirmado de equipo y cuenta, asignación fiable o único proveedor habilitado si no hay conflicto. Un nombre coincidente en otra TV no basta. Si solo el proveedor conoce al usuario y hay varios destinos sin correspondencia, el nombre por sí solo no determina el DNS. Ofrecer selección por nombre comercial en el móvil o asignación en el panel. No pedir una URL al cliente ni recorrer servidores con sus credenciales.
- **Acceso manual y QR.** La asignación indica dónde validar. Activar solo tras una respuesta válida. Vincular el intento al equipo autenticado, con caducidad y canje único. Al repetir una confirmación devolver el resultado anterior sin volver a enviar la contraseña. Una vez confirmado, la TV entra automáticamente. Si caduca, solicitar credenciales nuevas.
- **Cambio de titular.** Si A y B usan la misma TV, conservar la MAC y crear vínculos separados. Ante un fallo de B no abrir A automáticamente. Mantener perfiles separados, con protección configurable para volver a uno existente. Un traslado a otra TV debe confirmar el destino antes de retirar el origen.
- **Acciones distintas.** Cerrar sesión invalida la sesión activa. Retirar una asignación elimina solo ese origen. Desvincular revoca todos los orígenes de esa cuenta en ese equipo. Retirar el equipo exige confirmación explícita, invalida sus sesiones y conserva la trazabilidad mínima y la ventana de demo.

## 3. Modelo lógico objetivo

Nombres propuestos para la futura migración. Conservar identificadores heredados mediante equivalencias. Usar claves internas opacas, relaciones explícitas, horas UTC y revisiones crecientes por ámbito. No usar URL, contraseña o MAC como clave de una lista.

```mermaid
erDiagram
    PROVIDERS ||--o{ PROVIDER_ENDPOINTS : publica
    PROVIDERS ||--o{ ACCOUNTS : identifica
    DEVICES ||--o{ DEVICE_ACCOUNTS : conserva
    ACCOUNTS ||--o{ DEVICE_ACCOUNTS : vincula
    DEVICE_ACCOUNTS ||--o{ LINK_SOURCES : justifica
    DEVICE_ACCOUNTS o|--o{ PLAYLISTS : autoriza
    DEVICES ||--o{ PLAYLISTS : recibe
    DEVICES ||--o{ LOGIN_REQUESTS : inicia
    DEVICES ||--o| DEMO_WINDOWS : limita
    DEVICES ||--o{ DEVICE_RECEIPTS : confirma
```

### Identidad y acceso

| Entidad | Campos esenciales | Unicidad y reglas |
|---|---|---|
| devices | id, legacy_device, mac, device_type, type_override, last_seen, status | Conservar los valores existentes únicos. La MAC visible no autentica. Separar detección de preferencia manual. |
| providers / provider_endpoints | provider_id, nombre, estado, endpoint_id, origen, revisión, aprobación | Un destino activo por proveedor en la primera etapa. Editar el dominio crea una revisión que requiere revalidación. |
| accounts | id, provider_id, external_id, username_key, estado externo, expires_at, expiry_kind, verified_at | Único por proveedor e ID externo estable. Si falta, aplicar reglas de usuario del proveedor y enviar conflictos a revisión. |
| device_accounts | id, device_id, account_id, estado, starts_at, ends_at, revoked_at, revision | Único por equipo y cuenta. La revocación local prevalece en ese equipo. |
| link_sources | link_id, origen, referencia, estado | Único por vínculo, origen y referencia. Distinguir asignación administrativa y acceso validado. Un registro histórico de login no otorga acceso. |
| playlists | id, device_id, link_id opcional, tipo, source_key, secret_ref, estado, revision | Única por equipo y clave estable de origen. El vínculo debe pertenecer al mismo equipo. Una M3U independiente puede carecer de cuenta. La demo exige ventana válida. |
| login_requests | id, device_id, usuario de referencia mínimo, provider_id opcional, estado, expires_at, operation_id | Indexar estado y caducidad. Una operación repetida devuelve el mismo resultado. No guardar la contraseña en pendientes. |
| demo_windows | device_id, started_at, expires_at | Una ventana original de 24 horas por equipo. No reiniciar por cambio de usuario o reinstalación identificable. |
| sessions | id, device_id, link_id o alcance, expiración, revocación | Sesión limitada al recurso autorizado. No reutilizar un canje QR como sesión permanente. |

**Vigencia efectiva.** Si hay revocación o falta un origen válido, denegar ese vínculo. Para restricciones aplicables, inicio = máximo de inicios y fin = mínimo de finales. Incluir el inicio y excluir el fin. Distinguir fecha conocida, ilimitada confirmada y desconocida. Una interrupción no debe ampliar una autorización caducada ni borrar una cuenta. Sin evidencia válida suficiente, pedir revalidación. La renovación externa actualiza la cuenta y la ampliación administrativa afecta al vínculo elegido.

**Ejemplo de aceptación.** Una TV tiene una cuenta de P1 hasta las 18:00 UTC y otra de P2 hasta las 22:00 UTC. A las 18:00 se bloquea solo P1. La TV conserva la MAC, puede abrir P2 y no mezcla favoritos. Al renovar P1 se recupera su lista con el mismo ID, siempre que el vínculo siga autorizado.

### Sincronización, seguridad y distribución

| Entidad o almacenamiento | Diseño propuesto |
|---|---|
| settings_revisions | Clave por ámbito, destinatario y revisión. Contenido permitido, versión de esquema y referencia a secretos. Separar apariencia, demo, DNS y asignaciones. |
| delivery_outbox | operation_id único, ámbito, revisión, destino, intentos, próxima ejecución, estado y error clasificado. Insertar con el cambio deseado en la misma transacción. |
| device_receipts | Una fila por equipo y ámbito con revisión entregada, aplicada, fecha y error. No confundir última conexión con aplicación. |
| secret_refs | Referencia, propósito, versión de clave y valor protegido. Mantener claves fuera de la base y del repositorio. Separar identidad, comunicación interna, datos y enlaces temporales. Proteger también la copia de demo en Pair. |
| imperium_releases | Conservar código, nombre, hash, obligatoriedad, fecha y revisión. Añadir evidencia de firma y compatibilidad. Registrar por separado compilación incluida, publicada, servida e instalada observada. |
| legacy_map / audit_events | Equivalencia única por tabla, clave original y tipo objetivo. Registrar operación, revisión, actor, resultado y hora sin secretos, enlaces autenticados ni MAC completas. |

**Consistencia.** El panel guarda solicitud y tarea juntas. Pair valida la identidad del emisor y la revisión del destino, procesa una vez cada operación y confirma después de persistir. Rechazar revisiones antiguas y detectar un mismo número con contenido distinto. Una revisión de ajustes debe cubrir todo el contenido efectivo, no solo la demo. La APK confirma únicamente después de aplicar. En versiones anteriores, mostrar «Aplicación sin confirmar». Reanudar tareas duraderas tras reinicios y conciliar diferencias por destino.

**Datos locales de la APK.** La selección, favoritos y progreso se identifican por perfil y lista. El catálogo usa lista, revisión, sección e ID externo, con pertenencias ordenadas por categoría. Contar elementos distintos y distinguir conteo desconocido de cero. Conservar especiales de temporada 0. Diferenciar vacío válido, respuesta incompleta y error. No copiar el catálogo entero a MariaDB como requisito de este diseño.

## 4. Migración sin sustituir la instalación actual

| Origen actual | Destino | Control antes de cambiar la lectura |
|---|---|---|
| devices e imperium_device_profiles | devices y equivalencias | Misma identidad, MAC y preferencia manual. Revisar duplicados sin generarlos de nuevo. |
| panel_records.dns y tv_settings id 2 | providers y destinos | Comparar ambas copias y resolver conflictos de origen antes de enviar credenciales. |
| panel_records.user, login y devices.payload | accounts, vínculos y orígenes | Separar derechos vigentes de observaciones históricas. No activar coincidencias ambiguas. |
| tv_lists y asignaciones administrativas | playlists y referencias protegidas | Cada lista queda trazada, incluyendo M3U. No fusionar por título o URL. Preservar selección y configuración local. |
| panel_records.settings y tv_settings id 1 e id 3 | ajustes versionados y restricciones por vínculo | Contrastar demo, temas y fechas. Mantener compatibilidad hasta identificar consumidores del id 3. |
| demo_windows, trials e imperium_releases | Ventanas, códigos y publicaciones conservados | No reiniciar demos, reactivar códigos ni rebajar la versión publicada. |

1. Inventariar el esquema realmente desplegado y fijar una línea base por dispositivo, cuenta y lista. Restaurar en laboratorio con las claves correspondientes.
2. Crear estructuras aditivas en una etapa posterior. Copiar por lotes reanudables con equivalencias estables y aislar conflictos. Ejecutar dos veces y verificar que la segunda pasada no duplique filas.
3. Mantener una única ruta de escritura autorizada por operación. Proyectar cambios para compatibilidad y comparar lecturas antiguas y nuevas sin consultar dos veces al proveedor. Clasificar cada diferencia como prevista, corregible o bloqueante.
4. Activar por grupos de ensayo. Reconciliar escrituras posteriores al respaldo, incluidas revocaciones. Solo retirar campos antiguos tras demostrar paridad y reversión. Si una lectura antigua reabre permisos, bloquear el recurso afectado hasta conciliarlo.

## 5. Orden de implementación y condiciones de avance

Cada etapa debe entregarse por separado en una futura intervención. Los identificadores I y C remiten a la [matriz de fase 10](fase-10-pruebas-integrales-carga-reversion.md). Ninguna etapa está implementada por este documento.

| Etapa y dependencia | Alcance y auditorías | Condición para avanzar | Vuelta atrás |
|---|---|---|---|
| E0 · Preparación | [F1](README.md#fase-1--arquitectura-y-modelo-actual), [F7](fase-07-permisos-credenciales-seguridad.md), [F8](fase-08-versiones-distribucion-apk.md), [F10](fase-10-pruebas-integrales-carga-reversion.md). Inventario, imágenes inmutables, respaldo restaurado, pruebas de referencia y aislamiento. Resolver el script de producción ausente y la prueba de APK fija. | Restauración legible, firma verificada y recorrido inicial registrado. I01, I13, I16 y C1. | Desechar el laboratorio sin afectar servicios activos. |
| E1 · Protección y datos, tras E0 | [F1](README.md#fase-1--arquitectura-y-modelo-actual), [F7](fase-07-permisos-credenciales-seguridad.md). Autorización administrativa explícita, límites del puente, secretos y equivalencias. Crear el esquema aditivo y comparar datos. | Ningún vínculo sin explicar, secreto visible o permiso ampliado. Ensayar rotación sin alterar MAC. | Mantener lectura anterior y claves compatibles. No eliminar tablas. |
| E2 · Entrega fiable, tras E1 | [F6](fase-06-sincronizacion-panel-pair-apk.md). Corregir recuperación en Node, tareas persistentes, revisiones, catálogo de destinos y estados del panel. | I07, I08, I15 y C3. Una entrega tardía no sustituye otra nueva. | Detener consumidores nuevos y conservar tareas para conciliación. |
| E3 · Acceso y QR, tras E2 | [F2](fase-02-autenticacion.md), [F7](fase-07-permisos-credenciales-seguridad.md). Alta idempotente, resolución única, solicitudes pendientes, canje móvil y confirmación atómica de vínculo y lista. | I01–I04. Una TV registra varias cuentas sin probar contraseñas en servidores ajenos. | Retirar el flujo nuevo por grupo. Mantener pendiente lo ambiguo y preservar vínculos. |
| E4 · Ciclo de listas, tras E3 | [F3](fase-03-usuarios-listas-vencimientos.md), [F6](fase-06-sincronizacion-panel-pair-apk.md). Vencimiento, renovación, demo, traslado, revocación y preferencias separadas. | I04–I06, I08 y C4. Revocar una cuenta deja intactas las demás. | Recuperar proyección compatible tras conciliar revocaciones y fechas. |
| E5 · Catálogo, tras E4 | [F4](fase-04-catalogo-categorias-peliculas-series.md). Adaptadores Xtream y M3U, conteos, portadas, episodios y cancelación de lecturas antiguas. | I09 e I11. Paridad por lista, identificadores y orden con catálogos de prueba. | Desactivar el lector nuevo y descartar solo su caché derivada. |
| E6 · Reproducción y mando, tras E5 | [F5](fase-05-reproduccion-rendimiento-apk-panel.md), [F9](fase-09-navegacion-control-remoto-accesibilidad.md). Un propietario de audio y vídeo, un intento activo, tiempo total acotado, pistas por capacidad y retorno de foco. | I10–I12. Medir primer fotograma, cambio de canal, errores y mando físico en ambos equipos. | Recuperar motor y navegación estables sin borrar preferencias. |
| E7 · Actualización piloto, tras E6 | [F8](fase-08-versiones-distribucion-apk.md), [F9](fase-09-navegacion-control-remoto-accesibilidad.md). Diálogo con versión real, actualización opcional, descarga directa, firma, retorno y limpieza privada. | I13–I14 y C6. Probar 91 y 92 a 93 y estable a candidata. Conservar MAC, dos listas y favoritos. | Publicar en el entorno de ensayo una corrección firmada con código superior. |
| E8 · Validación integral, tras E7 | [F10](fase-10-pruebas-integrales-carga-reversion.md). Repetir I01–I16 y C1–C6 frente a la estable. Ensayar caída, recuperación y convivencia entre clientes. | Evidencia completa y decisión explícita de publicación. | Aplicar el procedimiento de recuperación de fase 10 y repetir los recorridos críticos. |

**Primera entrega futura propuesta: E0.** Preparar una copia aislada con MariaDB, panel y Pair. Registrar las versiones que responde la ruta directa, verificar los certificados, restaurar un respaldo y capturar una línea base de dos equipos y dos cuentas en una MAC. No iniciar la migración si se desconoce qué respaldo y qué claves permiten recuperar los datos.

## 6. Criterios de salida y decisiones abiertas

Los 2.000 estados satisfactorios de la fase 10 corresponden a SQLite en memoria. No establecen la capacidad del VPS. Usar tres mediciones equivalentes por versión y separar fallos inyectados. Como umbrales provisionales de investigación, usar un aumento de p95 por ruta superior al 20 % o más del 1 % de errores imprevistos durante dos minutos consecutivos. Medir también espera de conexiones, tareas pendientes y tiempo de recuperación.

**Detener el piloto** ante pérdida de identidad, listas mezcladas, revocación revertida, exposición de secretos, instalación de otra compilación o una pantalla crítica sin salida por mando. Conservar evidencia saneada y no sobrescribir la base original. Una copia restaurada debe incluir las escrituras válidas posteriores, en especial revocaciones.

| Decisión por validar | Punto de partida recomendado | Resolver antes de |
|---|---|---|
| Proveedores que solo admiten HTTP | Inventario y tratamiento individual. Evitar enviar secretos por un destino nuevo sin autorización. | E3 |
| Identificación sin correspondencia fiable | Selección móvil por nombre o asignación administrativa, con solicitud caducable. | E3 |
| TV compartida y límite de listas | Separar perfiles y proteger el cambio de titular. Aplicar una política común sin truncar listas existentes. | E4 |
| Vigencia desconocida o caída del proveedor | Exigir evidencia vigente para conceder acceso y conservar los datos para reintento. Definir el plazo de revalidación. | E4 |
| Capacidad, pérdida aceptable y tiempo de restauración | Medir en laboratorio y acordar objetivos. Cero pérdidas admitidas de vínculos y revocaciones confirmados. | E8 |

La distribución actual es global. Hacer el piloto en un entorno independiente hasta que exista segmentación comprobada. No marcar obligatoria una versión antes de validar el retorno del instalador, la recuperación y la compatibilidad con los clientes que permanezcan en versiones anteriores.
