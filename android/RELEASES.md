# Imperium TVHD

La primera publicación semántica es 0.0.1 (91). La tabla imperium_releases se inicializa al consultar la descarga o el panel. Las fechas corresponden a la primera publicación en cada base de datos. Las compilaciones 87 a 90 preceden al registro. El instalador se descarga siempre desde https://panel.imperiumtvhd.com/vs_vps.apk.

## Publicar

1. Generar y firmar fuera del servidor con la misma clave, identificador de paquete y un código Android superior. Mantener la clave fuera del repositorio. Verificar firma, manifiesto y SHA-256. Para correcciones incrementar el parche, para funciones compatibles el menor y para rupturas el mayor una vez estable.
2. Incluir la nueva compilación en la construcción de las dos imágenes junto con las publicadas. Añadir al final de builds en release.mjs los campos code, name, sha y notes. Para recuperar código anterior, recompilarlo con versión y código nuevos y añadir restoreOf con el código original. Conservar el soporte de actualizaciones y la compatibilidad de los datos.
3. Desplegar panel y pair. En Versiones de la app elegir la compilación, revisar las notas y pulsar Publicar versión. El panel solo permite los archivos incluidos con hash verificado. Si falta el binario publicado devuelve 503. Mantener la política opcional durante las pruebas. El modo obligatorio requiere un cliente 91 o posterior y una consulta exitosa, y permite salir. Android pide autorización para instalar.
4. Verificar HEAD, GET y firma. Comprobar MAC, listas e inicio con la aplicación anterior y después de instalar encima. Al volver a abrir la app se elimina exclusivamente el instalador interno cuya firma y paquete coinciden y cuyo código no supera el instalado. Los archivos de Downloader se administran aparte.

Prueba local con Node 24 desde la raíz del proyecto

    node android/build91.mjs
    node tools/releases91.test.mjs
