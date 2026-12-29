# Fase 1 original · Arquitectura y modelo de datos

28 de diciembre de 2026 · [Auditoría](README.md) · [Plan](PLAN-MAESTRO-REFACTORIZACION.md)

Esta entrega implementa la proyección de los datos originales en tablas paralelas. No cambia las fuentes de lectura o escritura del panel, Pair o APK. No ejecutar en producción. La fase 2 de autenticación queda separada.

## Modelo

- [Esquema](../../bd/fase1.sql). El prefijo f1_ aísla las once tablas. Las claves de equivalencia son deterministas. devices conserva identificador, MAC, última conexión, revisión y tipo. providers utiliza el ID del panel y endpoints identifica la revisión de su dirección. La herramienta no guarda claves del equipo, secretos ni URLs de listas. Los nombres de usuario y las MAC son datos personales que requieren una base restringida.
- accounts usa el nombre exacto dentro de su proveedor como identidad provisional. No hay ID externo fiable en las entradas migradas. device_accounts permite varias cuentas por TV y varias TV por cuenta. Dos cuentas homónimas en proveedores distintos permanecen separadas. Las restricciones compuestas evitan asignar a una TV una lista de otro equipo.
- sources retiene la procedencia y ventana original de cada asignación. playlists conserva una referencia independiente por fuente para que una eventual unificación sea reversible. Las M3U independientes no requieren vínculo Xtream. Los secretos permanecen en los datos cifrados originales. No inferir que las filas proyectadas concedan acceso ni usar los conteos como total de listas visibles.
- pending_assignments conserva solicitudes administrativas sin asignación efectiva. login_requests queda vacía por diseño, pues un acceso histórico no representa una solicitud nueva. demo_windows mantiene inicio y final. legacy_map relaciona referencias derivadas con sus destinos. Las observaciones de inicio, los ajustes, las versiones y los códigos de prueba originales quedan intactos.

## Procedimiento de laboratorio

1. Usar una copia cerrada a escrituras de MariaDB, sin tráfico de clientes. Verificar previamente la restauración y aislar la red. Para evitar errores de destino, el comando solo admite nombres que comiencen por imperium_f1_lab_ y terminen en letras minúsculas, números o guion bajo. No usa el entorno DB_* normal. Ejecutar desde la raíz del repositorio con Node 24 y dependencias del lockfile.
2. Configurar mediante el gestor privado del laboratorio F1_DB_HOST, F1_DB_NAME, F1_DB_USER, F1_DB_PASSWORD y F1_PAIR_SECRET. La última corresponde a la clave de la copia para leer las asignaciones cifradas. No cambiarla, imprimirla ni incluirla en Git. Dar solo lectura sobre las tablas fuente y permisos de creación, índice, lectura e inserción limitados al modelo paralelo.
3. Ejecutar la vista previa. Inspeccionar cantidades y motivos de bloqueo. El diagnóstico devuelve únicamente agregados. Un registro pendiente no equivale a una cuenta activa. Revisar especialmente la cantidad de usuarios pendientes, asignaciones, listas independientes y demos.

```sh
npm ci --ignore-scripts --no-audit --no-fund
npm run test:fase1
npm run fase1 -- --preview
```

4. Solo con copia aislada verificada y sin conflictos, materializar y repetir sobre la misma instantánea.

```sh
npm run fase1 -- --apply-lab
npm run fase1 -- --apply-lab
```

La segunda pasada debe dar status verified e inserted 0. El informe compara las filas proyectadas con las persistidas, sin garantizar paridad de permisos de reproducción. El modo preview no crea tablas. Código 2 indica registros bloqueados. Código 1 señala fallo de configuración, SQL o divergencia. La herramienta no sobreescribe tablas con datos divergentes. En MariaDB la creación de estructuras puede persistir aunque se reviertan las inserciones. Ante cambios de origen usar una copia nueva. Para revertir, descartar solo el laboratorio después de conservar evidencia anonimizada. No ejecutar borrados en el servidor activo.

## Pruebas

[Pruebas de fase 1](../../tools/fase1.test.mjs). Ocho pruebas locales con SQLite en memoria, entre ellas una que ejecuta el worker real de Pair con entradas ficticias antes y después de la proyección. El caso MariaDB se ejecuta únicamente al indicar F1_MARIA_TEST=yes y proporcionar las variables de conexión de una base vacía y desechable llamada imperium_f1_lab_test_* sin tablas. Crea los esquemas originales y datos sintéticos con una clave aleatoria. No usar una copia real para ese caso. Cada ejecución requiere una base vacía distinta.

```sh
F1_MARIA_TEST=yes npm run test:fase1
```

## Pendiente antes de activar

Validar MariaDB en el entorno de destino, revisar los registros sin equivalencia y probar recuperación de la base, claves y listas. El proceso actual lee una instantánea completa en memoria y exige origen inmóvil. Medir memoria y duración antes de considerar migraciones por lotes. No hay escritura doble ni autorización desde las tablas nuevas. Conservar el modelo anterior hasta validar las fases de autenticación y vigencia, incluidas las reglas de normalización por proveedor.
