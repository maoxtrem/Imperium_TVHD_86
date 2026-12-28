# Fase 6 · Sincronización entre panel, Pair y APK

27 de diciembre de 2026 · [Base revisada a6dbcd8](https://github.com/maoxtrem/Imperium_TVHD_86/tree/a6dbcd8958b51c46a095beb01b6cf2402d2cc9eb) · APK 0.0.3 (93) · [Índice](README.md)

**Decisión recomendada.** Mostrar por separado el último cambio guardado, la recepción en Pair y la aplicación en cada equipo. Hoy el administrador puede ver una confirmación incluso con la TV apagada. Para las APK que aún no informan su revisión aplicada, mostrar «Aplicación sin confirmar».

Auditoría estática y dos comprobaciones aisladas con datos ficticios. Quedan fuera el Web Player, el despliegue, las migraciones y la ejecución en dispositivos. Las pruebas de aceptación de este documento están pendientes.

## Recorrido actual

[Compose](../../deploy/docker-compose.prod-86.yml) configura la misma base MariaDB para ambos servicios. Cada servicio conserva representaciones distintas. Compartir una base no convierte las escrituras y llamadas entre servicios en una transacción única.

| Cambio | Panel | Pair | Qué queda por verificar |
|---|---|---|---|
| Apariencia y demo | [settingsForTV y syncPanelSettings](../../source/worker.mjs#L33-L58) transforman panel_records.settings y envían settings. | [Guarda y relee tv_settings, id 1](../../pair/pair-worker.mjs#L539-L544). Responde con demoRevision. | Que coincida toda la configuración y cada APK la aplique. |
| Proveedores | [pushDNS](../../source/worker.mjs#L1-L9) envía el conjunto de ID, nombre, URL y prefijo. | [id 2](../../pair/pair-worker.mjs#L534-L537) recibe el catálogo y devuelve cantidad. | La cantidad no identifica altas, bajas ni cambios de URL con igual número de registros. |
| Listas administrativas | [Alta y edición](../../source/worker.mjs#L365-L384) distinguen vinculación y sincronización. | [changeAssignments](../../pair/pair-worker.mjs#L441-L464) protege devices.payload con devices.revision y hasta cuatro intentos. Puede devolver linked=false. | Esa revisión cubre asignaciones, no los temas o DNS. Una MAC pendiente no acredita vinculación. |
| Vencimientos | [Envío de fechas](../../source/worker.mjs#L399-L406) agrupa MAC y until de registros manuales. | [id 3](../../pair/pair-worker.mjs#L530-L533) recibe la copia. [El armado de listas](../../pair/pair-worker.mjs#L487-L505) consulta vigencias por entrada. | No se identificó lectura del id 3 en este worker. Revisar consumidores anteriores antes de retirarlo. |

La APK consulta [services en el panel](../../source/worker.mjs#L180-L189), que delega en [Pair](../../pair/pair-worker.mjs#L526-L529). [La respuesta](../../pair/pair-worker.mjs#L57-L65) incluye apariencia, bienvenida y agenda. Pair limita loginTheme a 0–2 y tvTheme a 0–16. [La APK refresca](../../android/smali/classes/com/ibopro/ultra/apk.smali#L1406-L1438) y [guarda la apariencia](../../android/smali/classes/com/ibopro/ultra/apk.smali#L5538-L5660). [Inicio](../../android/assets/home.html#L159-L164) y [TV](../../android/assets/tv.html#L230-L236) consumen esa selección. El contacto registrado en devices.seen no demuestra que se dibujó el tema.

## Hallazgos por prioridad

### F6-01 · Alta · Confirmación demasiado amplia

[El panel](../../source/page.html#L501-L507) atribuye a la TV una respuesta de Pair. El SHA-256 se calcula únicamente sobre demoPlaylist. Dos temas diferentes con idéntica demo producen la misma verificación. Además, dos equipos pueden haber consultado en momentos distintos. tvSyncedAt no sirve como hora de aplicación individual.

**Carrera a reproducir.** A guarda tema 1 y tarda en llegar. B guarda tema 2, llega primero y limpia el pendiente. A llega después y reemplaza el id 1. La condición data=stored protege el registro nuevo del panel, pero no impide la escritura tardía en Pair. El panel no comprueba cuántas filas actualizó. Resultado posible: panel en 2 sin pendiente y Pair en 1.

### F6-02 · Alta · Error durante la recuperación

[El servidor Node](../../source/prod-server.mjs#L37-L42) pasa un objeto vacío como contexto. [Demo](../../source/worker.mjs#L224-L235), [ajustes](../../source/worker.mjs#L361) y [consulta con pendiente](../../source/worker.mjs#L404-L406) comprueban que exista contexto y llaman a waitUntil. El objeto vacío pasa la condición y carece del método. Puede producirse un error HTTP después de guardar, incluso al volver a consultar. La llamada a retrySettings comienza antes de la excepción. No se puede deducir que nunca se reintente.

[Los reintentos](../../source/worker.mjs#L50-L58) releen el último registro tras esperas de 1 y 3 segundos. El indicador persiste, los temporizadores se pierden al reiniciar el proceso. Verificar recuperación sin abrir el panel.

### F6-03 · Alta · Cambios parciales de DNS

[Al editar un servidor](../../source/worker.mjs#L365-L375) se publica el catálogo y se recorren usuarios manuales con secreto. Una excepción puede interrumpir el resto del recorrido. [dnsSync](../../source/worker.mjs#L241) vuelve a enviar el catálogo, sin repetir ese recorrido. Separar «catálogo recibido» de «asignaciones pendientes» y reanudar por cuenta. Las listas propias de [tv_lists](../../pair/pair-worker.mjs#L490-L505) requieren que coincidan servidor y origen. Ante cambio de origen exigir revalidación y conservar la identidad de la lista. Nunca trasladar credenciales automáticamente a otro destino.

### F6-04 · Alta · Fechas y cuentas múltiples

El envío de fechas puede fallar silenciosamente al consultar registros. Una MAC con dos cuentas no identifica a cuál pertenece cada vencimiento. Conservar el estado por vínculo y lista, con origen y fecha UTC. Auditar por separado las ventanas de demo. Ver [fase 3](fase-03-usuarios-listas-vencimientos.md).

### F6-05 · Media · Qué ajustes llegan y cuándo

La proyección incluye sport, agenda, tvTheme, loginTheme, message, subject, title, welcome, url y version, además de la demo y 24 horas fijas. autoLayout, anuncios y clave TMDB no se incluyen por esta vía. Inventariar rutas alternativas antes de declarar una función ausente. La clave debe permanecer en el servidor.

[Inicio](../../android/assets/home.html#L499-L500) comprueba la recarga periódica cuando está visible y habilitada. El siguiente plazo parte de la apertura de la página. Reabrirla con frecuencia puede aplazar ese disparador. Medir aparte el refresco de arranque. Guardar la última aplicación satisfactoria y consultar al recuperar conexión si hay una revisión pendiente.

### F6-06 · Media · Versiones con funciones distintas

Separar homeVersion, los campos de ajustes version/url y el código instalable. Para distribución contrastar [servidor](../../source/prod-server.mjs#L16-L19) y [publicación activa](../../android/release.mjs#L32-L47). No usar el número de APK para decidir si un tema está actualizado.

## Comprobaciones ejecutadas en memoria

| Fragmento original | Entrada y resultado observado | Límite |
|---|---|---|
| settingsForTV, líneas 33–42 | Dos temas distintos, autoLayout distinto, sin demo y con 48 horas solicitadas en el primero. Se conservaron temas distintos, se omitió autoLayout, ambas demos quedaron vacías y ambas duraciones en 24. | Se comparó la entrada al resumen, sin usar secretos ni MariaDB. |
| Línea 234 del worker | Con contexto vacío se obtuvo «ctx.waitUntil is not a function». Con un método simulado terminó sin excepción. El sustituto de retrySettings se llamó una vez en cada caso. | No mide respuestas HTTP reales ni si termina el reintento en producción. |

## Contrato propuesto para la refactorización

1. Guardar el cambio y una tarea de entrega en la misma transacción. Identificar ámbito, destinatario, revisión creciente, operación y fecha. Separar ajustes globales, catálogo DNS y vínculos por equipo. Referenciar secretos sin duplicarlos en tareas o registros.
2. Pair acepta una revisión mayor, responde sin duplicar si recibe la misma operación y rechaza versiones anteriores. Verificar el contenido efectivo completo mediante una huella interna, sin publicar valores sensibles. Confirmar después de persistir. Solo limpiar el pendiente de la revisión confirmada.
3. Al consultar servicios, la APK recibe las revisiones autorizadas. Validar, guardar y aplicar antes de confirmar con la identidad autenticada del dispositivo. Si falla, conservar la última configuración válida sin rehabilitar permisos revocados. Una TV desconectada no bloquea a las demás.
4. Registrar por equipo y ámbito la revisión entregada, aplicada, hora y error clasificado. Separar último contacto de última aplicación. No guardar contraseñas, enlaces autenticados, códigos QR ni MAC completas en los registros de diagnóstico.
5. Reintentar con espera creciente y límite. Comparar periódicamente estado esperado y recibido, incluyendo tras reinicio. Reenviar únicamente diferencias. Medir antigüedad del pendiente más antiguo, fallos por ámbito y equipos compatibles sin confirmar.
6. Introducir primero métricas y comparación en paralelo. Después activar revisiones en Pair y finalmente confirmaciones en APK piloto. Mantener lectura anterior para equipos antiguos. Si divergen listas, permisos o temas, desactivar el nuevo flujo y reconciliar antes de ampliar. No eliminar registros históricos.

## Matriz de aceptación pendiente

| ID | Escenario | Resultado exigido |
|---|---|---|
| 01 | Guardar tema con TV apagada | Pair confirmado y TV sin confirmar. |
| 02 | Dos TV, una desconectada | Solo la conectada confirma y la otra converge al volver. |
| 03 | Cambiar tema sin cambiar demo | Nueva revisión de ajustes identificable. |
| 04 | Entregar B antes de A | B permanece en panel, Pair y TV. |
| 05 | Repetir una entrega tras perder la respuesta | Una sola aplicación efectiva. |
| 06 | Pair caído durante guardado | Pendiente visible y panel consultable sin error interno. |
| 07 | Reiniciar panel con pendientes | Entrega automática al recuperarse Pair, sin intervención. |
| 08 | Fallar en el segundo de tres usuarios DNS | Identificar y recuperar los faltantes sin duplicar el primero. |
| 09 | Sustituir un DNS manteniendo la cantidad | Detectar el cambio y requerir revalidación del destino. |
| 10 | Sincronizar una MAC sin vínculo | Estado pendiente sin conceder acceso. |
| 11 | Vencer una de dos cuentas de la misma MAC | Solo se retira el acceso vencido. |
| 12 | Revocar mientras la TV está desconectada | Al reconectar, una respuesta antigua no restituye el permiso. |
| 13 | Recibir tema fuera de rango | Aplicar alternativa válida e informar la diferencia. |
| 14 | Fallar el guardado local | Sin confirmación falsa ni pérdida de listas o MAC. |
| 15 | Abrir y cerrar antes del intervalo automático | Actualizar al vencer el plazo desde el último éxito. |
| 16 | Convivir APK 93 y una con confirmaciones | La antigua sigue funcionando y figura sin confirmación de aplicación. |

**Antes de refactorizar**, priorizar 04, 06, 08 y 11 en un entorno aislado. Registrar revisiones y horas de cada salto con identificadores ficticios. La [fase 7](README.md) debe revisar autenticación de confirmaciones, permisos y custodia de secretos.
