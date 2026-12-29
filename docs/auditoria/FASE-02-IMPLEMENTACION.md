# Fase 2 · Autenticación de TV, MAC y QR

Estado experimental, desactivado por defecto. Base 806fdbcc. Se conserva el protocolo de la APK instalada. Sin cambios de binario ni del reproductor web.

## Laboratorio aislado

Usar dos instancias independientes de panel y Pair en red privada con una copia desensibilizada de MariaDB. No ejecutar el compose de producción, que fija DB_NAME. No apuntar los servicios a los dominios públicos de producción. Verificar que DB_HOST, DB_NAME, usuario restringido, PAIR_INTERNAL_URL y secretos son los del laboratorio. Preservar el secreto de cifrado correspondiente al conjunto de pruebas. Para datos sintéticos usar un secreto nuevo. Ejecutar con Node 24 y dependencias instaladas desde el lockfile.

1. Sobre la copia original, completar la Fase 1 con F1_DB_HOST, F1_DB_NAME (imperium_f1_lab_*), F1_DB_USER, F1_DB_PASSWORD y F1_PAIR_SECRET. Exigir verified antes de continuar. Conservar un snapshot de laboratorio.
2. Ejecutar node tools/fase2-init.mjs --apply-lab dos veces. Comprueba el nombre de la BD y crea tres tablas auxiliares. Comprobar claves externas y colación binaria. No volver a migrar F1 después de registrar actividad nueva.
3. Activar IMPERIUM_PHASE2=1 en ambos procesos aislados. Usar un único proceso de panel para QR, con HTTPS y el host de panel resuelto de forma privada en el entorno de prueba. Comprobar en la copia que los servicios DNS coinciden con la configuración sincronizada de Pair.
4. Ejecutar npm run test:fase2 y node tools/first-login.test.mjs. Estas pruebas usan SQLite en memoria y proveedores simulados. La prueba opcional MariaDB de F1 requiere su propio laboratorio vacío.
5. Probar por HTTP interno del laboratorio el puente real panel → Pair → MariaDB y por HTTPS la APK de prueba en un dispositivo aislado. Comprobar MAC estable, perfil, dos usuarios en un equipo, una cuenta en tres equipos, dos proveedores con el mismo usuario, cambio de URL, vencimiento, contraseñas inválidas, cancelación, QR repetido y dos reintentos simultáneos. Verificar UI, filas y listas después de reiniciar. Registrar solo conteos y estados. No aprobar producción hasta completar estas pruebas.

## Resolución y persistencia

La MAC es el identificador derivado por Pair del Android ID y el secreto existente. No acredita titularidad. Cada acceso requiere validación del proveedor. Una selección explícita usa un identificador ligado al servidor y su URL. En automático se prioriza asignación vigente, lista activa en tv_lists para ese equipo y usuario, registro manual, proveedor único, prefijo único y directorio completo vigente. Si hay conflicto se solicita selección. Los prefijos deben ser exclusivos y controlados por el operador. No probar la contraseña contra múltiples DNS. Un proveedor HTTP recibe datos sin cifrado.

Usuarios MAC muestra hasta 100 solicitudes vigentes, pendientes primero. El intento sin destino guarda usuario y equipo durante diez minutos de vigencia, hasta diez pendientes por equipo. La asignación requiere reintentar desde la TV. Un acceso correcto guarda cuenta, vínculo, origen, lista cifrada y actividad en una transacción. Las solicitudes caducadas dejan de ser elegibles, sin purga física automática. Definir retención antes del despliegue.

QR automático usa un código de tres minutos y una ventana de veinte segundos para canjear tras el envío. La sesión reside en memoria. El móvil utiliza servicio único, prefijo o directorio y pide elegir por nombre si hace falta. El identificador de TV llega en el canje. La APK antigua sin canje nativo mantiene el flujo anterior. Reiniciar el panel invalida códigos abiertos.

## Directorio opcional

Configurar solo en Pair IMPERIUM_SNAPSHOT_URL (HTTPS público sin parámetros ni redirecciones) e IMPERIUM_SNAPSHOT_TOKEN. En Usuarios MAC pulsar sincronizar directorio. El adaptador autorizado debe devolver JSON con complete=true, expiresMs en milisegundos UTC futuro hasta una hora, providers con una entrada por cada DNS registrado. Cada entrada contiene id interno del DNS, origin igual a la URL base sincronizada, complete=true y users como arreglo de nombres exactos sin contraseñas. Máximo 8 MiB. El índice se reemplaza en transacción. Un error conserva el índice previo hasta caducar. Los cambios de catálogo invalidan su uso. Esta integración requiere un adaptador del operador y renovación manual. Sin API usar asignación, prefijo o QR.

## Reversión

Desactivar IMPERIUM_PHASE2 en ambos procesos del laboratorio y volver a sus imágenes anteriores. Las listas y la actividad escritas correctamente permanecen en el esquema compatible. Para revertir datos de las pruebas restaurar únicamente la copia aislada desde su snapshot. No borrar tablas compartidas ni rotar PAIR_SECRET.
