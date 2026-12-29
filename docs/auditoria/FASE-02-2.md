# Fase 2.2 · Servicios vinculados por MAC y usuario

Requiere el esquema de Fase 2 y IMPERIUM_PHASE2=1 en ambos servicios. Sin migración ni cambio de publicación. Mantener el mismo secreto de Pair y una instancia de panel para las sesiones QR en memoria. No usar versiones diferentes de Pair y panel durante el canje.

En Usuarios MAC, Vincular resuelve una solicitud pendiente y autoriza el destino de validación. En Servicios por dispositivo y usuario se puede elegir un vínculo reciente o escribir la MAC y el usuario y agregar otro proveedor. Desvincular oculta la lista al volver a cargarla y bloquea nuevos accesos a esa combinación en Pair. No revoca credenciales en el servidor externo ni borra datos de listas descargadas previamente. Para cambiar el proveedor, agregar primero el nuevo y desvincular el anterior.

La ruta se fija a la revisión del servidor. Si cambia su URL, volver a vincular. La selección utiliza un identificador por dispositivo, nombre de usuario y revisión, comprobado contra los destinos autorizados en cada envío. Si solo hay un vínculo, la contraseña se comprueba directamente. Si no hay ninguno se conserva el directorio, prefijo o historial verificado inequívoco de 2.1. Si tampoco resuelven, la TV solicita vinculación al administrador. La presencia de un único DNS global no autoriza una cuenta desconocida.

La APK 94 abre un diálogo nativo de selección después de enviar el usuario cuando Pair devuelve varias opciones. El QR espera al canje de la TV antes de mostrar los servicios en el teléfono. El estado de selección conserva temporalmente las credenciales en memoria durante un máximo de un minuto. La APK 93 no tiene el diálogo nativo. Usar QR o actualizar al cliente 94.

## Artefacto de prueba

Desde la raíz del repositorio ejecutar python3 tools/restore94.py. Genera android/Imperium_TVHD_94.apk a partir del instalador 93 original y android/94.delta, sin claves. Verifica ambos SHA-256. La nueva APK es 0.0.4 (94) y su SHA-256 es afe359570c01af981c4d5fd890af75d24f9dec62e83e27626117c0b9b58e94e4. No se modifica release.mjs ni la descarga activa. Para una nueva compilación desde los fuentes, tools/build94.py requiere Python con cryptography, Java, SMALI_JARS con smali y baksmali 2.5.2 y sus dependencias e IMPERIUM_KEY_FILE apuntando a la clave privada original fuera del repositorio.

## Verificación

Ejecutar npm run test:fase2 y node tools/first-login.test.mjs antes de desplegar. Las pruebas usan proveedores simulados y SQLite. En MariaDB y Fire TV comprobar dos proveedores con el mismo nombre de usuario en una MAC, otra MAC con un único vínculo, cambio de usuario, QR, contraseña inválida, cancelar con Atrás, renovar listas después de desvincular y actualización sobre 93. No publicar automáticamente ni limpiar datos de producción.
