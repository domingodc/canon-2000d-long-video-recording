# Canon EOS 2000D: grabar vídeos de más de 12 y 30 minutos

**[Read in English](README.md)**

Versión experimental de Magic Lantern para la **Canon EOS 2000D (también llamada Rebel T7, Kiss X90 o 1500D), solo con firmware 1.2.1**. Permite que la cámara siga grabando **un único vídeo seguido** más allá de los dos límites de Canon:

- el límite de 4 GB por archivo, que corta el vídeo Full HD a los 11 o 12 minutos
- el límite de 29 minutos y 59 segundos

No reescribe el firmware de Canon. El programa se carga desde la tarjeta SD cada vez que enciendes la cámara, y se puede deshacer (mira [Desinstalar](#desinstalar)).

> [!WARNING]
> **Esto puede estropear la cámara. No hay garantía y lo usas bajo tu responsabilidad.**
> Se ha probado en una sola cámara. No lo uses con el firmware 1.3.0 ni con ninguna versión que no sea la 1.2.1. No grabes con esto nada que no puedas repetir hasta haberlo probado en tu cámara.

## Qué se ha probado

| Prueba, Full HD a 25 fps | Resultado |
|---|---|
| Un archivo de 43 min 39 s, 14,9 GB (versión anterior, v3) | Funciona. Se paró a mano, y todos los fotogramas se leen tras la reparación |
| Un archivo de 21 minutos (v4.1) | Funciona. La propia cámara reparó el archivo, sin errores de lectura |
| Un archivo de 2 h 42 min, 55,6 GB (v4.1) | Funciona. La propia cámara reparó el archivo en menos de 5 segundos. Solo se han comprobado la cabecera y el índice, no todos los fotogramas |
| Una grabación corta (v4.3) | Funciona. El código de grabación es el mismo que en la v4.1 |
| 8 horas | **Sin probar en una cámara**, solo simulado en el ordenador |
| Otras velocidades de fotogramas y otras tarjetas | Sin probar |

En la grabación de 2 h 42 min, la temperatura que muestra Magic Lantern pasó de 13 °C a 43 °C en la primera hora y después casi no subió, con un máximo de 45 °C. En un sitio más cálido se calentará más.

## Qué necesitas

- Una Canon 2000D con firmware **1.2.1** (menú → *Versión firmware*).
  - Si tienes una versión anterior, actualiza a la 1.2.1 con [el archivo oficial de Canon](https://asia.canon/en/support/0400932902).
  - Si tienes la 1.3.0, no sigas. Esta versión no funcionará, y no debes intentar volver a la 1.2.1.
- Una tarjeta SD en formato **exFAT**. Con FAT32 la cámara sigue parando a los 4 GB. Probado con una tarjeta de 256 GB.
- Un cable USB y un ordenador con [MLinstall](https://github.com/petabyt/mlinstall).
- Para más de unos 90 minutos, un adaptador de corriente para la cámara (tipo DR-E10).

El vídeo Full HD ocupa unos 20 GB por hora.

## Instalar

1. **Copia todo lo que quieras conservar de la tarjeta SD.** El paso siguiente la borra.
2. Formatea la tarjeta en el ordenador como **exFAT**, con el nombre `EOS_DIGITAL`.
3. En MLinstall, pestaña **Card**: en *Card Boot Flags*, pulsa **Enable**.
4. Saca la tarjeta del ordenador. Conecta la cámara por USB **sin la tarjeta**, enciéndela y, en la pestaña **USB**, pulsa **Enable Custom Boot**. Esto cambia un ajuste interno de la cámara.
5. Descarga una de las dos versiones:
   - [v4.3](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/canon-2000d-long-video-v4.3.zip) (recomendada): avisos en español o en inglés, y un logo en la pantalla que puedes cambiar o quitar. Solo se ha probado con una grabación corta.
   - [v4.1](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/canon-2000d-long-video-v4.1.zip): la versión de la prueba más larga. Avisos solo en español y sin logo.

   Descomprímela en la raíz de la tarjeta, de forma que `autoexec.bin` y la carpeta `ML` queden a la vista al abrirla.
6. Expulsa la tarjeta con seguridad, ponla en la cámara y enciéndela.

En modo vídeo debe aparecer un momento `Grabacion larga: 8 h`.

Si la cámara se queda bloqueada, quita la batería. Sin la tarjeta, arranca como una Canon normal.

En la cámara de prueba, el paso 3 se hizo con un programa propio. MLinstall indica que admite exFAT, pero no hemos probado ese paso con él.

> Formatear la tarjeta en la cámara puede borrar Magic Lantern. Si ocurre, repite los pasos 3, 5 y 6.

## Usar

1. Graba como siempre. El tiempo grabado sale en rojo en la parte de arriba de la pantalla.
2. Pulsa el botón de grabar para parar.
3. **Espera a que salga `Video arreglado. Ya puedes apagar`** antes de apagar. Los archivos de más de 4 GB necesitan que se repare su índice, y la cámara lo hace en ese momento.

Empieza con una prueba de 1 minuto, luego una de 20 y después una más larga. Quédate cerca de la cámara: nosotros paramos si llega a 55 °C o si sale el aviso de temperatura de Canon. Esos 55 °C son un margen prudente nuestro, no un dato de Canon.

El tiempo máximo depende de los fotogramas por segundo: 8 h a 24 o 25 fps, 6 h a 30, 4 h a 50 y 3 h a 60. La tarjeta puede llenarse antes.

Si sale `Grabacion larga: ERROR`, no se han podido cambiar los límites de Canon: no cuentes con la grabación larga.

### Cambiar el idioma de los avisos

En la **v4.3**, los avisos de este proyecto pueden salir en español o en inglés. Vienen en español. Para cambiarlos:

1. En modo vídeo, pulsa el botón de la papelera para abrir el menú de Magic Lantern.
2. Entra en *Movie* → *Movie Tweaks* → **Idioma / Language**.
3. Elige **Espanol** o **English**.

También cambia los títulos del historial de temperatura. No cambia los menús de Canon ni el resto de Magic Lantern, que está en inglés. En inglés, el aviso para poder apagar es `Video fixed. You can turn off now`.

### El logo de la pantalla

La v4.3 muestra un logo pequeño abajo a la derecha en la pantalla de vídeo. Su punto es blanco cuando no se graba y parpadea en rojo mientras se graba. **No sale en el vídeo.**

![Pantalla simulada con el logo abajo a la derecha](logo/screen-preview.png)

*Imagen simulada, no es una foto de la cámara.*

- **Quitarlo**: en el menú de Magic Lantern, apaga *Overlay* → *Logo*, o borra `ML/data/LOGO.BMP` de la tarjeta.
- **Poner el tuyo**: cambia `ML/data/LOGO.BMP` por otro. Tiene que ser un BMP de 8 bits sin comprimir, de 230 × 54 píxeles como máximo y con los colores de la cámara. Si tienes Python con Pillow, estos programas de la carpeta [logo](logo/) lo crean:
  - `python3 logo.py imagen.png LOGO.BMP`: un logo sin el punto.
  - `python3 logo-dot.py idle.png recording.png LOGO.BMP`: un logo con el punto, a partir de dos imágenes (parada y grabando).

### Opciones

Pulsa el botón de la papelera para abrir el menú de Magic Lantern y entra en *Movie* → *Movie Tweaks*:

- **Long recording**: horas máximas, o apagado.
- **Auto-fix long videos**: reparar al terminar de grabar.
- **Fix long videos**: reparar todos los vídeos de más de 4 GB de la carpeta actual.
- **Temperature log**: guarda junto a cada vídeo un archivo `.CSV` con la hora, la temperatura y la memoria usada.
- **Idioma / Language** (v4.3): idioma de los avisos.

## Si un vídeo largo no se reproduce

Pasa si la cámara se apagó antes de la reparación. Copia el vídeo al ordenador y después:

- **Windows**: abre la carpeta `tools` del zip y haz doble clic en `FIX-VIDEO.cmd`.
- **macOS o Linux**: `python3 tools/fix-long-video.py ENTRADA.MOV SALIDA.MOV`

Los dos leen el original y crean una copia nueva, así que hace falta espacio libre para ella.

## Desinstalar

1. Conecta la cámara por USB sin la tarjeta y pulsa **Disable Custom Boot** en MLinstall.
2. Formatea la tarjeta.

## Cómo funciona

Todo se cambia en la memoria RAM con la cámara encendida. Para el firmware 1.2.1 de Canon, el parche:

- sube el límite de tamaño de archivo, de 64 bits, solo si la tarjeta es exFAT
- cambia la constante de 29:59
- amplía el índice de fotogramas, que Canon calcula para 30 minutos, y lo compacta para que quede memoria suficiente para el vídeo
- al terminar, escribe un índice corregido con posiciones de 64 bits, porque Canon las guarda en 32

El código principal está en `src/movtweaks.c`, `src/movfix.c` y `src/movfix-core.h`, dentro del [parche](patches/).

## Compilar

Código fuente completo: [v4.3](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/magiclantern-2000D-long-video-v4.3-source.tar.xz), [v4.1](https://github.com/domingodc/canon-2000d-long-video-recording/raw/main/download/magiclantern-2000D-long-video-v4.1-source.tar.xz). La versión 4.2 también está en la carpeta [download](download/); nunca se probó en una cámara.

`./build.sh` descarga Magic Lantern en la versión exacta, aplica el parche de la v4.3 y lo compila. El logo no va incluido en la compilación: copia `logo/LOGO.BMP` en `ML/data/`. Para la v4.1, usa `./build.sh 4.1`. Con `arm-none-eabi-gcc` 13.2.1, el `autoexec.bin` resultante es igual al publicado salvo la fecha de compilación y la suma de comprobación.

## Créditos y licencia

Basado en [Magic Lantern](https://www.magiclantern.fm/) ([magiclantern_simplified](https://github.com/reticulatedpines/magiclantern_simplified)) y en la [adaptación a la 2000D de Theo Koffeman](https://github.com/TheoKoffem/canon-2000d-magiclantern). Más detalles en [CREDITS.md](CREDITS.md).

Licencia: [GNU GPL versión 2](LICENSE). La mayor parte del código de grabación larga y esta documentación se han escrito con IA (Claude).

Es un proyecto no oficial, sin relación con Canon ni con el equipo de Magic Lantern, y sin su respaldo. No les envíes a ellos los problemas de esta versión. No incluye firmware de Canon; por favor, no lo subas aquí.
