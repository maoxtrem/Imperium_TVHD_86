# Primer acceso con varios DNS

En Servidores DNS, configura un prefijo solo si es exclusivo de un proveedor. Por ejemplo, norte_ identifica norte_123. Las coincidencias distinguen mayúsculas. No uses un prefijo compartido.

La resolución prioriza la asignación manual, después un acceso vigente confirmado y después un prefijo único. Si no hay coincidencias se puede integrar un directorio de confianza. No se prueban credenciales en varios servidores. Las coincidencias ambiguas requieren elegir el proveedor.

## Directorio opcional

En deploy/env.production de panel y pair, IMPERIUM_DIRECTORY_URL debe ser un servicio HTTPS de confianza con host público y sin parámetros. IMPERIUM_DIRECTORY_TOKEN es un secreto exclusivo para ese servicio. No uses el endpoint de reproducción ni una clave de revendedor sin un adaptador compatible.

El servicio recibe POST JSON {"username":"nombre"} con Authorization Bearer y debe responder 200 JSON {"dns":"https://proveedor.example.org"} con la base exacta registrada en el panel. Devuelve 404 o 409 si falta la cuenta o es ambigua. No recibe la contraseña. Tiempo de respuesta máximo de tres segundos. Sin redirecciones.

## Sin directorio ni prefijo

En el primer acceso escanea el QR de la TV e introduce los datos. Si se solicita, elige el nombre del proveedor y pulsa Iniciar sesión otra vez. La TV debe estar abierta. Tras validar la cuenta se registran la MAC de la aplicación, el usuario y el proveedor. El inicio automático posterior consulta esa asociación. El Web Player también permite la selección explícita y utiliza una MAC virtual.

Ejecuta node tools/first-login.test.mjs con Node 24. Despliega juntos panel y pair. Guarda de nuevo los DNS modificados para sincronizar la configuración de TV.
