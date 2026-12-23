# Imperium TVHD 87

Docker ejecuta `node android/build87.mjs` con la APK 86 original y el delta firmado. La huella SHA-256 esperada de la 87 actualizable es `cfe0a63e337663f83e13001562f91e814804114150e27a0d8d34c61962d1f552`. No hace falta una clave de firma para reconstruirla.

El botón de Ajustes y el inicio consultan HEAD /vs_vps.apk por HTTPS. El servidor entrega X-Imperium-Version-Code. Con una versión superior, el usuario puede descargar la APK. El cliente valida paquete, código y firmas antes de abrir el instalador del sistema.

Para futuras publicaciones, usa un versionCode mayor de 87 y la misma firma. Actualiza el artefacto verificado en Docker y releaseCode en source/prod-server.mjs juntos. Comprueba la cabecera pública y el archivo servido. Nunca desinstales la aplicación para actualizarla.

Los fuentes de referencia de la 86 permanecen intactos. changes.patch documenta los puntos de entrada y el dominio predeterminado. Updates.smali pertenece a classes8/com/ibopro/ultra. provider.py agrega el proveedor privado al manifiesto binario v87 que ya incluye REQUEST_INSTALL_PACKAGES y restringe el acceso a cache/updates/. No guardes claves privadas en el repositorio.
