# Fase 2 · Autenticación, MAC, DNS y QR

[Volver al índice y al modelo de datos](README.md) · Base revisada 95eb469 · 27 de diciembre de 2026

**Objetivo:** que cambiar de cuenta en una TV no dé acceso a las listas de otra persona ni obligue a consultar todos los DNS. Este documento describe el código y propone decisiones. No contiene una migración.

## Recorrido actual

1. [Pair](../../pair/pair-worker.mjs) recibe el identificador Android y deriva device, MAC visible y código de vinculación usando un secreto del servidor. Registra el equipo y actualiza seen antes de comprobar la cuenta. Esta MAC es lógica. Una fila en devices solo confirma que se recibió la solicitud.
2. La TV obtiene los servicios de tv_settings. El móvil y el Web Player consultan los DNS del panel. [pushDNS](../../source/worker.mjs) copia la configuración a Pair. Si el envío falla, ambas vistas pueden diferir.
3. [loginProvider](../../pair/public-host.mjs) elige el único proveedor cuando hay uno. Con varios busca asignaciones manuales por usuario, luego accesos aprendidos no vencidos, prefijos exclusivos y finalmente un directorio opcional. Si hay varias coincidencias en un nivel se detiene. No prueba contraseñas en cada DNS.
4. [verifyProvider](../../pair/public-host.mjs) valida la cuenta con player_api.php del destino elegido. Comprueba autenticación, estado y vencimiento cuando están disponibles. Una respuesta válida permite guardar la lista cifrada y después el registro login. Son dos escrituras consecutivas.
5. [Inicio de la APK](../../android/assets/home.html) busca la URL activa, después la clave guardada y finalmente la primera lista disponible. La clave entregada por Pair depende de la URL. Un cambio de credenciales puede modificarla.
6. [Web Player](../../source/player/access.mjs) genera una MAC virtual para el navegador. Registra accesos de origen web y comparte el buscador global por nombre con la TV. No identifica físicamente el Firestick.

## Acceso móvil

[El módulo móvil](../../source/mobile.mjs) usa un mapa en memoria con sesiones de tres minutos. El usuario escanea el enlace y envía sus datos. Si falta una coincidencia se ofrecen proveedores por nombre. En el flujo automático la TV consulta el estado, recibe el aviso de disponibilidad y canjea la sesión con la clave de la TV. El móvil consulta el resultado con un comprobante distinto.

Tras enviar los datos quedan como máximo 20 segundos para el canje. El primer sondeo que informa disponibilidad marca la entrega. Si se pierde esa respuesta, otro sondeo puede dejar de indicar disponibilidad. Un reinicio del proceso pierde las sesiones en curso. Al canjear se retiran los datos temporales y se reserva un minuto para consultar el resultado. La ventana de espera del móvil y los tiempos de verificación deben probarse juntos.

## Riesgos por orden de intervención

| ID | Prioridad | Escenario | Decisión propuesta |
|---|---|---|---|
| F2-01 | Alta | El usuario Pedro ya inició en A. Otro Pedro intenta entrar en B desde otra TV. Una coincidencia global única puede dirigir las credenciales a A antes de verificar B. | Priorizar el vínculo confirmado del equipo y usuario. No aceptar el historial de otro equipo como prueba suficiente. Si hay duda, pedir selección antes de enviar la contraseña. |
| F2-02 | Alta | Misma MAC, nuevo usuario desconocido. La fila devices ya existe pero no identifica la nueva solicitud. | Crear una solicitud independiente y temporal. Nunca cambiar el estado de las demás cuentas. |
| F2-03 | Alta | La lista se guarda pero falla recordLogin. El cliente recibe error aunque ya existe una lista. | Confirmar vínculo, lista y registro en una transacción o mediante un mecanismo recuperable e idempotente. |
| F2-04 | Alta | El panel cambia un DNS y Pair conserva la revisión anterior. | Comparar revisiones y destino antes de validar. Mostrar sincronización pendiente y no reutilizar credenciales contra una URL nueva. |
| F2-05 | Media | Se pierde un sondeo QR, reinicia el contenedor o se repite el canje. | Permitir volver a consultar disponibilidad hasta confirmar el canje. Mantener un único consumo efectivo y mostrar cuándo regenerar el QR. |
| F2-06 | Media | Cambia la URL activa y la APK toma la primera lista disponible. | Restaurar por ID estable del vínculo. Si falta, mostrar el selector cuando haya varias posibilidades. |
| F2-07 | Alta | Un proveedor admite únicamente HTTP. | Identificar estos proveedores y el tramo sin cifrado. No confundir HTTPS del panel con protección de extremo a extremo. No guardar contraseñas en solicitudes, auditorías ni trazas. |

## Flujo objetivo para aprobación

```mermaid
flowchart TD
    A[Equipo y usuario] --> B{Vínculo confirmado y único}
    B -->|Sí| C[Validar con ese proveedor]
    B -->|No| D{Asignación fiable y única}
    D -->|Sí| C
    D -->|No| E[Elegir en móvil o solicitar asignación]
    E --> F[Confirmar destino y solicitar credenciales si faltan]
    F --> C
    C --> G{Cuenta válida}
    G -->|Sí| H[Confirmar vínculo y lista]
    G -->|No| I[Informar sin alterar otras listas]
```

**Reglas propuestas**

- El equipo conserva su identidad. La combinación equipo, cuenta y proveedor determina el acceso. La selección explícita permite cambiar de proveedor aunque coincida el nombre de usuario.
- Si el administrador asigna un DNS, la solicitud pasa de pendiente a asignada. Solo una validación correcta la convierte en vínculo activo. Si la app se cerró o caducó el intento, se vuelven a pedir las credenciales.
- Una solicitud puede caducar o cancelarse. Un fallo temporal no vence la cuenta. Un rechazo no dispara intentos con el resto de proveedores.
- Para 100 DNS, objetivo de cero consultas de autenticación mientras exista ambigüedad y una al destino confirmado. Medir por separado consultas locales, directorio y autenticación. No prometer identificación automática a partir de una URL base sin una relación verificable.

## Matriz de aceptación para la refactorización

| Caso | Entrada o acción | Resultado exigido |
|---|---|---|
| T01 | TV nueva, un DNS, cuenta válida | Una lista y un vínculo. Segundo acceso sin duplicados. |
| T02 | Misma TV, nuevo usuario de otro DNS | Conservar el vínculo anterior. Separar selección, favoritos e historial. |
| T03 | Mismo nombre en dos DNS, otra TV | No enviar contraseña basándose solo en registros globales. |
| T04 | Mismo nombre y dos proveedores en una sola TV | Permitir elegir explícitamente y recordar la cuenta seleccionada. |
| T05 | 100 DNS, cuenta desconocida, sin directorio | Cero intentos de contraseña. Solicitud o selección asistida. |
| T06 | Administrador asigna DNS tras cerrar la APK | Solicitar las credenciales de nuevo. No activar solo por asignación. |
| T07 | Clave incorrecta, cuenta vencida o proveedor caído | No crear una lista. Mantener intactas las demás cuentas. Distinguir incidencia temporal de rechazo. |
| T08 | QR vencido, sondeo perdido, doble envío o reinicio | Recuperar el intento o pedir un QR nuevo. Como máximo un vínculo por cuenta y equipo. |
| T09 | Error entre guardar lista y registrar acceso | Sin acceso parcial ni duplicados tras reintentar. |
| T10 | Cambio de URL o sincronización fallida | No enviar credenciales al destino desactualizado. Conservar el vínculo para revalidación. |
| T11 | Acceso web y TV con el mismo usuario | Separar MAC virtual y TV. Ninguna sesión concede acceso a la otra. |
| T12 | Actualización de APK con dos cuentas | Misma MAC, mismas listas y misma selección cuando sigue vigente. |

Existe una [prueba de primer acceso](../../tools/first-login.test.mjs) con SQLite y proveedores simulados. Cubre parte de los casos de registro, rechazo, QR y reutilización. La matriz anterior es un plan, no un informe de pruebas aprobadas. Repetir con MariaDB aislada y Fire TV antes del despliegue.

## Decisiones pendientes para la fase 3

1. Elegir si la selección por QR y la aprobación administrativa coexistirán. Recomendación: ofrecer ambas, con QR como primera opción.
2. Definir el alcance de cerrar sesión, desvincular una cuenta y retirar todas las listas administrativas.
3. Determinar si varias personas comparten la TV o necesitan perfiles protegidos. Conservar listas no implica mostrarlas automáticamente a cualquier usuario.
4. Decidir qué fuente determina la vigencia y cómo se tratan servicios sin fecha, renovaciones y demos.
