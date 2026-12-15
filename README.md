# CORE NEGRO

Ve y graba directos de TikTok en tu PC con Windows, con muy poco retraso (~0.4 s).
No necesitas navegador ni cuenta de TikTok.

Incluye además un **overlay de fondo negro para OBS**.

> ❤️ Si te sirve, apóyame con el botón **Sponsor** de arriba. Así puedo seguir mejorándolo.

---

## Instalación (una sola vez)

1. Arriba en esta página, pulsa **Code → Download ZIP**.
2. Descomprime el ZIP en una carpeta (por ejemplo `Documentos\CORE NEGRO`).
3. Haz doble clic en **`instalar.bat`**. Instala dos programas gratis: **mpv** (reproductor) y **yt-dlp** (saca la señal del directo).

Necesitas Windows 10 u 11 (ya traen `winget`).

## Cómo se usa

1. Doble clic en **`CORE NEGRO.vbs`**.
2. Escribe el usuario de TikTok **sin @** (o pega el enlace del directo).
3. Se abre el directo en una ventana sin bordes, siempre encima.

### Teclas

| Tecla | Qué hace |
|-------|----------|
| **G** | Empezar / parar grabación |
| **L** | Volver al en vivo (si te atrasaste) |
| **R** | Ver el retraso y la velocidad |
| **Q** | Cerrar |

Mientras grabas verás **● REC** arriba a la derecha.
Las grabaciones se guardan en `Videos\TikTok Directos\` como `.mkv`.

### Qué hace solo

- Se mantiene pegado al en vivo acelerando un poquito el video si se atrasa.
- Si se corta la señal, reconecta solo (hasta 5 intentos).
- Si estaba grabando y reconecta, sigue grabando en un archivo nuevo.
- Actualiza yt-dlp una vez al día en segundo plano.

## Overlay de fondo negro para OBS

1. En OBS agrega una fuente **Navegador** con esta URL (cambia `MICANAL` por un nombre único tuyo):
   ```
   https://arceusx222.github.io/core-negro/?t=MICANAL
   ```
2. Para mandar la pantalla a negro, envía un mensaje a `https://ntfy.sh/MICANAL` (desde la app **ntfy** del teléfono o el navegador).
   - Mensaje vacío o cualquier texto → negro por 0.7 s.
   - Un número (ej. `1500`) → negro esa cantidad de milisegundos.

> La URL de arriba funciona si GitHub Pages está activado en el repo. También puedes abrir `index.html` como archivo local en OBS.

## Problemas comunes

| Mensaje | Solución |
|---------|----------|
| "NO está en vivo" | Revisa que sea el @ exacto y que el directo siga activo. |
| "No existe la cuenta" | Revisa cómo se escribe el usuario. |
| "Pide iniciar sesión / mayores de edad" | Ese directo no se puede ver sin cuenta. |
| "Falta mpv o yt-dlp" | Vuelve a ejecutar `instalar.bat`. |

## Licencia

MIT — úsalo, modifícalo y compártelo libremente.

Hecho por [@arceusX222](https://github.com/arceusX222) · TikTok [@arceudirecto](https://www.tiktok.com/@arceudirecto)
