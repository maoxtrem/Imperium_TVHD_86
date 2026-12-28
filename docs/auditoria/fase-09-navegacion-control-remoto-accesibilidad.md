# Fase 9 · Navegación, control remoto y accesibilidad de la APK

27 de diciembre de 2026 · [Base 53d2fa4](https://github.com/maoxtrem/Imperium_TVHD_86/tree/53d2fa4d473d3fecfa8f8bba874af891e4b6f68c) · [Índice](README.md)

**Prioridad para el piloto.** Probar que una pulsación produzca una sola acción, que se pueda elegir una pista con el mando y que Atrás devuelva el foco al contenido de origen. La APK combina pantallas Android, HTML local y dos barras de reproducción con reglas distintas. El Web Player queda excluido.

## Evidencia y límites

Se abrió en lectura la copia de Imperium_TVHD_0.0.3.apk (93) identificada en [fase 8](fase-08-versiones-distribucion-apk.md). Al comparar línea por línea assets/home.html y assets/tv.html con sus equivalentes de la rama, solo se observó un salto de línea adicional al final de cada fuente del repositorio. La revisión nativa se basa en los archivos Smali de la rama. No se cotejó el DEX con esos archivos.

Se ejecutaron fragmentos de los manejadores de teclado del HTML empaquetado con foco, geometría y eventos simulados. No se midieron tiempos reales, contraste renderizado, comportamiento del teclado del sistema ni anuncios de lector de pantalla. No se instaló la APK ni se accedió a proveedores.

## 1. Mapa de navegación actual

| Pantalla | Quién procesa la entrada | Conducta que debe preservarse |
|---|---|---|
| Acceso y listas | [apk.smali](../../android/smali/classes/com/ibopro/ultra/apk.smali#L464-L621) distingue EditText y solicita mostrar el teclado. | Poder iniciar sesión con mando o QR. Al cerrar el teclado, conservar el campo y su contenido. |
| Inicio | [home.html](../../android/assets/home.html#L501-L523) calcula destinos por posición y suma superficies seleccionables a los botones. | Conservar las acciones de cada tema y distinguir el foco de una selección anterior. |
| Categorías, canales y búsqueda | [tv.html](../../android/assets/tv.html#L1438-L1489) combina rutas explícitas y distancia geométrica. | Derecha entra en resultados. Izquierda retorna a categorías desde un canal. En búsqueda con texto, las flechas horizontales editan el campo. |
| Directo | [MainActivity](../../android/smali/classes5/com/ibopro/ultra/MainActivity.smali#L511-L568) intercepta OK en modos nativos 1 y 2. [remotePlaybackOK](../../android/assets/tv.html#L1270-L1279) evalúa foco y reproducción. | Segundo OK sobre el canal activo amplía. Con otro botón enfocado se respeta su acción. |
| Películas y series | [navigateDetail](../../android/assets/tv.html#L1097-L1135) controla ficha, reparto, temporadas y capítulos. | Derecha desde temporada abre sus episodios. Izquierda devuelve el foco al selector. Volver a la ficha debe conservar el contexto. |
| Vídeo nativo | [RemoteBar](../../android/smali/classes5/com/ibopro/ultra/RemoteBar.smali#L16-L165) recorre controles hermanos. [PlayerOptions](../../android/smali/classes5/com/ibopro/ultra/PlayerOptions.smali#L82-L222) agrega Parar, Audio y Subtítulos. | Acceder a los controles con el mando aunque cambie el diseño de Android. |
| Vídeo HTML local de la APK | [Control de teclas](../../android/assets/tv.html#L1399-L1425) y [barra](../../android/assets/tv.html#L1976-L2059). | Conservar los saltos de diez segundos y los botones de cambio rápido de pista. |
| Actualización | [Diálogo e instalador](../../android/updater/Updates.smali#L275-L378). | Mantener una salida identificable al cancelar o regresar desde el sistema. |

### Qué hace Atrás

[Android](../../android/smali/classes5/com/ibopro/ultra/MainActivity.smali#L583-L614) trata el modo nativo 2 por separado. En la ruta delegada, [backTV](../../android/assets/tv.html#L1297-L1358) decide según el estado. Estos son recorridos distintos, no una secuencia universal.

- En vídeo HTML con ajustes abiertos, cierra el menú y devuelve el foco al engranaje cuando lo encuentra.
- En directo a pantalla completa, reduce a vista previa y recupera el canal activo. Otro Atrás con reproducción en curso detiene la señal. Si queda búsqueda, una pulsación posterior limpia el filtro antes de salir.
- En vídeo bajo demanda, al salir de pantalla completa intenta recuperar el elemento guardado. En capítulos vuelve a la ficha. Si la ficha está desplazada, primero vuelve arriba y después se cierra.
- La reproducción desde una portada de Inicio y los eventos deportivos tienen rutas propias. Comprobarlas por separado para evitar saltos al Inicio o una salida doble.

## 2. Resultados aislados reproducibles

| Prueba | Preparación y entrada | Resultado observado |
|---|---|---|
| S1 | Manejador de Inicio, mismo elemento con onclick. Enviar Enter normal y repetido. | Dos invocaciones. Si el dispositivo entrega ambos eventos y el foco permanece, puede duplicar una acción. |
| S2 | Inicio sintético con un botón a la izquierda y una superficie activa a la derecha. Restablecer el foco inicial antes de cada flecha. | Las cuatro direcciones llevaron a la superficie derecha. Cuando falta candidato, la regla alternativa cambia de grupo independientemente de la dirección. No se probó cada tema. |
| S3 | Rama htmlVideo con ocho botones. Desde el último, ensayar Derecha, Abajo y Arriba por separado. | Se pidió foco al primer botón, al segundo y al vídeo respectivamente. El recorrido circular funciona en este modelo. |
| S4 | Misma rama con un SELECT activo. Enviar Arriba y Abajo por separado. | El manejador interceptó las flechas y pidió foco al vídeo y al segundo botón. Falta comprobar si el selector nativo abierto consume la tecla antes de que llegue al documento. |

Para repetir, usar los fragmentos de Inicio 501–523 y TV 1374–1425 con objetos que registren focus y click, sin reproducir señales. En S3 y S4 mantener gameBox y overlay inactivos. Las pruebas validan decisiones del manejador, no la entrega de teclas de Fire OS.

## 3. Hallazgos y decisiones propuestas

| ID | Prioridad | Evidencia, riesgo y propuesta |
|---|---|---|
| F9-01 | Alta | S1 y [RemoteBar](../../android/smali/classes5/com/ibopro/ultra/RemoteBar.smali#L30-L62) muestran rutas que no filtran repetición de OK. Android también maneja confirmación al soltar en otros estados. Elegir un único responsable por pantalla y permitir repetición solo en desplazamientos previstos. |
| F9-02 | Alta | S4. El engranaje alterna visibilidad sin enfocar explícitamente el primer selector. La lista de navegación incluye botones y excluye el deslizador y los selectores. Al abrir, transferir foco al primer control habilitado, respetar sus teclas, ofrecer salida y devolver foco al origen. Mantener los botones de cambio rápido. |
| F9-03 | Alta | [PlayerOptions](../../android/smali/classes5/com/ibopro/ultra/PlayerOptions.smali#L82-L120) busca el control del sistema pause y sus contenedores. RemoteBar depende de la etiqueta imperium-playback-settings. Si cambia la jerarquía, comprobar si faltan acciones o solo cambia la navegación. Definir una alternativa independiente del diseño interno del sistema. |
| F9-04 | Alta | [focus](../../android/assets/tv.html#L270-L275) solo actúa si recibe un elemento. Una temporada sin botones, un resultado vacío o una referencia reemplazada al recargar pueden dejar al usuario sin destino útil. Restaurar por ID estable y ofrecer Reintentar, Volver o categoría como alternativa. |
| F9-05 | Media | S2. El cambio automático entre grupos puede contradecir la dirección pulsada. Definir vecinos explícitos por tema para los bordes y excluir controles ocultos o deshabilitados. Verificar que ninguna sección quede aislada. |
| F9-06 | Media | [La barra HTML](../../android/assets/tv.html#L2002-L2008) puede ocultarse tras cinco segundos y [RemoteBar](../../android/smali/classes5/com/ibopro/ultra/RemoteBar.smali#L144-L153) pide seis segundos al desplazarse. Evitar que un control invisible conserve una acción peligrosa. Definir si la primera tecla revela o ejecuta y probarlo con Parar. |
| F9-07 | Media | [La búsqueda](../../android/assets/tv.html#L202-L207) usa placeholder. El indicador de carga tiene role=status y el aviso general carece de esa declaración en el marcado. Añadir nombre persistente y comunicar errores sin desplazar el foco. Verificar con lector antes de concluir que un anuncio falta. |
| F9-08 | Media | [Los botones de pista](../../android/assets/tv.html#L1990-L2002) acortan la opción visible a 12 caracteres. Mantener nombre completo, idioma y estado seleccionado en la descripción accesible. Diferenciar pista única, pistas aún no cargadas y formato sin selección. |

## 4. Contrato de navegación para la futura refactorización

1. Registrar por pantalla la acción que la abrió, sección, categoría, ID del contenido, temporada, episodio y desplazamiento. Separar foco actual, selección persistente y contenido en reproducción. No guardar contraseñas, URLs de proveedor ni búsquedas sensibles en trazas.
2. Procesar cada tecla en la capa activa. Dar prioridad al diálogo, teclado o selector abierto. Evitar que una tecla consumida se vuelva a ejecutar en la pantalla inferior.
3. Al cerrar una capa, recuperar el iniciador si sigue visible y habilitado. Si desapareció, escoger el elemento válido más próximo y después un destino fijo. Una respuesta de red tardía no debe deshacer un movimiento posterior del usuario.
4. Exigir foco visible con forma o contorno además del color. Revisar temas claros y oscuros, texto ampliado, títulos largos, subtítulos y avisos. Cada control debe comunicar nombre, función y estado. La contraseña permanece enmascarada por defecto.
5. Conservar la configuración de dispositivo automática y manual. Ensayar mando, teclado y tacto sin convertir el modo TV en requisito para iniciar sesión.

## 5. Matriz de aceptación pendiente

Usar Fire TV Stick y Android TV con mando, lector de pantalla disponible y medios de prueba autorizados. Repetir las rutas de reproducción en ambos motores cuando sean compatibles. Documentar por separado las funciones que el medio no ofrece.

| ID | Recorrido | Criterio de aceptación |
|---|---|---|
| 01 | Instalación limpia y acceso manual | Ambos campos reciben foco, OK abre el teclado y Atrás lo cierra sin salir del acceso. |
| 02 | Ojo de contraseña y lectura asistida | Se anuncia mostrar u ocultar sin leer el secreto enmascarado. |
| 03 | QR completado, expirado y cancelado | Éxito abre la TV una vez. Error permite reintentar o volver al acceso manual. |
| 04 | Inicio en cada tema disponible | Todas las acciones son alcanzables y el foco se distingue de la selección. |
| 05 | Mantener OK y luego mantener una flecha | Una activación y desplazamiento repetible sin abrir dos pantallas. |
| 06 | Categoría, canal, vista previa, segundo OK y Atrás | Misma categoría y canal enfocado, sin salto a Inicio. |
| 07 | Cambiar canal durante una carga lenta | La respuesta anterior no roba el foco ni cambia la selección. |
| 08 | Buscar, editar, vaciar y volver | El cursor funciona y hay salida con cero resultados. |
| 09 | Cuadrícula con última fila incompleta y paginación | Ninguna portada queda inaccesible. Volver conserva posición. |
| 10 | Serie con varias temporadas, capítulo y Atrás | Se recuperan episodio, temporada y ficha en orden. |
| 11 | Temporada vacía o petición fallida | Mensaje identificable y acción alcanzable para volver o reintentar. |
| 12 | Barra nativa y botones físicos multimedia | Probar pausa, continuar, retroceder, avanzar y parar. Una acción por pulsación. |
| 13 | Barra HTML local y posición | Se llega a todas las acciones disponibles y se puede salir del control de posición. |
| 14 | Dos audios y subtítulos activables | Elegir pista con flechas y OK, comprobar el cambio real, apagar subtítulos y volver al iniciador. |
| 15 | Medio sin pistas alternativas | Estado comprensible y salida sin bloqueo. |
| 16 | Dejar ocultar la barra con Parar seleccionado | Recuperar controles sin detener accidentalmente el vídeo. |
| 17 | Cambiar lista y regresar de ajustes | Se conserva el contexto de la cuenta correcta y hay foco visible. |
| 18 | Actualización opcional y retorno del instalador | Cancelar o denegar permiso recupera un control útil sin perder datos. |
| 19 | Lectura asistida en español e inglés | Se anuncian nombres, estados, carga y errores sin duplicados ni secretos. |
| 20 | 720p, 1080p, texto ampliado y temas extremos | Sin recortes de acciones esenciales ni solapamiento con subtítulos. Medir contraste sobre fondos reales. |

**Entrada a la fase 10.** Priorizar 01, 05, 06, 10, 12, 14 y 16. Registrar equipo, sistema, versión, tema, motor, tecla, foco anterior y posterior, acción y resultado. Separar aprobado, fallido, bloqueado y no aplicable. Considerar bloqueante cualquier pantalla sin salida por mando, pérdida del acceso manual o acción destructiva involuntaria. No modificar producción durante estas pruebas.
