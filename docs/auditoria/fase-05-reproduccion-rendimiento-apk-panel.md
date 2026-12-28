# Fase 5 · Reproducción y rendimiento de la APK y el panel

[Índice](README.md) · [Fase 4 · Catálogo](fase-04-catalogo-categorias-peliculas-series.md)

27 de diciembre de 2026 · [Corte ba76dfd](https://github.com/maoxtrem/Imperium_TVHD_86/tree/ba76dfda88322a8708248221a7e7f3bdc95329c6) · Rama `auth-unificada-86` · Referencia 0.0.3 (93).

**Alcance.** Desde la selección de un canal, película o episodio hasta el primer cuadro, el manejo del control remoto, la recuperación de errores y el regreso al catálogo. Incluye los ajustes que el panel entrega a la APK. Revisión de fuentes y simulaciones de JavaScript en memoria. No se instaló la APK, no se reprodujo contenido ni se consultaron el VPS o proveedores.

**Pendiente externo.** El bloqueo de la IP del VPS por el proveedor sigue sin resolverse según el diagnóstico previo del Web Player. Se investiga por separado. Quedan fuera de esta fase el reproductor del sitio, su relay y cualquier cambio de red. La opción «2 · Web» mencionada aquí ejecuta video HTML dentro de la APK. Las pruebas de ese motor interno no dicen nada sobre el servicio del sitio.

## 1. Resumen para decidir la refactorización

La primera prioridad es identificar qué intento de reproducción sigue activo. Si el usuario cambia de canal durante la carga, un error del canal anterior no debe detener el nuevo. La segunda es limitar la espera acumulada. Tres motores con temporizadores independientes pueden consumir 48 segundos por dirección si ninguno llega a iniciar. La tercera es garantizar que el control remoto conserve las mismas acciones y el foco al cambiar de motor.

El panel envía la lista, su configuración asociada y el tema. En las rutas revisadas no recibe confirmación del primer cuadro ni de las pistas seleccionadas. **Cuenta autenticada, lista entregada y video reproduciéndose son tres resultados distintos.**

## 2. Recorrido actual

| Entrada | Comportamiento observado | Evidencia |
|---|---|---|
| TV en vivo | El primer OK inicia video integrado. Una segunda selección del canal activo solicita pantalla completa. Para entradas con alternativa se elige HLS o TS según preferencia y se permite un cambio tras un error. | [Selección](../../android/assets/tv.html#L776-L811), [error y retorno](../../android/assets/tv.html#L1261-L1349) |
| Canal desde agenda | Abre directamente en pantalla completa. Tiene su propio recorrido de vuelta a la agenda. | [Agenda](../../android/assets/tv.html#L1644-L1654), [Atrás](../../android/assets/tv.html#L1306-L1319) |
| Película o capítulo | Combina candidatos, registra el título en Recientes y abre el motor preferido. La preferencia externa delega la apertura fuera de la secuencia interna. | [Entrada de video bajo demanda](../../android/assets/tv.html#L992-L1008) |
| Android | VideoView recibe comandos del puente. El evento de imagen del reproductor preparado llega a movieFrame. El controlador añade Parar, Audio y Subtítulos. | [MainActivity](../../android/smali/classes5/com/ibopro/ultra/MainActivity.smali#L739-L769), [PlayerOptions](../../android/smali/classes5/com/ibopro/ultra/PlayerOptions.smali#L553-L600) |
| Recuperación ExoPlayer | El comando 30 inicia otro reproductor con controles propios. El código consulta el estado 3 para quitar la espera y usa el 4 al finalizar. El estado de preparación no demuestra por sí solo que el usuario haya visto imagen. | [Recovery](../../android/smali/classes5/com/ibopro/ultra/Recovery.smali#L79-L224), [eventos de la APK](../../android/assets/tv.html#L1862-L1873) |
| Video HTML interno | Usa un elemento video con barra, saltos de 10 segundos, selector de pistas y evento playing. Si el inicio automático es rechazado por NotAllowedError se ofrece interacción manual. | [Barra](../../android/assets/tv.html#L1916-L2027), [pistas y apertura](../../android/assets/tv.html#L2028-L2117) |
| Aplicación externa | El usuario puede elegir otra aplicación, VLC o MX Player. Si no abre, aparece una advertencia. La entrega a otra aplicación no confirma reproducción ni progreso. | [Apertura externa](../../android/smali/classes5/com/ibopro/ultra/MainActivity.smali#L1095-L1119), [aviso de fallo](../../android/assets/tv.html#L2111-L2117) |

### Controles y regreso

- [RemoteBar](../../android/smali/classes5/com/ibopro/ultra/RemoteBar.smali#L16-L161) busca controles visibles, habilitados y pulsables dentro del contenedor del botón de ajustes. Si cambia la jerarquía nativa, hay que comprobar que se alcancen todos los botones.
- [PlayerOptions](../../android/smali/classes5/com/ibopro/ultra/PlayerOptions.smali#L334-L547) delega Parar en el manejo de Atrás y consulta pistas disponibles. El [manejo nativo de Atrás](../../android/smali/classes5/com/ibopro/ultra/MainActivity.smali#L583-L615) distingue el modo expandido de otras vistas. Validar por separado Parar y Atrás.
- En video HTML, [las flechas recorren botones](../../android/assets/tv.html#L1374-L1426). La barra de posición es un control de rango y no figura en esa colección. Confirmar si es operable desde el mando además de los saltos. Verificar también la navegación vertical dentro de cada selector.
- Al salir a segundo plano, [MainActivity](../../android/smali/classes5/com/ibopro/ultra/MainActivity.smali#L850-L925) pausa VideoView y puede liberar ExoPlayer notificando el mismo código que al terminar. [La demo](../../android/assets/tv.html#L2313-L2326) cancela lecturas y vuelve a cargar al regresar. Probar las diferencias antes de prometer reanudación.

## 3. Qué controla el panel

| Dato | Autoridad actual observada | Contrato propuesto |
|---|---|---|
| Cuenta, autorización, lista, demo y origen | Panel y Pair según la [fase 3](fase-03-usuarios-listas-vencimientos.md). | La APK valida la vigencia del vínculo antes de abrir una fuente. Si cambia el origen, revalidar según la fase 3. |
| Tema | [settingsForTV](../../source/worker.mjs#L33-L45) incluye tvTheme. [Pair](../../pair/pair-worker.mjs#L65) lo devuelve y [la APK](../../android/assets/tv.html#L230-L236) aplica la paleta. | Verificar que un cambio visual conserve las preferencias de reproducción. |
| Formato en vivo, motor de películas y series, aplicación externa | [Ajustes de la APK](../../android/assets/tv.html#L2274-L2282) y [preferencias locales](../../android/assets/tv.html#L1777-L1806). No aparecen como parámetros de settingsForTV. | Mantener la elección del dispositivo. Si se añade un valor recomendado desde el panel, definir su prioridad sin sobrescribir la selección manual. |
| Audio, subtítulos y encuadre | Dependen del motor y de las pistas expuestas. El ajuste noSub y el encuadre fill se aplican al video HTML interno. | Mostrar solo capacidades disponibles. Separar preferencia de idioma de pista realmente seleccionada. |
| Resultado de reproducción | En las rutas revisadas se observa acceso y entrega de lista, sin evento de primer cuadro enviado al panel. | Mantener separados último acceso, intento y reproducción confirmada. No declarar una sesión de video activa solo por abrir la APK. |

## 4. Simulaciones reproducibles sin red

Se ejecutaron en memoria [startMovie, movieFailed y sus eventos](../../android/assets/tv.html#L1838-L1902) y [playError](../../android/assets/tv.html#L1281-L1296) extraídos del corte. Se sustituyeron DOM, puente nativo, motores y temporizadores por dobles locales. A y B son cadenas ficticias. Se contó cada combinación motor y dirección, y se sumaron los plazos programados al simular agotamiento. No se esperaron segundos reales.

| Entrada | Resultado observado |
|---|---|
| Android preferido, A, todos agotan plazo | Android A → Exo A → HTML A. Tres intentos, 18 + 18 + 12 = 48 s programados. |
| HTML preferido, A, todos agotan plazo | HTML A → Exo A → Android A. Tres intentos, 12 + 18 + 18 = 48 s programados. |
| Android preferido, A, B y A repetida | Seis combinaciones distintas. La A repetida no añade intentos. 96 s programados si todos agotan el plazo. |
| Android A falla, Exo A devuelve E2004, Android B falla | La secuencia observada fue Android A → Exo A → Android B → HTML A → Exo B → HTML B. La exclusión de HTML consulta solo el último error. Al cambiar ese error se reconsidera A. |
| Canal integrado HLS con alternativa TS, dos errores | Primer error solicita TS en modo integrado. El segundo solicita detener. |
| Canal en pantalla completa TS con alternativa HLS, dos errores | Primer error solicita HLS en pantalla completa. El segundo solicita detener. |

Los 48 y 96 segundos son sumas de temporizadores del arranque. No estiman la latencia normal ni garantizan el límite total de la sesión. Los errores inmediatos acortan la secuencia. Una vez cancelado el temporizador inicial, una interrupción posterior necesita medición propia. E2004 fue un valor simulado del motor interno y no identifica por sí solo un estado HTTP concreto.

## 5. Riesgos y prioridades

| ID | Prioridad | Evidencia o riesgo | Cambio a estudiar |
|---|---|---|---|
| F5-01 | Alta | [onError](../../android/smali/classes5/com/ibopro/ultra/MainActivity.smali#L828-L849) comunica playError sin ID del intento. El temporizador JS sí compara la sesión. | Incluir un ID de sesión e intento en cada orden y respuesta. Descartar eventos tardíos de otra selección. |
| F5-02 | Alta | La espera crece por cada dirección. Cambiar de motor no restablece la paciencia del usuario. | Establecer un presupuesto global medido por sesión. Mantener Atrás y Parar disponibles incluso durante la carga. |
| F5-03 | Alta | La simulación de E2004 volvió a una fuente descartada después de fallar otra. | Registrar la causa por candidato. Distinguir rechazo confirmado, caducidad, fallo temporal y formato. No insistir con otra tecnología ante una denegación confirmada. |
| F5-04 | Alta | Los tres motores quitan el indicador por señales distintas. La disponibilidad de un motor no acredita video visible. | Separar preparación, primer cuadro, audio iniciado, pausa, espera de datos y fin. Informar cuando una métrica no sea observable. |
| F5-05 | Alta | El mando depende del contenedor o del índice de los botones. Parar comparte rutas con Atrás. | Definir acciones por función, foco visible y destino de regreso. Verificar todas con el control físico. |
| F5-06 | Alta | Cada motor expone pistas diferentes. Pueden faltar selectores, metadatos de idioma o pistas alternativas. | Mostrar el estado real de cada pista. Comprobar con material de referencia y mantener la posición al cambiar audio o subtítulos. |
| F5-07 | Alta | El paso a segundo plano puede confundirse con el fin en recuperación. Recientes se registra antes de confirmar la imagen. | Separar intento, reproducción, interrupción y finalización. Reservar el progreso por cuenta, lista y episodio. |
| F5-08 | Media | La ruta en vivo tiene una alternativa ante error, pero el temporizador de películas no cubre esa ruta. | Probar un canal que no emita imagen ni error. Definir una espera acotada y evitar dejar dos canales abiertos. |
| F5-09 | Media | El mensaje final toma el primer código E disponible o la última causa. Puede perderse el contexto del último intento. | Guardar un resumen técnico por intento y mostrar al usuario una acción pertinente sin revelar la URL. |

## 6. Esquema propuesto para la refactorización

Modelo lógico para discusión. No requiere crear tablas en esta fase.

| Objeto | Campos mínimos | Regla |
|---|---|---|
| Sesión | ID efímero, referencia interna de lista y contenido, tipo, pantalla de origen, inicio y estado | Un solo propietario de audio y video. Cambiar contenido invalida la sesión anterior. |
| Intento | Sesión, número, motor, formato, ordinal del candidato, plazos, resultado y causa | Un solo intento activo. Cancelar temporizador, lectura y reproductor antes de reemplazarlo. |
| Capacidades | Pausa, búsqueda temporal, audio seleccionable, subtítulos y control externo | Calcular al preparar cada motor. No ofrecer una acción inoperante. |
| Preferencia local | Motor inicial, formato, encuadre e idioma deseado | Distinguir elección del usuario de la alternativa usada durante un fallo. |
| Progreso | Perfil, lista, película o episodio, posición y última actualización | No compartir entre cuentas. No guardar progreso en vivo ni marcar completado al pulsar Inicio del Firestick. |

### Medición antes de optimizar

1. Usar el mismo Firestick, versión, lista autorizada y red. Separar primer arranque, reapertura y cambio de canal. Anotar el modelo y la versión de Fire OS.
2. Medir desde OK hasta la primera imagen con reloj monotónico. Separar preparación, primer audio, primer cuadro y tiempo de recuperación. Si no se observa el primer cuadro, usar una comprobación visual y etiquetarla como tal.
3. Repetir al menos 30 veces por escenario comparable. Publicar mediana y percentil 95 de los éxitos junto con fallos, cancelaciones y total de muestras. Medir también pausas por falta de datos, duración acumulada, intentos por selección y tiempo hasta recuperar el foco.
4. Comparar memoria y reproductores activos al inicio, después de 30 cambios y tras salir. Comprobar que no queda audio residual. Establecer los objetivos después de levantar la línea base.
5. Si se aprueba telemetría, limitarla a IDs efímeros, tiempos, tipo de equipo, versión, motor y códigos depurados. Excluir MAC en claro, usuario, contraseña, URL, tokens y nombres de títulos. No enviar datos en esta auditoría.

## 7. Matriz pendiente de aceptación

Preparar dos canales de prueba con HLS y TS, una película y un episodio con dos audios y subtítulos conocidos, un video sin pistas alternativas y fuentes sintéticas con demoras y errores controlados. Repetir los casos aplicables en cada motor interno. La aplicación externa se valida hasta la entrega y el regreso.

| Caso | Acción | Resultado esperado |
|---|---|---|
| R01 | Primer OK y segundo OK sobre el mismo canal | Video integrado y luego pantalla completa sin abrir una segunda conexión innecesaria. |
| R02 | Atrás desde pantalla completa y seleccionar otro canal | Regreso integrado con foco en el canal. El cambio no lleva a Inicio. |
| R03 | Alternar HLS y TS como preferencia. Fallar la primera fuente | Una alternativa pertinente, sin bucle y conservando el modo de pantalla. |
| R04 | Cambiar A → B → C y entregar tarde el error de A | C conserva imagen, audio y foco. Ni A ni B reactivan su reproductor. |
| R05 | Abrir desde agenda y regresar | Se recupera el evento de origen sin audio residual. |
| R06 | Abrir película y capítulo desde sus fichas | Comienza el elemento elegido. Al volver se conserva ficha, temporada, episodio y posición de navegación. |
| R07 | Usar solo flechas, OK y Atrás | Alcanzar todos los controles habilitados, incluida la salida de ajustes. No quedar atrapado en el engranaje. |
| R08 | Pausa, reanudación, adelanto y retroceso junto a los extremos | Posición válida sin saltos dobles. Si no hay búsqueda temporal, el control lo indica. |
| R09 | Parar durante carga, reproducción y recuperación | Cese de audio, cancelación de intentos y regreso al origen. Ningún reinicio posterior. |
| R10 | Cambiar entre dos pistas de audio | Se oye el idioma elegido y permanece la posición. Verificar por motor. |
| R11 | Activar, cambiar y desactivar subtítulos | Texto y selección coinciden. Al desactivar no queda texto del capítulo anterior. |
| R12 | Archivo sin pistas alternativas o sin duración conocida | Controles no disponibles claramente identificados. La navegación sigue operativa. |
| R13 | Inicio del Firestick, suspensión y regreso, incluida demo | No confundir interrupción con finalización. Respetar la vigencia y no duplicar audio. |
| R14 | Motor externo instalado y ausente | Entrega o aviso recuperable. Al volver se mantiene la selección. |
| R15 | Simular demora, error de formato y rechazo confirmado por separado | Medir intentos, respetar cancelación y distinguir la causa. No ciclar entre motores. |
| R16 | Cambiar tema desde el panel y reabrir la APK | Se aplica el tema sin perder la lista, preferencias locales ni acceso a controles. |
| R17 | Retirar el vínculo durante una sesión y volver a abrir el contenido | Respetar el alcance de la fase 3. No reactivar una sesión revocada desde caché. |
| R18 | Ejecutar 30 cambios y salir por completo | Registrar memoria, latencia y recursos antes y después. Ningún reproductor audible al salir. |

**Cierre de fase.** La documentación y las comprobaciones aisladas están completas. Las 18 pruebas de aceptación, las mediciones físicas y la comparación con producción siguen pendientes.

## 8. Entrega a fase 6

Revisar exclusivamente panel, Pair y APK. Para cada ajuste documentar quién lo guarda, qué revisión se envía, cuándo se recibe, cuándo se aplica y cómo se informa un error. Priorizar tema, lista activa, cambio de DNS, vencimiento y demo. Diferenciar “guardado en panel”, “recibido por Pair” y “aplicado en este equipo”. El seguimiento del Web Player permanece fuera de este trabajo hasta nueva indicación.
