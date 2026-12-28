# Fase 4 · Catálogo, categorías, películas y series

[Índice de auditoría](README.md) · [Fase 3 · Cuentas y listas](fase-03-usuarios-listas-vencimientos.md)

**Corte del 27 de diciembre de 2026** · Rama `auth-unificada-86` · [Revisión 98f82d7](https://github.com/maoxtrem/Imperium_TVHD_86/tree/98f82d7ee3abbc823f84774c1210e4bfd1cab798) · APK de referencia 0.0.3 (93).

Se revisaron los archivos fuente de la rama y se ejecutaron funciones de lectura aisladas en memoria con entradas ficticias. No se instaló la APK, no se consultó a un proveedor ni se midió el VPS. Los resultados de las funciones no certifican el comportamiento de una instalación concreta. El informe separa observaciones, riesgos y propuestas.

## 1. Resultado principal

La APK y el Web Player pueden mostrar catálogos diferentes aunque reciban la misma cuenta. La TV toma el orden de las categorías de Xtream y pide los títulos cuando el usuario abre una categoría. La web reconstruye los grupos a partir de los títulos que llegan y usa el nombre como clave. Si el primer canal recibido es de NBA PASS, ese grupo puede aparecer primero aunque EVENTOS figure antes en la respuesta de categorías.

**Cambiar el orden no recupera canales omitidos.** Para explicar una diferencia hay que comparar la misma lista y revisión, distinguir la categoría ausente de la vacía y seguir los identificadores desde el proveedor hasta la pantalla. Tampoco basta con contar filas de una página.

La diferencia más clara en series apareció al probar cuatro formas de representar un capítulo. Ambas lecturas aceptaron el formato agrupado clásico. En otras tres variantes la lectura de la APK encontró el capítulo y la del servidor web lo omitió. Los ejemplos se conservan en la sección 3.

## 2. Recorrido actual del catálogo

| Etapa | APK | Web Player |
|---|---|---|
| Selección | [Inicio](../../android/assets/home.html#L159-L164) recupera una lista activa. Si no encuentra coincidencia puede usar la primera. | [Acceso web](../../source/dist/client/reproductor/player.js#L699-L737) recorre las listas devueltas y acumula entradas de todas ellas. |
| Inicio y destacados | [Inicio de TV](../../android/assets/home.html#L256-L274) prioriza novedades, incluye el literal 2026 y examina hasta cinco categorías por sección. Se detiene al reunir 18 elementos o al terminar un grupo con al menos seis acumulados. | [Inicio web](../../source/dist/client/reproductor/player.js#L162-L172) cuenta las entradas cargadas por tipo antes de agrupar capítulos. |
| Categorías | [TV](../../android/assets/tv.html#L578-L637) pide categorías, aplica filtros y añade Favoritos y, cuando corresponde, Recientes. | [Servidor](../../source/player/catalog.mjs#L112-L156) traduce IDs a nombres y entrega filas M3U. [Cliente](../../source/dist/client/reproductor/player.js#L199-L223) crea grupos únicos por texto en orden de aparición y añade Todas. |
| Títulos y páginas | [TV](../../android/assets/tv.html#L706-L741) consulta por category_id y presenta hasta 60 resultados por página. | [Web](../../source/dist/client/reproductor/player.js#L296-L310) filtra en memoria y presenta 75 por página. |
| Respaldo M3U | [TV](../../android/assets/tv.html#L381-L447) interpreta etiquetas, rutas y títulos para clasificar. Ante un fallo de carga inicial puede pasar a M3U. Si falla una categoría ofrece abrir la lista manualmente. | [Web](../../source/dist/client/reproductor/player.js#L699-L725) solicita en serie live, movie y series por lista. Intenta M3U para las secciones que lanzaron un error. Una respuesta aceptada con cero entradas no marca la sección como fallida. |
| Películas | [Ficha TV](../../android/assets/tv.html#L1178-L1195) puede ampliar datos con get_vod_info. Conserva candidatos de reproducción según extensión y fuente directa. | [Catálogo web](../../source/player/catalog.mjs#L139-L149) privilegia direct_source aceptada o construye el enlace. [itemLink](../../source/player/catalog.mjs#L16-L24) usa mp4 si la extensión no es válida. |
| Series | [TV](../../android/assets/tv.html#L1221-L1257) intenta get_series_info hasta dos veces, salvo errores como 401/403. Si no reúne temporadas puede buscar capítulos en M3U. | [Servidor web](../../source/player/catalog.mjs#L159-L188) lee data.episodes por grupos y exige un ID numérico en row.id. [Cliente](../../source/dist/client/reproductor/player.js#L241-L286) ordena por temporada y capítulo. |

Las consultas Xtream se corresponden con get_live_categories y get_live_streams, get_vod_categories y get_vod_streams, get_series_categories y get_series. El [relay](../../source/player/relay.mjs#L216-L239) distingue la consulta de una sección de la descarga M3U. La paginación de la interfaz no limita por sí misma la descarga del proveedor.

## 3. Comprobaciones aisladas realizadas

Se extrajeron funciones y expresiones de la revisión indicada. Se usaron dobles locales para crear enlaces, traducir etiquetas y simular el sellado de medios. No se reprodujo contenido. Cada valor de la tabla representa capítulos reconocidos por el lector antes de intentar reproducción o recuperación adicional.

| Entrada JSON sintética | APK | Servidor web |
|---|---:|---:|
| `{"episodes":{"1":[{"id":2}]}}` | 1 | 1 |
| `{"episodes":[{"season":1,"id":2}]}` | 1 | 0 |
| `{"episodes":{"1":[{"episode_id":2}]}}` | 1 | 0 |
| `{"seasons":[{"season_number":2,"chapters":[{"id":2}]}]}` | 1 | 0 |

Se comparó [episodeGroups](../../android/assets/tv.html#L943-L991) con el [bucle de relayEpisodes](../../source/player/catalog.mjs#L169-L178). Un cero indica que el lector no agregó filas. No demuestra que el proveedor carezca de episodios.

| Comprobación | Resultado reproducido |
|---|---|
| Dos capítulos de Luna con S01E01 y S01E02 | [splitEpisode de TV](../../android/assets/tv.html#L377-L380) reconoció ambos. [seriesCards de web](../../source/dist/client/reproductor/player.js#L224-L239) produjo una ficha. |
| Repetición con 1x01 y 1x02, y después con T1 Cap1 y T1 Cap2 | La TV reconoció ambos pares. La web produjo dos fichas en cada caso con las entradas ya clasificadas como series. |
| `#EXTINF:-1 group-title="Drama",Lima, de noche` | La [expresión del lector M3U principal de TV](../../android/assets/tv.html#L412) dejó “de noche”. [metadata de web](../../source/dist/client/reproductor/player.js#L32-L49) conservó “Lima, de noche”. |
| `[{"category_id":1,"category_ids":[1,2]},{"category_ids":[2,2,3]}]` entregado carácter a carácter | [countReader](../../android/assets/tv.html#L484-L512) contó 1, 1 y 1 para los grupos 1, 2 y 3. Prioriza category_id cuando existe. El grupo 2 tendría dos entradas si ambos campos expresaran pertenencias acumulativas. |
| JSON incompleto `[{"category_id":7}` | countReader.finish devolvió null. Mantener esta distinción entre lectura incompleta y cero confirmado. |
| Película 15, extensión de ficha mkv, enlace previo mp4 y fuente directa ficticia | [mediaOptions](../../android/assets/tv.html#L876-L890) generó candidatos en orden mkv, mp4 previo y directo. No se verificó cuál funcionaría. |

## 4. Hallazgos para priorizar

| ID | Prioridad | Riesgo observado en la implementación | Criterio propuesto |
|---|---|---|---|
| F4-01 | Alta | La web agrupa por nombre, puede mezclar listas o categorías homónimas y no conserva grupos sin filas. | Comparar por lista, sección e ID de categoría. Mostrar una lista a la vez por defecto y ofrecer una vista combinada explícita si se necesita. |
| F4-02 | Alta | [Conteos TV](../../android/assets/tv.html#L514-L545) pueden proceder del proveedor, de una lectura global o de los elementos cargados. providerRows descarta filas cuya categoría primaria no coincide. La web proyecta solo category_id. | Normalizar pertenencias antes de contar. Mantener por separado el total anunciado, el comprobado y el filtrado. |
| F4-03 | Alta | El servidor web omite IDs no numéricos en el catálogo y acepta menos formas de episodios que la APK. Si falla la consulta de categorías, puede agrupar títulos bajo Sin categoría. | Registrar motivos de descarte. Distinguir datos ausentes, formato incompatible y respuesta parcial. No construir URL con identificadores no admitidos. |
| F4-04 | Alta | En M3U el [relay web](../../source/player/relay.mjs#L65-L73) clasifica por rutas concretas. La TV también usa extensión, nombre de grupo y patrón de episodio. Una ruta opaca puede quedar como TV en vivo. | Preservar el tipo explícito y la procedencia. Marcar ambigüedad si faltan señales fiables. Mantener las restricciones de destinos permitidos. |
| F4-05 | Alta | La carga de episodios vacía puede acabar en el mensaje de que el proveedor no incluyó capítulos aunque el lector los haya omitido. | Comunicar cuántas filas se recibieron, interpretaron y descartaron. No atribuir al proveedor un fallo de interpretación. |
| F4-06 | Alta | Cambiar lista puede mezclar preferencias de categorías homónimas. [TV](../../android/assets/tv.html#L607-L615) consulta ocultación por modo y nombre. | Asociar preferencias al perfil, lista y categoría estable. Verificar que una respuesta tardía no sustituya el catálogo nuevo. |
| F4-07 | Media | Una categoría de series M3U puede contar capítulos en Inicio web y fichas en resultados. Favoritos y Recientes también alteran el número visible de grupos en TV. | Contar series distintas, temporadas y episodios en campos separados. Separar grupos del proveedor y accesos de interfaz. |
| F4-08 | Media | Las fichas de películas y sus portadas usan datos diferentes. En web, si el primer valor de imagen es inválido, [catalogArt](../../source/player/catalog.mjs#L103-L110) puede devolver vacío sin intentar los demás. | Probar candidatos permitidos en orden, conservar la ficha sin imagen y distinguir fallo de portada de fallo de medio. |
| F4-09 | Media | La TV puede leer toda una sección para completar contadores. La web acumula secciones secuencialmente antes de mostrar Inicio. | Medir tiempo hasta la primera categoría útil, bytes y memoria antes de introducir caché o concurrencia. Priorizar la sección solicitada y cancelar trabajo obsoleto. |
| F4-10 | Media | Los destacados de Inicio son una muestra limitada y dependen de un año fijo. | Usar fechas de incorporación cuando estén disponibles. No emplear los destacados para decidir si falta una película en el catálogo. |

## 5. Modelo lógico propuesto

Continuar desde el ID estable de lista de la fase 3. Este contrato se puede aplicar en memoria. No presupone crear tablas de catálogo ni copiar todos los contenidos al VPS.

| Entidad | Identidad y datos mínimos |
|---|---|
| Revisión de catálogo | Lista, revisión, origen Xtream o M3U, sección, instante de lectura y estado. Los resultados de otra revisión no deben sobrescribir la vigente. |
| Categoría | Lista, sección, ID externo, nombre y posición original. Si falta ID, usar una clave local acotada a esa lista y documentar posibles colisiones. |
| Contenido | Lista, tipo e ID externo. Conservar título íntegro, año, imagen opcional y procedencia. Evitar que dos películas homónimas se fusionen por título. |
| Pertenencia | Relación entre categoría y contenido con posición. Una vez por categoría. El total global se calcula con identificadores distintos, sin sumar grupos solapados. |
| Serie, temporada y episodio | Serie de origen, número de temporada incluyendo especiales 0, ID de episodio, número visible y título. Mantener variantes identificables. Si solo hay texto, señalar la agrupación como inferida. |
| Referencia de reproducción | ID del contenido o episodio, origen, extensión declarada y candidatos autorizados. Resolver enlaces temporales en sesión. No emplear URL autenticadas como identidad ni registrarlas. |

**Estados por sección:** cargando, completa, vacía confirmada, parcial, acceso rechazado y error temporal. Una respuesta con filas recibidas pero ninguna interpretable debe informar formato no reconocido. Mostrar 0 solo si se confirmó la ausencia de resultados. Un filtro sin coincidencias no modifica el total del proveedor.

**Orden de referencia:** respetar el orden original de categorías cuando exista. En M3U sin orden explícito, conservar la primera aparición. Etiquetar por separado Todas, Favoritos y Recientes. Cuando dos formatos difieran, comparar por contenido antes de atribuir la diferencia al orden.

## 6. Matriz de aceptación pendiente

Ejecutar con las mismas entradas controladas en APK y web. Las pruebas aisladas de la sección 3 son evidencia parcial. No sustituyen esta matriz.

| Caso | Escenario | Resultado esperado tras la refactorización |
|---|---|---|
| C01 | EVENTOS precede a NBA PASS en categorías, pero el primer canal es NBA | Ambas vistas conservan el orden del proveedor y los mismos IDs de canales. |
| C02 | Dos categorías con el mismo nombre y distinto ID, una sin títulos | Siguen separadas. La categoría vacía se identifica según una política común. |
| C03 | Título en dos categorías y pertenencia repetida en una | Una entrada por categoría y una sola en el total global. |
| C04 | 151 canales en un grupo, sin filtros | Tres páginas en ambas interfaces. Mismos 151 IDs al recorrerlas, sin saltos ni duplicados. |
| C05 | Búsqueda, grupo oculto, Favoritos y Recientes | Se distinguen catálogo original, categorías visibles y coincidencias. Limpiar filtros restaura la vista. |
| C06 | JSON interrumpido o error de categorías con títulos válidos | Estado parcial o recuperable. No sustituir por cero ni descartar la revisión completa anterior de esa cuenta. |
| C07 | Cambiar de lista mientras se cargan conteos y portadas | Ningún dato tardío de A aparece en B, aunque compartan IDs y nombres. |
| C08 | M3U con comas en atributos y título, EXTGRP y URL opaca | Título íntegro, sin atributos ni URL visibles. Tipo justificado o marcado como ambiguo. |
| C09 | Película con portada inválida, alternativa válida y ficha incompleta | Se prueba la imagen alternativa. Se puede seleccionar la película aunque falte la ficha. |
| C10 | Dos películas homónimas y una extensión corregida por get_vod_info | Se mantienen ambas identidades y se conserva la fuente correcta para el reproductor. |
| C11 | Las cuatro estructuras de episodios de la sección 3 | Un capítulo por ejemplo en ambos clientes, sin pérdida del ID ni de la temporada. |
| C12 | S01E01, 1x01 y T1 Cap1 en listas independientes | Cada par se agrupa en una serie con dos episodios. El contador de series vale uno. |
| C13 | Especiales, temporadas 2 y 10 y capítulos desordenados | Temporada 0 conservada y orden numérico. No duplicar episodios repetidos por dos campos de la respuesta. |
| C14 | Serie sin episodios, otra con formato desconocido y otra con 403 | Mensajes distintos. El rechazo de acceso no desencadena reintentos con otro proveedor. |
| C15 | Catálogo grande y cambio rápido entre secciones | Medir percentiles de tiempo, memoria máxima y llamadas por sección. Comprobar que no se mezclan revisiones ni se pierden IDs. |
| C16 | Una misma lista con acceso normal y demo limitada | Aplicar el alcance de la fase 3. No compartir cachés ni presentar el recorte de demo como pérdida de catálogo. |

### Cómo investigar una diferencia real

1. Fijar lista, revisión, tipo de acceso, sección, filtros y orden. Si la web combina varias listas, aislar primero la que usa la TV.
2. Reunir por categoría los totales anunciados, recibidos, interpretados, omitidos y visibles. Comparar conjuntos de IDs por separado del orden y la paginación.
3. Tomar un ejemplo ausente y seguirlo desde la respuesta hasta la ficha. Para series, anotar la estructura del JSON y el campo de ID sin conservar datos privados.
4. Registrar únicamente identificadores de prueba, medidas y motivos de descarte. No adjuntar listas reales, contraseñas, tokens ni direcciones autenticadas.

## 7. Entrega a la fase 5

Primero validar identidad y pertenencias, después unificar la interpretación de series y M3U y finalmente medir rendimiento. La fase 5 comienza cuando hay un título o capítulo seleccionable y un candidato autorizado. Debe separar ausencia de enlace, rechazo HTTP, formato incompatible y error de decodificación. Revisar también inicio de reproducción, audio, subtítulos, controles, pantalla completa y retorno a la misma selección.
