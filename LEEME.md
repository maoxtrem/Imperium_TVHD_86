# Imperium TVHD • Entrega 86 para VPS

Copia reconstruida de los materiales de desarrollo. No es una imagen del VPS. El paquete reúne el APK firmado 86, los archivos de servidor recuperados de las entregas 79 y 76, la activación, recursos del reproductor y las adaptaciones para dominio propio. No sobrescribir el proyecto activo con este directorio. Comparar antes con /root/projects/apps/prod/Imperium_TVHD.

## Prueba local
Usa Node.js 24 con node:sqlite, sin instalar paquetes de npm. Desde la carpeta descomprimida ejecuta

    npm run build
    npm test
    node tools/local.mjs

Abre http://127.0.0.1:18787/ y http://127.0.0.1:18787/reproductor/. Cierra con Ctrl+C. Usa datos ficticios. El adaptador local crea sus propias claves y SQLite bajo .local y confía en el acceso de la máquina local. Nunca lo expongas al público ni lo uses con datos reales. El acceso a proveedores y los enlaces absolutos de descarga requieren Internet. El APK local está en android/vs_vps.apk.

## Componentes
- source/page.html, worker.mjs y player/ contienen panel, rutas y reproductor. dist/client contiene las imágenes, temas, CSS, JS, HLS y MPEG-TS. build.mjs genera dist/server/index.js.
- pair/pair-worker.mjs implementa registro, MAC, listas y demos. pair/schema y source/drizzle contienen las migraciones originales.
- android incluye APK, manifiesto binario, assets, GIF, MP4 y código Smali extraído de los DEX de aplicación. Las bibliotecas compiladas están en el APK. No se recuperó un proyecto Gradle original de la 86. No incluye claves de firma. Para futuras actualizaciones conserva la firma original.
- android/instalar-docker86.py es la herramienta previa para la descarga en el proxy específico del VPS. No instala el backend. Revisar los montajes antes de ejecutarla. deploy/nginx.conf.fragment es una alternativa para Nginx nativo. No aplicar ambas.
- tools/prueba.mjs prueba la aplicación con bindings simulados y SQLite temporal. No valida reproducción real ni el mando Fire TV.

## Dependencias que cubría el alojamiento anterior
Se sustituyeron las URL de ChatGPT Sites y la dependencia de su sesión. Ahora el panel restringe /, /panel y /trial. El adaptador de producción debe autenticar al administrador y establecer ADMIN_AUTHENTICATED por petición únicamente tras verificarlo. Nunca aceptar este valor del cliente. Proteger también el acceso directo a los contenedores.
- panel.imperiumtvhd.com sirve el panel, POST /api/services y /vs_vps.apk. El archivo que debe servir ASSETS en esa ruta es android/vs_vps.apk.
- webplayer.imperiumtvhd.com redirige la raíz a /reproductor/. El Web Player requiere cookies, el acceso del proveedor y permisos para los orígenes del relay. Revisar source/player/relay.mjs y catalog.mjs antes de agregar un proveedor.
- pair.imperiumtvhd.com recibe /pair y sirve /demo/list/. El panel llama por HTTPS o usa PAIR_FETCH para una conexión interna. apk.imperiumtvhd.com redirige la raíz a la descarga. Conservar el Host original en Nginx.
- El adaptador del VPS debe suministrar DB con prepare/bind/run/first/all, ASSETS.fetch y variables privadas. PAIR_SECRET debe ser idéntica en panel y pair. PLAYLIST_KEY debe conservar el valor anterior. Cambiar estos secretos puede alterar las MAC derivadas o impedir leer listas. Revisar INITIAL_SERVICES, INITIAL_EXPIRIES y DATE_FIX_45 antes de migrar. No se incluyen secretos ni datos de clientes.
- No se recuperaron el adaptador Docker real, los certificados, la autenticación de producción, ni las rutas móviles completas /movil y /vincular. El QR debe comprobarse antes de publicar. La configuración de TMDB guardada no garantiza integración de portadas. No se ha verificado el streaming externo.

## Base de datos
bd/imperium_vacia.sqlite contiene siete tablas sin datos. bd/esquema.sql es el esquema conjunto para SQLite nuevo. No lo apliques sobre la BD activa. Si usas las migraciones por servicio, no ejecutes además el esquema conjunto. El motor del VPS no está confirmado. Si usa PostgreSQL o MySQL hay que adaptar SQL y bindings. La copia de pruebas antigua contiene datos privados y no representa producción.
El índice unique_mac histórico impide dos filas de usuario para la misma MAC. bd/opcional_varias_listas.sql elimina esa restricción solo en una copia SQLite. Revisar también guardado, identificación de lista y sincronización antes de usarla. No altera la copia incluida por defecto.

Para respaldar datos reales en el VPS, comprueba primero el motor y el nombre del contenedor con docker ps. Elige una sola opción. El script crea una carpeta privada en el directorio personal, no sube datos ni guarda contraseñas en el ZIP.

    python3 bd/respaldo.py sqlite /ruta/real/base.sqlite
    python3 bd/respaldo.py postgres CONTENEDOR imperium_tvhd
    python3 bd/respaldo.py mysql CONTENEDOR imperium_tvhd

Las variantes Docker requieren herramientas y credenciales existentes en el contenedor y no se probaron en tu servidor. Respaldar por separado si pair usa otra BD. Verificar la restauración fuera de producción y guardar las claves originales en un almacén privado separado. Nunca colocar los datos ni este ZIP en el directorio web público. Solo distribuir el APK.
