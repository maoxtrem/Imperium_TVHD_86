# Fase 3 · Usuarios, listas y vencimientos

[Índice y modelo de datos](README.md) · [Fase 2 · Autenticación](fase-02-autenticacion.md)

**Corte de revisión** · 27 de diciembre de 2026 · [03e15ee de auth-unificada-86](https://github.com/maoxtrem/Imperium_TVHD_86/tree/03e15eeaa56d7aea6358df57a741a92ed46315d7) · APK de referencia 0.0.3 (93).

Revisión estática del repositorio. Los efectos descritos como riesgos son escenarios para reproducir. No se consultaron datos de clientes, el VPS ni proveedores reales. Las reglas propuestas y las pruebas de aceptación no están implementadas ni ejecutadas en esta fase.

## Decisión central

Gestionar cada acceso por **cuenta, dispositivo y origen**. Hoy se puede guardar una misma lista desde el panel y desde la APK. Si las dos URL coinciden, la TV muestra una sola entrada. Al retirar la asignación administrativa puede reaparecer la entrada propia del dispositivo. Tener una sola fila visible no garantiza que quede una sola autorización.

Antes de refactorizar hay que distinguir tres operaciones: quitar una lista de la vista, retirar el acceso de una cuenta en una TV y cancelar el servicio con el proveedor. Solo la última depende de una operación comercial externa.

## 1. De dónde sale cada lista hoy

| Origen | Identidad y almacenamiento | Qué determina su presencia |
|---|---|---|
| Alta manual del panel | Registro user en panel_records. Al vincular, Pair guarda una asignación cifrada en devices.payload identificada por client. | Modo live, inicio alcanzado y vencimiento individual futuro. Guardar el usuario puede dejarlo pendiente. |
| Login de APK o QR | Tras validar, tv_lists guarda la lista cifrada por equipo, proveedor y usuario. Se conserva la clave antigua si corresponde al mismo titular. Un registro login refleja el acceso. | Pair filtra por until cuando existe y exige que el proveedor y su URL coincidan con el catálogo actual. |
| M3U agregada desde TV | tv_lists con ID aleatorio. No exige cuenta Xtream. | No tiene el vencimiento de una cuenta administrada. Que figure en la lista no confirma que el enlace funcione. |
| Demo | demo_windows por dispositivo y configuración de demo. | Ventana de 24 horas, configuración disponible y ruta de activación. No equivale a un código de trials. |
| Web Player | Sesión web y MAC virtual. El acceso directo registra login. El acceso mediante listas del panel verifica credenciales y fechas del registro manual. | El token queda limitado por la duración de sesión y el vencimiento aplicable. Un acceso web no vincula por sí mismo una TV. |

Evidencia: [alta y sincronización en el panel](../../source/worker.mjs#L254-L398), [acceso y listas propias](../../pair/pair-worker.mjs#L47-L88), [asignaciones y lectura combinada](../../pair/pair-worker.mjs#L436-L511), [sesiones web](../../source/player/access.mjs#L95-L156).

### Alta, edición y cambio de equipo

- El panel comprueba duplicados manuales por MAC, usuario y DNS o URL directa. Una misma cuenta puede aparecer en equipos distintos. Esta comprobación no fusiona automáticamente una lista de tv_lists.
- Con clave de seis cifras se solicita live. Sin clave, sync actualiza una asignación existente. Si no existe, guardar puede terminar en pendiente. Pair usa revision y hasta cuatro intentos al modificar las asignaciones.
- Al cambiar la MAC, se retira la asignación anterior antes de guardar y vincular la nueva. Un error entre pasos puede dejar el acceso interrumpido. Hay que distinguir un traslado de añadir una segunda TV.
- Al iniciar sesión en la APK se escribe primero la lista y después el registro de acceso. El segundo paso puede fallar. Reintentar debe reconciliar ambos registros conservando el ID de lista.
- El panel combina user y login por MAC, usuario y DNS. Si coinciden, conserva la fila manual y añade lastSeen. Las filas solo observadas omiten los botones normales de edición, ampliación y eliminación. El número de filas no representa necesariamente personas únicas.

Fuentes: [combinación de registros](../../source/page.html#L91-L103), [acciones por fila](../../source/page.html#L235-L246), [registro de acceso](../../pair/public-host.mjs#L106-L112).

## 2. Vigencia y renovación

| Situación | Conducta observada en el código | Consecuencia que se debe probar |
|---|---|---|
| Dos asignaciones manuales | devices.expires toma el máximo de las fechas. Pair vuelve a filtrar cada entrada por separado. | Una fecha global puede pertenecer a otra lista o a una que aún no empieza. |
| Ampliar horas en el panel | La interfaz suma horas al mayor valor entre ahora y el vencimiento guardado. Guarda el cambio e intenta sincronizar. | Cambia la autorización local. No se encontró una llamada de renovación al proveedor en esa acción. |
| Renovar fuera de Imperium | El login válido captura exp_date. Al volver a listar, Pair descarta las entradas con until vencido sin consultar de nuevo al proveedor en esa lectura. | Una lista renovada puede permanecer oculta hasta una nueva validación. Oculta no significa borrada. |
| Proveedor sin exp_date | verifyProvider interpreta un valor ausente como cero. El panel cuenta como vigente una fila sin until. | Mezcla vigencia desconocida con servicio ilimitado. |
| Inicio futuro | El filtro de listas respeta starts. El contador Vigentes compara solo until y no exige haber alcanzado from. | Un registro puede contarse como vigente antes de estar disponible. |
| Fechas con distinta precisión | El panel compara textos UTC hasta minutos. Los accesos automáticos pueden incluir segundos. El protocolo heredado usa siete días de referencia si falta row.expires. | Probar el minuto exacto del corte. Evitar presentar una fecha de respaldo como vencimiento contractual. |

Fuentes: [acción de ampliación](../../source/page.html#L244), [contador](../../source/page.html#L537), [fechas administrativas](../../source/worker.mjs#L22-L31), [validación del proveedor](../../pair/public-host.mjs#L46-L54), [filtro de Pair](../../pair/pair-worker.mjs#L459-L509).

### Regla de vigencia propuesta

Separar la vigencia del proveedor, la ventana administrativa de cada vínculo y la duración de la sesión. Guardar instantes UTC, su procedencia y la última verificación. Mostrar la hora local con zona explícita en la interfaz.

1. Si el vínculo fue revocado, no entregar la lista aunque el proveedor siga activo.
2. Si hay varias restricciones aplicables, tomar el inicio más tardío y el fin más temprano. Admitir el inicio y excluir el instante exacto del fin. Marcar como programada una cuenta cuyo inicio aún no llegó.
3. Diferenciar fecha conocida, sin límite confirmado y fecha desconocida. No convertir una caída del proveedor en baja ni prolongar una autorización vencida por error de red.
4. Ofrecer **Revalidar cuenta** para actualizar la evidencia del proveedor. Consultar solo su destino confirmado y conservar el identificador de lista. Si se requieren credenciales nuevas, pedirlas para esa cuenta.
5. Una renovación del proveedor actualiza la cuenta compartida. Una ampliación administrativa solo afecta al vínculo seleccionado. Mostrar cuál de los dos límites restringe el acceso.

Ejemplo propuesto: si el proveedor vence el 30 de junio y la TV A tiene autorización local hasta el 15, A termina el 15. Una TV B sin ese límite puede llegar al 30. Renovar al proveedor hasta julio no modifica el límite local de A.

## 3. Retirada de accesos y datos que permanecen

| Acción actual | Alcance comprobado | Qué no debe darse por supuesto |
|---|---|---|
| Eliminar un usuario manual | Se comprueba la protección y se pide remove para su client y MAC antes de borrar el registro. | No borra automáticamente una copia de tv_lists ni cancela el servicio externo. |
| Desvincular todas las listas del panel | revoke limpia la asignación de devices, su fecha y client, e incrementa revision. | No limpia tv_lists, demo_windows ni los registros login. |
| Eliminar una lista propia por la ruta de TV | Se elimina por device e ID tv-. | No borra la asignación administrativa ni el registro histórico de acceso. |
| Editar o eliminar DNS | Se comprueban referencias manuales al eliminar. Una edición intenta reenviar las cuentas manuales. Las propias conservan el origen previo. | Con cero usuarios manuales todavía puede haber listas automáticas afectadas. |
| Activar una demo | La ventana se conserva por equipo. La administración bloquea live vigente, pero una cuenta propia puede existir con mode pendiente. | El modo general no basta para saber si hay un servicio de pago. La ruta directa de demo y la administrativa requieren pruebas separadas. |

Fuentes: [eliminación del panel](../../source/worker.mjs#L388-L398), [listas propias](../../pair/pair-worker.mjs#L413-L431), [desvinculación y demo administrativa](../../pair/pair-worker.mjs#L563-L585), [demo desde TV](../../pair/pair-worker.mjs#L24-L37), [ventana persistente](../../pair/pair-worker.mjs#L108-L113).

## 4. Hallazgos priorizados y criterios de diseño

| ID | Prioridad | Riesgo | Propuesta para refactorización |
|---|---|---|---|
| F3-01 | Alta | Una cuenta llega por dos vías. La lectura deduplica por URL exacta y oculta el origen. | Conservar los orígenes por separado. Mostrar qué accesos seguirán vigentes antes de retirar uno. |
| F3-02 | Alta | Un acceso histórico puede seguir figurando como usuario después de eliminar la lista. | Separar actividad, cuentas, vínculos activos y listas disponibles. No usar un login anterior como autorización. |
| F3-03 | Alta | Vencimiento local y externo pueden divergir. | Aplicar la regla de vigencia y registrar última verificación, causa y estado de sincronización. |
| F3-04 | Alta | Traslado de MAC y guardado de cuenta pueden quedar a medias. | Preparar el destino, confirmar la operación y permitir reintento sin duplicados. Mantener la posibilidad de revocar inmediatamente el equipo anterior. |
| F3-05 | Alta | Cambiar credenciales altera la clave de selección. Si falla la coincidencia, Inicio elige la primera lista. | Restaurar por ID estable. Si se pierde la elegida y hay varias, pedir selección. No abrir automáticamente la cuenta de otra persona. |
| F3-06 | Alta | Favoritos e historial usan la base Xtream o la clave común manual. | Separar por perfil y lista. No atribuir historial antiguo ambiguo al primer usuario. |
| F3-07 | Media | La inserción manual M3U cuenta hasta 20 filas de tv_lists. El login Xtream no aplica el mismo límite. | Definir una cuota por tipo y permitir actualizaciones de filas existentes al alcanzar el máximo. |
| F3-08 | Media | Una demo puede coexistir con una cuenta propia o consumir tiempo sin quedar como modo principal. | Evaluar elegibilidad mediante vínculos vigentes, conservar la ventana original y no sustituir listas comerciales. |

Fuentes de la APK: [selección en Inicio](../../android/assets/home.html#L159-L164), [clave de favoritos](../../android/assets/tv.html#L449-L464), [historial](../../android/assets/tv.html#L1810-L1823). En MariaDB el [adaptador de Pair](../../pair/mariadb.mjs#L11) sustituye rowid por id. El orden resultante no constituye una preferencia de usuario.

## 5. Ajustes propuestos al modelo de la fase 1

| Entidad conceptual | Responsabilidad | Restricción a preservar |
|---|---|---|
| accounts | Identidad en el proveedor, estado externo, fin externo y última verificación. | Mismo nombre en dos proveedores representa dos cuentas. |
| device_accounts | Vínculo de una cuenta con un equipo, estado local y fechas administrativas. | Revocar en A no debe revocar en B. |
| Orígenes del vínculo | Distinguir asignación manual y login confirmado aunque compartan lista. | Retirar una fuente no borra silenciosamente las demás. Definir revocación total explícita. |
| playlists | ID estable, tipo, referencia protegida y propietario. | Admitir M3U sin cuenta Xtream. No usar la URL ni la contraseña como identificador funcional. |
| Preferencias locales | Lista elegida, favoritos e historial por perfil y lista. | Conservar al renovar. Separar al cambiar de cuenta o propietario. |
| demo_windows | Ventana original independiente de la selección de lista. | Cambiar de usuario o desvincular no reinicia el plazo. |

Decisiones abiertas: si se permite demo durante un servicio comercial, quién puede levantar una revocación total, si las TV compartidas exigirán PIN por perfil y cómo tratar una vigencia desconocida. No se propone borrar ni fusionar filas antiguas sin reconciliar sus orígenes.

## 6. Pruebas de aceptación pendientes

Usar datos ficticios, dos dispositivos A y B, dos proveedores con un nombre de usuario repetido y un reloj UTC controlado. Comparar el panel, las listas que devuelve Pair y la selección tras reiniciar la APK. Registrar IDs de prueba y estados, nunca URL autenticadas ni contraseñas.

| Caso | Operación | Resultado esperado del diseño propuesto |
|---|---|---|
| U01 | Guardar sin clave de TV y después vincular dos veces | Pendiente hasta validar. Un solo vínculo confirmado. |
| U02 | Añadir dos cuentas del mismo proveedor en A | Selección, favoritos e historial independientes tras reiniciar. |
| U03 | Usar el mismo nombre en dos DNS | Dos cuentas inequívocas. Ninguna sobrescribe a la otra. |
| U04 | Vincular la misma cuenta a A y B y retirar A | B conserva la autorización según el proveedor. A pierde solo el alcance elegido. |
| U05 | Cargar por panel y APK la misma URL y retirar un solo origen | La interfaz indica el origen restante. La revocación total en A impide reabrirla desde una copia guardada. |
| U06 | Vencer una de tres listas y avanzar el reloj hasta el fin exacto | Se excluye la vencida. Las demás continúan disponibles y los contadores coinciden. |
| U07 | Programar inicio futuro y consultar antes y al comenzar | Pasa de programada a vigente en el instante previsto, si las otras condiciones se cumplen. |
| U08 | Ampliar horas locales con proveedor vencido | No indicar que se renovó el proveedor ni conceder acceso por esa ampliación. |
| U09 | Renovar fuera del panel y revalidar | Recuperar la lista original sin duplicados y respetar el límite de cada TV. |
| U10 | Simular fecha desconocida, ilimitada confirmada y caída temporal | Tres resultados distinguibles. No borrar listas por indisponibilidad. |
| U11 | Interrumpir traslado entre equipos y reintentar | Estado recuperable, sin duplicado ni pérdida silenciosa de la cuenta. |
| U12 | Cambiar contraseña y después URL del DNS | Conservar preferencias. Confirmar el nuevo destino antes de reutilizar credenciales. |
| U13 | Eliminar una M3U y comprobar el límite con 19, 20 y 21 altas | Respetar la cuota acordada y permitir editar las existentes sin afectar otras listas. |
| U14 | Abrir demo por TV y por panel, revocar y volver tras 24 horas | Misma ventana original. Sin segundo periodo ni pérdida del acceso comercial. |
| U15 | Eliminar un usuario protegido y después desvincular solo las listas del panel | Bloquear la eliminación protegida. Explicar el alcance de la desvinculación administrativa. |
| U16 | Iniciar sesión web y en TV, cerrar solo la sesión web | No borrar listas de la TV ni contar una sesión histórica como equipo activo. |

### Entrega a la fase 4

El catálogo debe recibir un ID estable de lista, su estado de disponibilidad y una revisión de contenido. Revisar si un cambio de cuenta invalida el catálogo, las categorías y la guía de la anterior, si los conteos coinciden y si una lista vacía se distingue de una vencida o de un error de red. No modificar todavía el lector ni el reproductor.
