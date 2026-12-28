# Fase 8 · Versiones y distribución de la APK

27 de diciembre de 2026 · [Base b07a40d](https://github.com/maoxtrem/Imperium_TVHD_86/tree/b07a40de9861ce1c358a7e8ef1af4dc05e5b3e02) · [Índice](README.md)

**Conclusión.** La compilación más alta incluida es 0.0.3 (93). La descarga depende de la fila de mayor código publicada en MariaDB. Una instalación nueva del servidor sin historial comienza en 91. Por eso copiar los archivos al VPS puede dejar a un usuario de 91 viendo «Ya tienes la versión más reciente».

Revisión del repositorio y de tres APK guardadas del proyecto. Sin cambios de publicación, consultas a producción ni instalación en Fire TV. La versión activa del VPS sigue sin verificar. Web Player fuera del alcance.

## 1. Evidencia sobre los instaladores

Se calculó SHA-256 sobre cada archivo completo y se comparó con [builds](../../android/release.mjs#L5-L19). Se leyeron los elementos del AndroidManifest.xml binario dentro de cada APK y el certificado JAR mediante keytool -printcert -jarfile. Los nombres locales difieren de los nombres por código que usa el servidor.

| Archivo inspeccionado | versionName | versionCode | Bytes | SHA-256 abreviado | Coincidencia completa |
|---|---|---:|---:|---|---|
| Imperium_TVHD_0.0.1.apk | 0.0.1 | 91 | 28 554 311 | ed72dd53ae15 | Sí |
| Imperium_TVHD_0.0.2.apk | 0.0.2 | 92 | 28 557 542 | 1669db311f3f | Sí |
| Imperium_TVHD_0.0.3.apk | 0.0.3 | 93 | 28 560 341 | c7643fe65454 | Sí |

Los tres declaran com.ibopro.ultra y muestran la misma huella SHA-256 de certificado JAR:

`203f85f56f921082f982b99ed7d08958fce9c7eb0e1eac7580a0e93e4bc699f5`

**Cierre parcial de [F7-01](fase-07-permisos-credenciales-seguridad.md).** Los tres manifiestos finales declaran INTERNET, ACCESS_NETWORK_STATE y REQUEST_INSTALL_PACKAGES. Incluyen androidx.core.content.FileProvider con autoridad com.ibopro.ultra.provider, sin exportar y con permisos temporales de URI habilitados. El manifiesto suelto 86 no representa estos instaladores. Falta comprobar cada esquema de firma con apksigner verify --verbose --print-certs y ejecutar la actualización real. Comparar certificados no garantiza que se conserven la MAC y las listas.

## 2. Qué controla cada versión

| Etapa | Fuente de verdad | Comportamiento observado |
|---|---|---|
| Preparación | [release.mjs](../../android/release.mjs#L5-L19) | Al importar, exige códigos crecientes, nombre de tres componentes y hash del archivo por código. Una APK ausente o distinta puede impedir el arranque incluso si aún no está publicada. |
| Publicación | [Panel](../../source/page.html#L390-L423) y [administración](../../android/release.mjs#L43-L64) | /admin/releases ofrece compilaciones superiores. publish inserta una fila. save edita notas y obligatoriedad e incrementa revision. Un cambio concurrente puede devolver 409. |
| Selección | [history y download](../../android/release.mjs#L23-L42) | INSERT IGNORE inicializa 91. Gana el mayor code publicado, independientemente de la fecha. Se exige coincidencia de código, nombre y hash con la imagen local. |
| Distribución | [Panel](../../source/prod-server.mjs#L14-L20) y [worker](../../source/worker.mjs#L167-L174) | https://panel.imperiumtvhd.com/vs_vps.apk admite HEAD y GET. Devuelve nombre estable, tipo APK, longitud y no-store. |
| Enlaces cortos | [Pair](../../pair/pair-worker.mjs#L596) | La raíz de apk.imperiumtvhd.com y los alias enumerados redirigen con 302 al panel. /91 y /92 tampoco fijan una versión histórica. No se observa /93 en esa lista. |
| Detección | [Updates.smali](../../android/updater/Updates.smali#L88-L158) | Usa HTTPS sobre Server.root más /vs_vps.apk. HEAD requiere 200 y lee X-Imperium-Version-Code, X-Imperium-Version-Name y X-Imperium-Required. No sigue redirecciones. |
| Instalación | [Descarga](../../android/updater/Updates.smali#L169-L249) y [diálogo](../../android/updater/Updates.smali#L275-L378) | Límite de 100 MiB. Comprueba paquete, código superior al instalado e igual al anunciado y firmas. Abre el instalador del sistema. El usuario debe completar la actualización. |

### Qué debería ver el cliente

| Código publicado | Instalado 91 | Instalado 92 | Instalado 93 |
|---|---|---|---|
| 91 | Sin oferta | Sin oferta, servidor por detrás | Sin oferta, servidor por detrás |
| 92 | Ofrece 92 | Sin oferta | Sin oferta, servidor por detrás |
| 93 | Ofrece 93 directamente | Ofrece 93 | Sin oferta |

Matriz derivada de la comparación numérica del actualizador revisado, suponiendo consulta válida. Verificar el comportamiento de las versiones anteriores en equipos reales. Cambiar notas o marcar obligatoria una versión ya instalada no incrementa el código.

## 3. Hallazgos para la refactorización

| ID | Prioridad | Riesgo y decisión propuesta |
|---|---|---|
| F8-01 | Alta | La versión incluida, la publicada y la servida pueden diferir. Mostrar las tres y bloquear publicación hasta validar todas las imágenes que importan el catálogo, incluido [Pair](../../pair/prod-server.mjs#L1-L11). |
| F8-02 | Alta | Ante fila incompatible download devuelve 503 y el worker transforma el fallo en 404. Conservar la causa en diagnóstico interno y diferenciar imagen desactualizada de ruta inexistente. |
| F8-03 | Alta | Un enlace que funciona en Downloader puede fallar en el actualizador por el 302. Validar el destino HTTPS directo en cada cambio de dominio y comprobar HEAD y GET por separado. |
| F8-04 | Alta | Si se publica otra compilación entre HEAD y GET, el código descargado puede diferir. Mantener el rechazo seguro, volver a consultar y pedir confirmación de la nueva oferta. Evaluar una URL inmutable por versión para clientes futuros. |
| F8-05 | Media | [El aviso](../../android/updater/Updates.smali#L320-L370) imprime 0.0.3 como versión instalada fija. Obtener versionName del paquete. Un código remoto positivo inferior también puede mostrar «más reciente». Distinguir servidor atrasado en diagnóstico. |
| F8-06 | Media | [auto](../../android/updater/Updates.smali#L18-L57) consulta una bandera estática que se activa al ofrecer la actualización. Una oferta previa puede suprimir otro aviso automático en el mismo proceso. Probar reanudación, consulta manual y cancelación del instalador obligatorio. |
| F8-07 | Media | [clean](../../android/updater/Updates.smali#L391-L428) se invoca en el siguiente trabajo de comprobación. El archivo privado updates/Imperium-update.apk se elimina si es reconocible, coincide en paquete y firma y su código ya no es superior. Cancelar puede dejar el candidato en caché. Definir caducidad de parciales y cancelados sin tocar datos ni archivos externos de Downloader. |
| F8-08 | Alta | Volver a una imagen antigua incompatible con la fila máxima puede romper la descarga. Conservar los artefactos publicados y preparar una restauración con código superior. |

## 4. Procedimiento propuesto para publicar y recuperar

1. Asignar nombre visible y código creciente independientes. Ejemplo hipotético de parche posterior a 93: 0.0.4 (94). Nunca reutilizar un código. El formato de tres números por sí solo no garantiza progresión semántica.
2. Cotejar paquete, firma, permisos, tamaño, hash completo y manifiesto final. Guardar evidencias por compilación. Preparar imágenes de panel y Pair con los artefactos anteriores y el nuevo.
3. Probar en un entorno aislado con copia saneada del historial. Mantener activa la versión anterior mientras se valida la candidata. La selección actual es global y no ofrece por sí sola distribución por grupos.
4. Publicar primero como opcional tras validar el piloto. Comparar el HEAD directo con el GET descargado, incluyendo hash y manifiesto. Registrar por separado oferta, descarga, apertura del instalador y versión observada al volver. No equiparar una descarga a una instalación.
5. Si falla, suspender la obligatoriedad cuando proceda. Esto no retira la oferta. Para corregir equipos ya actualizados, generar una compilación superior con la funcionalidad estable, firma compatible y datos conservados. Documentar restoreOf. No borrar filas, desinstalar ni restablecer el dispositivo como procedimiento normal.
6. Detener el despliegue ante discrepancia de firma, pérdida de listas, cambio de MAC o respuestas inconsistentes entre instancias. Preservar historial, claves y datos siguiendo las fases 6 y 7.

## 5. Pruebas de aceptación pendientes

| ID | Caso | Resultado requerido |
|---|---|---|
| 01 | Base nueva con 91–93 empaquetadas | Activa 91 y muestra 92 y 93 disponibles para publicar. |
| 02 | Reiniciar con 93 publicada | Sigue activa 93, sin duplicados. |
| 03 | Compilación ausente o corrupta | Se detiene el despliegue antes de afectar al servicio activo. |
| 04 | Dos administradores con revisión antigua | Se conserva el cambio válido y se informa el conflicto. |
| 05 | HEAD y GET del panel | 200 directo, cabeceras coherentes y bytes idénticos a la publicación. |
| 06 | Alias de Pair y dominio configurable | El enlace corto termina en la activa y la APK consulta directamente el panel. |
| 07 | DNS sin respuesta, HTML o cabeceras ausentes | No se informa falsamente que el equipo está actualizado. |
| 08 | Primera instalación con Downloader | Se instala la activa y se genera una sola identidad. |
| 09 | 91 a 93 en Fire TV | Actualización sin desinstalar. Comparar MAC, dos listas, selección y favoritos. |
| 10 | 92 a 93 en Android TV | Verificar aviso automático, consulta manual y conservación de datos. |
| 11 | 93 a 93 con nuevas notas | Sin descarga repetida. |
| 12 | Aviso opcional aplazado | Permite seguir usando la aplicación y consultar manualmente. |
| 13 | Obligatoria con permiso denegado o cancelación | Resultado explícito y recuperación sin bucle ni borrado. |
| 14 | Publicación entre consulta y descarga | No instala un código distinto del ofrecido sin nueva validación. |
| 15 | Paquete, firma o tamaño inválidos | Se rechaza el candidato y sigue funcionando la instalada. |
| 16 | Interrupción y almacenamiento insuficiente | Reintento controlado sin afectar datos del equipo. |
| 17 | Primera comprobación tras actualizar | Se retira el instalador privado válido ya aplicado y se preservan archivos externos. |
| 18 | Restauración con código superior | Se conserva identidad, historial y compatibilidad de descarga. |

Priorizar 05, 09, 10, 13 y 18. Registrar modelo, sistema, versión inicial y final, tiempos y resultado sin credenciales ni identificadores completos. Para [fase 9](README.md), comprobar foco, Atrás y retorno desde el instalador con el mando.
