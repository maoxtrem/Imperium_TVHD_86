# Fase 7 · Permisos, credenciales y seguridad de la APK, Pair y el panel

27 de diciembre de 2026 · [Revisión 83dad11](https://github.com/maoxtrem/Imperium_TVHD_86/tree/83dad11ce44ad324f82dae7940000feba7fd59a0) · [Índice](README.md)

**Prioridad antes de refactorizar.** Proteger la copia de la demo en Pair, hacer explícita la autorización administrativa y planificar cómo cambiar secretos sin perder la identidad de los equipos. No retirar permisos hasta cotejar la APK firmada con el manifiesto de referencia.

Alcance documental. Lectura del código y decodificación local del XML binario del repositorio. Sin accesos a cuentas, proveedores, base desplegada o equipos. Se excluye el Web Player. Las prioridades indican impacto potencial y necesidades de verificación. No se confirmó exposición pública ni acceso indebido.

## 1. APK y permisos efectivos

**F7-01 · Alta para la publicación.** El [manifiesto binario](../../android/AndroidManifest.xml) declara com.ibopro.ultra, versionCode 86, versionName v86, minSdk 21 y targetSdk 33. El proyecto toma como referencia 0.0.3 (93). La revisión del archivo base no certifica el binario distribuido.

| Declaración observada | Decisión propuesta |
|---|---|
| INTERNET | Conservar para servicios, catálogo, vídeo y actualizaciones. |
| ACCESS_NETWORK_STATE | Conservar durante la auditoría. Confirmar consumo por la app y sus bibliotecas antes de ensayar su retirada. |
| Cámara, micrófono y ubicación GPS | Son características opcionales uses-feature. El QR lo escanea el móvil. No se identificaron solicitudes de esos permisos en el manifiesto base. |
| Almacenamiento externo, Wi-Fi, arranque y otros nombres residuales | El XML contiene cadenas sin elementos uses-permission asociados. No contabilizarlas como permisos concedidos. |
| App exportada y MainActivity interna | Verificar que el inicio público no acepte datos privilegiados. allowBackup está desactivado en la base. |

**Método reproducible.** Leer la tabla de cadenas y los elementos de apertura del XML binario, resolver los atributos de cada nodo y contar solo declaraciones de permiso. Resultado en la base: dos. En fase 8 comparar el manifiesto final, permisos, componentes, firma y código del artefacto descargado con la publicación aprobada. Verificar en particular REQUEST_INSTALL_PACKAGES y FileProvider, ausentes en esta base. [Updates.smali](../../android/updater/Updates.smali#L172-L309) usa caché privada, comprueba paquete y firmas y genera una URI de contenido. No inferir de ese código que el proveedor de archivos esté declarado en el paquete final. Evitar permisos generales de almacenamiento.

**F7-02 · Alta · Transporte.** La base permite tráfico sin cifrar. Una URL de proveedor con usuario y contraseña requiere protección incluso en una TV personal. Inventariar por separado panel, autenticación, imágenes y medios. Exigir HTTPS para administración, QR y actualización. Clasificar proveedores HTTP antes de cerrar excepciones para evitar una interrupción masiva. No enviar credenciales a un destino distinto sin revalidarlo.

**F7-03 · Media · Interfaz nativa.** [El WebView de la APK](../../android/smali/classes/com/ibopro/ultra/apk.smali#L6164-L6190) activa JavaScript y almacenamiento DOM, desactiva accesos a archivos y contenido y registra Dashboard. Mantener esas restricciones. Delimitar qué páginas locales necesitan cada método y separar navegación externa. Revisar el contenido real de [selected_source](../../android/smali/classes/com/ibopro/ultra/apk.smali#L313-L351) antes de afirmar que guarda secretos. Preferir identificadores internos y separar cuenta, lista y dispositivo.

## 2. Recorrido de los datos sensibles

| Dato | Protección y recorrido observados | Decisión para el diseño |
|---|---|---|
| Administrador | [security.mjs](../../production/security.mjs#L6-L27) valida Basic con usuario y hash configurados, scrypt y comparación de tiempo constante. | Mantener TLS hasta el punto de confianza, límites de intentos y registro sin cabeceras. Verificar cierre de sesión y atribución individual. |
| Contraseña de cuenta manual | [Panel](../../source/worker.mjs#L264-L271) cifra con AES-GCM y [recupera el valor para asignar](../../source/worker.mjs#L18-L31). | Justificar cada descifrado. Una credencial reutilizada ante un proveedor requiere tratamiento diferente de la contraseña administrativa. |
| TMDB, licencia y demo | [Guardado](../../source/worker.mjs#L325-L333) y [salida filtrada](../../source/worker.mjs#L409-L424) separan secretos de indicadores de presencia. | Verificar también errores, respaldos y exportaciones. Mostrar estado y permitir sustitución sin devolver el secreto. |
| Listas y asignaciones | [Pair](../../pair/pair-worker.mjs#L404-L430) usa AES-GCM con contexto asociado y [cifra asignaciones](../../pair/pair-worker.mjs#L441-L464). | Mantener separación por equipo y lista, y registrar versión de clave. |
| Sesión móvil | [mobile.mjs](../../source/mobile.mjs#L128-L180) usa tokens aleatorios, memoria del proceso, HTTPS, origen y JSON. | No persistir contraseñas del QR ni registrar cuerpos. Controlar expiración y confirmar el resultado en la TV. |

### F7-04 · Alta · Segunda copia de la demo

[settingsForTV](../../source/worker.mjs#L33-L49) descifra la URL para enviarla a Pair. [Pair](../../pair/pair-worker.mjs#L539-L544) guarda la configuración serializada en tv_settings, id 1. Si la URL incluye credenciales, quedan legibles en esa copia a nivel de aplicación. No se evaluó el cifrado del disco o de las copias del VPS.

Propuesta: guardar una referencia a la demo o cifrar el campo en Pair. Separar revisión de configuración y secreto. Migrar con lectura compatible, verificar reproducción y expiración, retirar copias anteriores según la política de retención. No imprimir URLs durante la comprobación.

### F7-05 · Alta · Rotación e identidad

El mismo PAIR_SECRET interviene en [identidad y clave visible](../../pair/pair-worker.mjs#L11-L23), [enlaces de demo](../../pair/pair-worker.mjs#L361-L369), cifrado de listas y [autorización entre servicios](../../pair/pair-worker.mjs#L514-L517). Cambiarlo directamente puede alterar identificadores derivados y dejar datos anteriores sin lectura. La MAC y la clave visible tampoco deben sustituir la autenticación del administrador.

Separar las funciones de identidad estable, autenticación interna, protección de datos y enlaces temporales. Inventariar dependencias antes de rotar. Ensayar con respaldo aislado y cuentas sintéticas, conservar lectura de versiones anteriores durante la transición y comprobar igualdad de MAC, listas, vínculos y vencimientos. Detener la migración ante cualquier equipo duplicado o lista ilegible. Restaurar conjuntamente datos y configuración de claves.

## 3. Límites de autorización y vinculación

**F7-06 · Alta · Administración.** [El adaptador Node](../../source/prod-server.mjs#L25-L39) establece ADMIN_AUTHENTICATED en verdadero para el entorno que entrega al worker. La comprobación administrativa previa depende del host y la ruta. [El worker](../../source/worker.mjs#L176-L181) confía en ese indicador. Verificar la configuración efectiva del proxy y los dominios permitidos. La lectura estática no determina qué rutas son accesibles desde Internet. Propuesta: denegar por defecto, derivar el indicador de una autenticación comprobada y documentar excepciones públicas por ruta y método. Mantener las validaciones de origen para operaciones administrativas.

**F7-07 · Alta · Panel a Pair.** El adaptador usa por defecto HTTP interno para la llamada autenticada. [Compose](../../deploy/docker-compose.prod-86.yml#L22-L43) declara redes y puertos internos. Verificar aislamiento efectivo, qué servicios comparten red y quién puede leer trazas. Limitar operaciones por servicio, proteger el canal y excluir X-Imperium de registros. Diferenciar autenticación del panel de autorización de cada operación del dispositivo. [La comprobación de proof](../../pair/pair-worker.mjs#L441-L449) depende de la operación.

**F7-08 · Media · QR y desconexión.** La sesión dura inicialmente 180 segundos. Tras recibir los datos quedan como máximo 20 segundos para entregarlos. En modo manual el sondeo con clave devuelve los datos y elimina la sesión con datos. En automático el sondeo marca la entrega y [el canje](../../source/mobile.mjs#L185-L202) consume los datos antes de reenviar la solicitud. El estado posterior dispone de 60 segundos. Un reinicio pierde las sesiones en memoria. Una respuesta interrumpida puede requerir otro QR. Mostrar recuperación explícita, sin repetir el envío de la contraseña ni afectar listas previas. Si se escala a varias instancias, decidir entre afinidad de sesión y almacenamiento efímero protegido.

## 4. Pruebas pendientes en entorno aislado

Usar datos ficticios, secretos exclusivos del ensayo y dos cuentas en una MAC. Conservar solo versión, identificador de prueba, estado, tiempo y resultado. Ninguna prueba de esta tabla se ha ejecutado en producción.

| ID | Verificación | Criterio de aceptación |
|---|---|---|
| 01 | Base frente a APK 93 firmada | Diferencias de permisos, firma, componentes y versión justificadas. |
| 02 | Instalación limpia y actualización en Fire TV | Sin permisos generales de almacenamiento, MAC y listas intactas. |
| 03 | Archivo de actualización de prueba no aprobado | Instalación rechazada y versión actual utilizable. |
| 04 | Navegación fuera de la interfaz local | Sin acceso al puente nativo desde contenido externo. |
| 05 | Cambio de cuenta | Preferencias e historial aislados, sin credenciales en almacenamiento de interfaz. |
| 06 | Rutas administrativas por cada entrada autorizada | Sin sesión válida se deniega lectura y escritura privadas. |
| 07 | Descarga pública y servicios de TV | Funcionan sin conceder privilegios administrativos. |
| 08 | Autorización interna ausente o vencida | Pair rechaza la operación sin cambiar datos. |
| 09 | Guardar y consultar TMDB, licencia y demo | Respuesta sin valores sensibles, estado conservado al editar otros campos. |
| 10 | Revisar copia de demo y respaldo tras migración | Sin URL autenticada legible en la copia secundaria. |
| 11 | Rotar claves en una restauración aislada | Identidades y listas estables, restauración anterior comprobada. |
| 12 | QR sin usar durante tres minutos | Caduca y permite generar uno nuevo. |
| 13 | Doble confirmación del QR | Una sola vinculación y ninguna segunda entrega de credenciales. |
| 14 | Reinicio o pérdida de red durante el canje | Recuperación visible, sin borrar listas existentes. |
| 15 | Cambio de origen del proveedor | Ningún reenvío de secretos antes de revalidar. |
| 16 | Revisar registros de éxito y error | Sin contraseñas, tokens, cabeceras privadas, MAC completas ni URLs autenticadas. |

**Orden de trabajo posterior.** Validar primero 01, 06, 08, 10 y 11. Vincular con [fase 6](fase-06-sincronizacion-panel-pair-apk.md) la autorización por equipo de las confirmaciones. Reservar para fase 8 el cotejo del binario publicado, firma, distribución y limpieza del instalador. No aplicar cambios de claves ni permisos en esta fase.
