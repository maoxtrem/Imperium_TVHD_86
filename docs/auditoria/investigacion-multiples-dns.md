# Investigación complementaria · Resolución de usuarios con múltiples DNS

[Plan maestro](PLAN-MAESTRO-REFACTORIZACION.md) · [Fase 2](fase-02-autenticacion.md) · [Fase 3](fase-03-usuarios-listas-vencimientos.md) · [Base f0adafa](https://github.com/maoxtrem/Imperium_TVHD_86/tree/f0adafa255b050c95f790862d82e424715464762)

**Recomendación para E3.** Mantener usuario, contraseña y QR. Resolver el destino antes de validar la contraseña. Con 100 DNS, el objetivo por intento es una búsqueda local indexada, cero o una consulta al directorio central y validación contra un solo proveedor autorizado. Si el destino no está determinado, se hacen cero validaciones y se solicita una aclaración. La sincronización masiva ocurre fuera del inicio de sesión.

Alcance de investigación: APK, Pair y panel. Sin cambios de código, datos ni infraestructura. No se probaron credenciales, conexiones reales, cuotas ni disponibilidad de API privadas.

## 1. Qué existe y qué falta

- [loginProvider](../../pair/public-host.mjs#L58-L79) toma un único servicio directamente. Con varios, consulta registros user y login por nombre, da prioridad a asignaciones sobre observaciones y después considera prefijos y directorio. No recibe la identidad de la TV. Un nombre observado en otra TV puede determinar el destino. Una ambigüedad entre coincidencias del grupo elegido devuelve null antes de llegar al directorio.
- [directoryProvider](../../pair/public-host.mjs#L81-L104) ya admite un directorio opcional de operador con IMPERIUM_DIRECTORY_URL y token de servidor. Hace POST HTTPS con username, sin la contraseña del cliente, rechaza redirecciones y exige un dns que coincida con un único servicio registrado. El código configura 3 segundos y un límite de 2.048 caracteres. No distingue en su respuesta interna ausencia, indisponibilidad y ambigüedad. No se verificó su configuración en el VPS.
- [verifyProvider](../../pair/public-host.mjs#L34-L56) consulta player_api.php para una cuenta en un destino ya seleccionado. [Pair](../../pair/pair-worker.mjs#L67-L86) registra el acceso tras validar. Esa consulta individual no acredita la capacidad de listar abonados. [El móvil](../../source/mobile.mjs#L143-L165) ya ofrece selección si no hay resolución automática.
- El [panel](../../source/worker.mjs#L1-L9) transmite nombre, URL, ID y prefijo. [providerId](../../pair/public-host.mjs#L30-L33) incorpora la URL. Separar la identidad comercial permanente del identificador de destino que cambia al editar la URL.
- El endpoint de revendedor comunicado para Imperium usa HTTP. No se encontró documentación pública verificable para su contrato exacto. Quedan sin confirmar la operación de listado, alcance por revendedor, paginación, bajas y soporte HTTPS. No asumir que acepta el contrato del directorio de Imperium. No se envió la clave. Solicitar su sustitución por haber sido compartida y usar una credencial de lectura independiente por conector.

## 2. Clasificar proveedores antes de integrar

| Capacidad autorizada | Cómo alimentar el directorio | Primer acceso sin vínculo |
|---|---|---|
| API de listado completo | Importación inicial por páginas y conciliación periódica con límites publicados. | Automático solo con evidencia inequívoca y cobertura suficiente. |
| Cambios incrementales o eventos | Instantánea inicial, cursor y eventos autenticados deduplicados. Reconciliar para recuperar huecos. | Si falta el inicio o hay huecos, marcar cobertura parcial. |
| API de consulta individual | Consultar únicamente tras identificar el servicio autorizado. No sondear cada DNS para encontrar un nombre. | Prefijo exclusivo, asignación o elección en móvil. |
| Exportación autorizada CSV/JSON | Importar identificador externo, usuario, estado y fecha. Validar columnas, ámbito, duplicados y fecha de corte. Excluir contraseñas. | Tratar la cobertura como parcial salvo garantía de integridad y vigencia. |
| Sin API administrativa, con validación individual | Crear la asociación después del primer acceso confirmado. | Seleccionar la marca por QR, usar código de servicio o asignación del administrador. Las siguientes entradas reutilizan ese vínculo. |
| Sin forma de validar credenciales | Mantener pendiente o usar un mecanismo de activación documentado por el proveedor. | No conceder acceso por figurar en un archivo o por tener una MAC conocida. |

**Inventario inicial.** Para Imperium, FlowTV y redpon registrar la capacidad como desconocida hasta contar con evidencia por servicio. Dos dominios pueden ser alias autorizados del mismo proveedor. No deducirlo del nombre, dirección IP o catálogo parecido. Separar también los ámbitos de revendedores si comparten proveedor pero administran cuentas distintas.

### Ficha que debe completar cada proveedor

Pedir documentación oficial del origen HTTPS y versión, autenticación de lectura, permiso para sincronizar solo sus abonados, identificador estable, sensibilidad a mayúsculas, ejemplos anonimizados de alta, cambio y baja, traducción de fechas y estados, paginación, caducidad de cursores, límites, reintentos y entorno de ensayo. Confirmar si el listado incluye suspendidos y si omitir una fila significa baja. Si la respuesta incluye secretos innecesarios, solicitar una proyección limitada y descartar esos campos antes de cualquier persistencia o registro.

## 3. Contrato y modelo propuestos

El panel administra conectores y ejecuta la sincronización en segundo plano. Pair resuelve el destino y conserva la autoridad sobre los vínculos. El flujo móvil y la TV deben usar la misma decisión. La APK no recibe claves de revendedor ni una copia del directorio.

| Componente | Datos mínimos y restricciones |
|---|---|
| providers y provider_endpoints | ID estable, ámbito comercial, revisión de destino y origen autorizado. Cambiar origen suspende el uso automático de esa revisión hasta revalidarla. |
| provider_connectors | Proveedor y ámbito, modo, referencia protegida al secreto, permisos, estado, presupuesto de peticiones y cadencia. |
| directory_entries | Ámbito, proveedor, ID externo, clave de usuario, nombre original si hace falta, estado externo, versión de origen y última observación. Unicidad por ámbito, proveedor e ID externo. Índice **no único** por ámbito y clave de búsqueda. |
| sync_runs y sync_checkpoints | ID de corrida, alcance, modo, cursor confirmado, generación, cobertura, fechas, contadores y error clasificado. Un escritor por origen. |
| accounts y device_accounts | Solo vincular una identidad verificada. Conservar vínculo por equipo y cuenta, estado local y fecha. Importar un abonado no crea una MAC ni activa una lista. |
| login_requests | Intento efímero, equipo autenticado, referencia mínima de usuario, destino elegido, revisión, estado, caducidad y operación única. No persistir contraseña. |

Aplicar reglas de normalización documentadas por proveedor. Conservar distinciones de mayúsculas si son significativas. Cuando falte ID externo estable, usar una clave provisional limitada al origen y revisar cambios de nombre o reutilización. No fusionar cuentas por coincidencia textual. Un cambio de nombre con ID estable conserva el vínculo y retira el alias antiguo si el proveedor ya no lo reconoce.

**Resultado interno sugerido:** resuelto, ambiguo, desconocido, desactualizado o no disponible, con motivo, identificador de proveedor y revisión cuando proceda. Para el cliente, agrupar respuestas no concluyentes en «Elige tu servicio desde el móvil o solicita vinculación». No revelar qué empresas tienen una cuenta con ese nombre. Mostrar las marcas habilitadas para el contexto, sin URLs técnicas ni indicadores de coincidencia.

## 4. Sincronización y recuperación

1. Registrar el origen aprobado, comprobar el alcance con datos de prueba y fijar reglas de frescura. Sin política de vigencia confirmada, el directorio sirve como sugerencia.
2. Descargar páginas en un área temporal aislada por proveedor y generación. Seguir solo la paginación documentada. Detectar cursores repetidos, respuestas incompletas, cambios de esquema y duplicados contradictorios. Si no hay instantánea consistente, conciliar antes de declarar cobertura completa.
3. Validar totales si existen, comparar con la última generación y detener bajas masivas inesperadas. No convertir un 200 vacío, una página perdida o un timeout en eliminación de usuarios.
4. Publicar de forma atómica la generación validada y su cursor. En incrementales, aplicar cada lote y avanzar el cursor en la misma transacción. Ignorar eventos duplicados o antiguos según versión fiable. Reconstruir si el cursor caduca.
5. Distinguir suspensión explícita, vencimiento, ausencia y error. Ante revocación externa confirmada bloquear el acceso afectado, preservar evidencia y aplicar las restricciones de fase 3. Una omisión no concluyente exige verificación, nunca borrado en cascada.
6. Ante 401/403 administrativos suspender el conector y alertar. Ante 429 respetar Retry-After cuando exista. Ante fallas temporales usar espera creciente con dispersión y límite. Aislar fallos por proveedor y mantener la última generación marcada con su antigüedad. No reenviar credenciales a otro servidor.
7. Mostrar en el panel última sincronización completa, antigüedad, cobertura, altas, cambios, bajas confirmadas, conflictos y solicitudes pendientes. Dar acciones separadas para reintentar, revisar conflictos y asignar una solicitud. Registrar motivos sin usuarios completos, secretos ni URLs autenticadas.

**Dimensionamiento ilustrativo.** Con 100 orígenes, 1.000 filas por origen y páginas de 100, un barrido completo requiere unas 1.000 solicitudes administrativas si todos permiten ese esquema. Espaciar el trabajo por proveedor, priorizar cambios incrementales y medir cuotas. Este coste es independiente de los inicios de sesión. No fijar frecuencia global antes de conocer límites y volumen reales.

## 5. Decisión ante coincidencias y datos incompletos

Aplicar las reglas al ámbito autorizado del equipo. Si existen señales fiables contradictorias detener la selección automática. Un vínculo previo es una pista de destino para la misma cuenta y equipo. No sustituye la validación.

| Situación | Acción |
|---|---|
| Elección explícita por móvil o código comercial vigente | Confirmar que pertenece al catálogo autorizado y que su revisión sigue activa. Validar únicamente allí. |
| Equipo y usuario con un vínculo confirmado, sin conflicto | Reutilizar su proveedor. Permitir cambiar de servicio aunque el nombre se repita. |
| Asignación específica del intento o prefijo exclusivo garantizado | Resolver dentro de ese ámbito. Invalidar prefijos solapados y no quitar el prefijo salvo regla contractual. |
| Un único proveedor autorizado | Validar allí si el destino está vigente y no existe contradicción. |
| Una coincidencia, todos los orígenes aplicables cubiertos y vigentes | Resolver si el contrato garantiza identidad inequívoca. Si solo es una instantánea sin esa garantía, pedir confirmación. |
| Una coincidencia en A y B sin API o atrasado | **No hay unicidad demostrada.** B también podría tener ese nombre. Pedir elección salvo vínculo o regla exclusiva fiable. |
| Mismo nombre en A y B, incluso si una cuenta figura vencida | No deducir intención por fecha, popularidad, último login global o contraseña. Solicitar elección. |
| Dos IDs distintos con el mismo usuario en el mismo proveedor | La marca no basta. Requerir identificador admitido por el proveedor o revisión administrativa. |
| Ninguna coincidencia o servicio de directorio caído | Mantener las rutas confirmadas compatibles. Para alta nueva ofrecer QR o pendiente, sin crear derechos. |
| Contraseña rechazada o proveedor caído | Terminar ese intento con un mensaje adecuado. Conservar otras listas y no pasar al siguiente DNS. |

**Ejemplo.** La TV 1 ya usa Alex en A. En una TV 2 nueva, Alex pertenece a B, que no publica directorio. El antecedente de la TV 1 no decide por la TV 2. Tras elegir B y validar, Pair registra el vínculo de la TV 2. Si en esa misma TV se agrega Alex de A, se conservan dos vínculos con listas distintas. La selección guardada se limita al perfil y lista correspondientes.

## 6. Comprobaciones realizadas y pruebas pendientes

Se ejecutó el cuerpo de loginProvider de la revisión indicada con registros en memoria, consulta SQL simulada y directorio sustituido por una respuesta vacía. Nombre ficticio alex, sin contraseñas ni red. Se usaron 100 servicios salvo el control de uno. Son observaciones de la lógica actual, no verificaciones de producción.

| Caso aislado | Resultado actual |
|---|---|
| Sin antecedentes, prefijo ni directorio | Sin destino |
| Un login de otra TV en P1 | Elige P1 |
| Dos observaciones en P1 y P2 | Sin destino |
| Asignación global P1 y observación P2 | Elige P1 |
| Prefijos al y alex | Sin destino |
| Un único servicio y sin historial | Elige el único servicio |

**Criterios de aceptación futuros para I02 de fase 10**

- D01–D03. Repetir con 1, 10 y 100 servicios. Contabilizar por separado consultas locales, consultas al directorio y destinos que reciben credenciales. Cero destinos en casos ambiguos, uno en cada intento resuelto.
- D04–D06. Probar usuario duplicado entre proveedores, usuario duplicado dentro de un origen y coincidencia única con cobertura parcial. Ninguna asociación automática incorrecta.
- D07–D09. Simular páginas repetidas, caída antes de publicar y cursor caducado. La generación vigente no se sustituye por una incompleta.
- D10–D12. Probar cambio de origen durante QR, doble canje y alta concurrente. Sin reenvío a otro origen ni creación doble de lista.
- D13–D15. Probar baja explícita, usuario renombrado con ID estable y cuenta reciclada con ID nuevo. No heredar datos de otro titular.
- D16–D18. Simular 429, permiso administrativo caducado y pérdida de API de un proveedor. Los demás siguen funcionando. Comprobar que registros y respuestas no exponen credenciales.

## 7. Orden de trabajo y reversión

| Etapa del plan | Entrega posterior |
|---|---|
| E0 | Completar fichas y obtener muestras anonimizadas y autorización. Preparar orígenes simulados con y sin API. |
| E1 | Implementar identidades estables, índices, protección de conectores y separación de ámbitos. |
| E2 | Ensayar importación y conciliación sin alterar accesos. Comparar decisiones sobre datos ficticios o saneados sin duplicar peticiones al proveedor. |
| E3 | Activar por proveedor piloto y comparar TV, móvil y panel. Mantener la selección explícita como salida. |
| E4 y E8 | Validar bajas, revocaciones, renovación, aislamiento, coste y recuperación bajo carga. |

Detener el piloto ante cualquier credencial enviada a un destino incorrecto, mezcla de perfiles o baja masiva no confirmada. Desactivar el conector afectado, conservar los vínculos legítimos y pasar a elección explícita. Recuperar la generación anterior solo después de conciliar las revocaciones posteriores. No volver a usar observaciones globales como prueba de identidad.

## Referencias externas

- [RFC 7644, sección 3.4.2.4](https://www.rfc-editor.org/rfc/rfc7644.html#section-3.4.2.4) explica la posible inconsistencia de páginas al cambiar los datos.
- [RFC 9865](https://www.rfc-editor.org/rfc/rfc9865.html) describe la paginación mediante cursores en SCIM.
- [OWASP REST Security Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/REST_Security_Cheat_Sheet.html) sirve como referencia de transporte, credenciales y controles de acceso.

Son referencias de diseño. No acreditan que un proveedor de Imperium implemente SCIM ni que su API permita enumerar usuarios.
