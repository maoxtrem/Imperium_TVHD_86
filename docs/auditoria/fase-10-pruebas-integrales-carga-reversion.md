# Fase 10 · Pruebas integrales, carga y reversión de la APK, Pair y el panel

27 de diciembre de 2026 · [Revisión 230e2ae](https://github.com/maoxtrem/Imperium_TVHD_86/tree/230e2ae4faafacfa9964794fedcc66cd67294c79) · [Índice](README.md)

**Decisión actual.** La ruta de registro repetido pasó el ensayo local. Falta demostrar que MariaDB, las imágenes desplegables y los dispositivos conservan la identidad y las listas durante una actualización y una recuperación. Se cierra el diagnóstico documental. La aprobación para producción queda pendiente. El Web Player queda fuera.

## 1. Resultados obtenidos

Se usaron copias temporales sin editar del [panel compilado](../../source/dist/server/index.js), [Pair](../../pair/pair-worker.mjs), su módulo public-host y el [esquema SQLite](../../bd/esquema.sql). Node 24.24.0, una instancia por módulo, claves aleatorias de prueba y proveedores vacíos. Se adaptó en memoria el entorno de [tools/prueba.mjs](../../tools/prueba.mjs) para invocar exclusivamente las rutas del alcance. PAIR_FETCH entregó la petición directamente al worker. Se deshabilitó la salida por fetch. No se ejecutó la suite completa ni se enviaron solicitudes al VPS.

### Registro y concurrencia simulada

POST /api/services con action=status. Generar los números 1 a 100 en hexadecimal, completar a 16 caracteres y repetir el conjunto cinco veces por fila. Mantener la base entre filas. Esperar cada lote mediante Promise.all antes del siguiente. Contar respuestas HTTP satisfactorias sin campo error y comprobar devices después de cada fila.

| Solicitudes simultáneas por lote | Consultas | Respuestas satisfactorias | Filas / MAC distintas | Tiempo total observado |
|---:|---:|---:|---:|---:|
| 1 | 500 | 500 | 100 / 100 | 1.266 ms |
| 10 | 500 | 500 | 100 / 100 | 529 ms |
| 50 | 500 | 500 | 100 / 100 | 513 ms |
| 100 | 500 | 500 | 100 / 100 | 443 ms |

**Resultado local:** 2.000 de 2.000 respuestas satisfactorias. La primera fila incluye las altas y las siguientes reutilizan los registros. Una sola pasada, sin red, Android, proxy ni conexiones MariaDB. Los tiempos son por fila y no permiten estimar usuarios simultáneos reales ni afirmar que un lote mayor mejore el rendimiento.

| Prueba adicional | Resultado observado | Límite |
|---|---|---|
| Simular Pair con respuesta 503 al consultar el equipo 101 | El panel devolvió 502. Tras restaurar el puente y repetir la consulta devolvió 200. Quedaron 101 filas e integridad SQLite correcta. | Fue un reintento explícito. No demuestra recuperación automática de ajustes. |
| Abrir /panel sin autorización del worker | 403 | No atraviesa el adaptador HTTP de producción. |
| Consultar /api/services con GET o con POST JSON de tipo arreglo | 405 y 400 respectivamente | Valida método y forma del mensaje. |
| Copia y reapertura en un ensayo independiente | Guardar 100 equipos con node:sqlite backup, agregar el 101 al original y abrir la copia aparte. Coincidieron los 100 valores de mac, device, mode y revision ordenados por device. integrity_check devolvió ok. | La copia no contiene el alta posterior. No se probaron listas cifradas, claves antiguas ni una recuperación MariaDB. |

## 2. Brechas del entorno de pruebas

| ID | Evidencia | Consecuencia |
|---|---|---|
| F10-01 | [package.json](../../package.json) declara test:production, pero la consulta de tools/prueba-produccion.mjs en esta revisión devolvió 404. | Resolver la referencia antes de tratar ese comando como prueba de publicación. |
| F10-02 | [La prueba existente](../../tools/prueba.mjs) sustituye ASSETS por android/vs_vps.apk y usa un hash fijo distinto de las [compilaciones 91–93](../../android/release.mjs). | El éxito de esa comprobación no valida la versión elegida por imperium_releases. Cotejar HEAD, GET, firma y manifiesto de la candidata. |
| F10-03 | [Panel](../../source/mariadb.mjs) y [Pair](../../pair/mariadb.mjs) tienen pools independientes de diez conexiones por defecto, configurables. [Compose](../../deploy/docker-compose.prod-86.yml) comparte MariaDB y utiliza etiquetas locales reutilizables. | Medir espera por servicio y registrar el identificador inmutable de ambas imágenes antes de sustituirlas. El número de conexiones no equivale al número de usuarios. |
| F10-04 | [respaldo.py](../../bd/respaldo.py) comprueba integridad para SQLite. Para el volcado MySQL comprueba ejecución y tamaño. | Exigir restauración aislada, lectura de campos cifrados y conciliación antes de confiar en un respaldo. |
| F10-05 | El ensayo directo omite servidor Node, autenticación del proxy, QR en memoria y contexto de reintentos. | Repetir las fallas de [fase 6](fase-06-sincronizacion-panel-pair-apk.md) atravesando el adaptador real con MariaDB. |

## 3. Preparación para pruebas de extremo a extremo

- Usar una red de laboratorio sin acceso a la base, secretos ni proveedores de producción. No arrancar el Compose de producción sin aislar nombres, redes, volúmenes, dominios y variables. Confirmar el destino antes de cada ejecución.
- Preparar una versión estable y una candidata del panel, Pair y APK. Registrar commit, identificadores de imagen, esquema, versión de claves, configuración anonimizada, código y huella de APK. Guardar aparte las claves de ensayo.
- Crear dos equipos, dos cuentas en una MAC, un usuario repetido en dos proveedores, una lista manual, otra de acceso automático, una cuenta vencida y una demo. Usar medios locales autorizados con pistas conocidas, datos vacíos y respuestas lentas o fallidas.
- Inventariar antes y después devices, imperium_device_profiles, panel_records, tv_lists, tv_settings, demo_windows, trials e imperium_releases. Comparar relaciones y contenido funcional por cuenta, además de totales. Registrar solo identificadores ficticios y resultados de igualdad.

## 4. Matriz integral pendiente

Cada recorrido requiere evidencia de pantalla, estado de Pair y persistencia en el panel cuando corresponda. Ejecutar en Android TV y Fire TV Stick. Repetir primero con la estable y después con la candidata sobre datos equivalentes.

| ID | Recorrido | Criterio de aceptación |
|---|---|---|
| I01 | Primera instalación, inicio y reinicio | Una identidad estable, sin duplicación ni solicitud de DNS al cliente. |
| I02 | Usuario conocido, desconocido y ambiguo con 1, 10 y 100 DNS simulados | Resolver solo el destino autorizado. Ante ambigüedad no enviar contraseñas a múltiples proveedores. Medir consultas por intento. |
| I03 | QR válido, duplicado, vencido y reinicio del panel | Un solo canje, entrada automática o recuperación visible y acceso manual disponible. |
| I04 | Misma MAC, cambio de cuenta y retorno | Se conserva cada vínculo. No se mezclan listas, favoritos ni historial. |
| I05 | Vencimiento, renovación y revocación de una lista | Solo cambia la cuenta afectada. No reaparece por una respuesta antigua. |
| I06 | Demo antes, al cumplir y después de 24 horas | Reabrir o reiniciar no prolonga el plazo. Una cuenta válida conserva acceso. |
| I07 | Guardar tema A y B, retrasar A y desconectar una TV | B prevalece. Distinguir recepción en Pair de aplicación en cada equipo. |
| I08 | Cambiar DNS y fallar a mitad del envío | Identificar pendientes y reanudar sin duplicar ni trasladar secretos a otro origen. |
| I09 | Catálogo grande, búsqueda y cambio de lista durante la carga | Conteos y orden de la lista activa. Descartar resultados tardíos. |
| I10 | Directo, segundo OK, cambio rápido y Atrás | Un solo audio, misma categoría y foco recuperado. |
| I11 | Película y serie con temporadas, episodios vacíos y error temporal | Reproducción o salida útil, reintento y retorno al elemento correcto. |
| I12 | Mando, pistas y accesibilidad en ambos motores de la APK | Una acción por OK, controles alcanzables, cambio real de pista y salida con Atrás. |
| I13 | Actualizar 91 y 92 a 93, y estable a candidata | Comprobar paquete, firma, MAC, dos listas, selección, favoritos y limpieza posterior del instalador privado. |
| I14 | Publicación concurrente, descarga interrumpida y permiso denegado | No instalar un archivo distinto al ofrecido. Recuperar control sin desinstalar. |
| I15 | Pair o MariaDB indisponible durante guardado | Sin éxito falso. Tras recuperar, conciliar destino y revisión sin doble escritura. |
| I16 | Restaurar servicios con clientes antiguos y nuevos | Compatibilidad de acceso, servicios y descarga. Sin pérdida de datos ni exposición de secretos. |

## 5. Plan de carga pendiente

Perfiles iniciales propuestos para laboratorio. No representan capacidad contratada ni métricas de producción. Cada usuario virtual espera la respuesta anterior y pausa entre 2 y 5 segundos. Usar identificadores y semillas repetibles. Separar altas en frío de consultas repetidas.

| Perfil | Ejecución propuesta | Qué observar |
|---|---|---|
| C1 · Referencia | 5 usuarios durante 5 minutos, tres repeticiones por versión | Latencia mediana, p95 y p99 por ruta, peticiones por segundo y errores. |
| C2 · Escalones | 10, 25, 50 y 100 usuarios, 5 minutos por nivel | 70 % estado, 15 % acceso simulado, 10 % consulta administrativa y 5 % cambios de ajustes en datos aislados. |
| C3 · Reconexión | 100 equipos en 30 segundos tras recuperar Pair. Repetir tres veces | Altas duplicadas, peticiones repetidas, cola de pendientes y tiempo hasta converger. |
| C4 · Contención | 10 operaciones concurrentes sobre una MAC y otras 10 sobre MAC diferentes, 50 rondas | Conflictos de revisión, escrituras perdidas, bloqueo SQL y aislamiento. |
| C5 · Estabilidad | 60 minutos al último nivel estable y 10 minutos de reposo | Memoria, CPU, conexiones ocupadas, espera del pool, retraso del bucle de eventos y recuperación. |
| C6 · Distribución | 1, 5 y 10 descargas simultáneas de ensayo junto con consultas HEAD y estado | Bytes, hash final, ancho de banda y latencia del panel. Separar descargas de consultas pequeñas. |

**Umbrales provisionales.** Acordarlos después de medir la estable. Comparar tres ejecuciones equivalentes. Investigar si el p95 por ruta empeora más del 20 % frente a la estable o los errores inesperados superan el 1 % durante dos minutos consecutivos. Separar rechazos esperados y fallas inyectadas. No escalar mientras haya saturación o pendientes sin explicar. Interrumpir de inmediato ante mezcla de cuentas, pérdida de datos, exposición de secretos, instalación incorrecta o salida del entorno aislado.

## 6. Ensayo de reversión

1. **Establecer el punto de recuperación.** Guardar las dos imágenes anteriores por identificador, APK aprobadas, historial de versiones, configuración y respaldo consistente. Anotar última escritura incluida, marcas de tiempo UTC y versión de claves. Ensayar primero la restauración en una base nueva.
2. **Introducir fallas controladas.** Probar por separado caída de Pair, imagen del panel incompatible con la publicación activa, cambio de esquema incompatible y candidata Android defectuosa. Registrar el instante del fallo y el último cambio correcto.
3. **Contener.** Pausar la distribución candidata y las escrituras afectadas en el laboratorio. Conservar trazas saneadas y una copia del estado posterior. Quitar la obligatoriedad no retira una oferta publicada.
4. **Servicios.** Si el esquema sigue siendo compatible, volver a las imágenes verificadas sin restaurar datos. Validar primero Pair y después el panel. Si las imágenes antiguas no incluyen el código activo, preparar una imagen compatible con ese artefacto antes de dirigir tráfico.
5. **Datos.** Si existe daño o incompatibilidad, restaurar en otra base con las claves correspondientes. Conciliar altas, revocaciones y publicaciones posteriores al respaldo. No sobrescribir la base original. Bloquear el retorno si se pierde un vínculo o revive un permiso revocado.
6. **APK.** Para equipos ya actualizados, preparar una compilación correctiva de código superior, mismo paquete y firma compatible. Ensayar sobre el equipo afectado, sin desinstalar ni borrar datos. No reducir el máximo publicado para intentar una reversión del cliente.
7. **Validar y reabrir.** Repetir I01, I03–I05, I07, I10, I13 e I16. Verificar descarga directa y lectura de listas cifradas. Medir tiempo desde la interrupción hasta el servicio validado y pérdida efectiva de escrituras confirmadas. No aceptar pérdidas de identidad, listas o revocaciones. Mantener el entorno anterior disponible hasta la conciliación final.

## 7. Registro y decisión de salida

Por prueba guardar ID, fecha UTC, versión estable y candidata, equipo, conjunto de datos, pasos, resultado esperado y observado, métricas, evidencia saneada y responsable. Estados: aprobado, fallido, bloqueado, pendiente o no aplicable con justificación. Nunca adjuntar URLs autenticadas, contraseñas, tokens, QR activos ni identificadores reales.

**Criterio propuesto para avanzar.** Exigir todos los recorridos críticos aplicables aprobados, umbrales de carga acordados y cumplidos, recuperación cronometrada y una restauración validada. La prueba SQLite es una referencia de regresión local. Quedan pendientes I01–I16, C1–C6, restauración MariaDB y pruebas físicas. El siguiente paso documental es ordenar la refactorización por dependencias, asociando cada cambio a una prueba y a su vía de reversión.
