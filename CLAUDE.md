# CORE NEGRO — Instrucciones para Claude Code

## Qué quiero hacer

Quiero que CORE NEGRO sea un producto público en GitHub que cualquier persona pueda descargar, instalar en su PC Windows y usar sin depender de mi computadora. Quiero que la gente pueda donarme dinero por el programa (GitHub Sponsors, PayPal, lo que sea). A futuro quiero venderlo, pero primero tiene que quedar bien como open source.

El repo es: https://github.com/arceusX222/core-negro

## Qué es CORE NEGRO

Un programa para Windows que ve y graba directos de TikTok desde la PC con baja latencia (~0.4s de retraso). No usa navegador ni cuenta de TikTok. También tiene un overlay de fondo negro para OBS.

Yo (@arceusX222) soy creador de contenido en TikTok (@arceudirecto, ~478K seguidores). Hago gaming (Free Fire) y directos. Hago los directos desde mi teléfono y la laptop graba con este programa.

## Cómo funciona (arquitectura)

El programa es una cadena de 3 archivos:

```
CORE NEGRO.vbs → motor.bat → mpv + vivo.lua
```

### `CORE NEGRO.vbs` (Lanzador — lo que el usuario hace doble clic)
- Muestra InputBox pidiendo usuario de TikTok (sin @) o enlace del directo
- Recuerda el último usuario en `ultimo_usuario.txt`
- Lanza `motor.bat` SIN ventana de consola visible (sh.Run con ventana oculta)
- Si hay error, muestra MsgBox con mensaje claro:
  - Código 2: "no está en vivo" / "cuenta no existe" / "pide login/edad"
  - Código 3: "falta mpv o yt-dlp, ejecuta instalar.bat"

### `motor.bat` (Motor — extrae el stream y lanza mpv)
- Busca mpv.exe en: Program Files\MPV Player, Program Files\mpv, AppData\Programs\mpv, PATH
- Verifica que yt-dlp esté en PATH
- Si falta alguno → exit /b 3
- Usa yt-dlp para sacar la URL directa del stream: formato FLV origin preferido, fallback a mejor disponible sin m3u8
- Actualiza yt-dlp una vez al día vía winget (en segundo plano, no bloquea)
- Lanza mpv en modo low-latency con estos parámetros clave:
  - `--profile=low-latency` + cache de 8MiB
  - `--hwdec=auto-safe` (aceleración por hardware)
  - `--no-border --ontop` (ventana sin bordes, siempre encima)
  - Carga `vivo.lua` como script con opciones: objetivo=0.4s, usuario, carpeta de grabación
- Códigos de salida: 0=ok, 2=no en vivo, 3=falta software

### `vivo.lua` (Script de mpv — el cerebro del en vivo)
- **Auto-sync**: cada 0.5s revisa el buffer del demuxer y ajusta velocidad:
  - Buffer > objetivo+1.5s → 1.12x (alcanzar rápido)
  - Buffer > objetivo+0.4s → 1.05x (alcanzar lento)
  - Buffer ≤ objetivo → 1.0x (normal)
- **Auto-reconexión**: si la señal se corta (error/eof), reintenta hasta 5 veces con 1s de espera. Se resetea al reconectar.
- **Reconexión forzada**: si buffer > objetivo+4s, reconecta al momento actual
- **Grabación manual (tecla G)**:
  - G empieza → crea archivo `usuario_YYYY-MM-DD_HH-MM-SS.mkv` en `Videos\TikTok Directos\`
  - G para → deja de grabar, muestra "Guardado en..."
  - Muestra overlay rojo "● REC MM:SS" mientras graba (ASS overlay, esquina superior derecha)
  - Si reconecta mientras graba, sigue en archivo nuevo automáticamente
- **Otras teclas**: L=volver al vivo, R=ver buffer+velocidad, Q=cerrar

### `index.html` (Overlay de fondo negro para OBS)
- Fondo transparente por defecto
- Se conecta a ntfy.sh vía SSE con parámetro `?t=CANAL`
- Al recibir mensaje: muestra div negro por 700ms (o duración custom del mensaje)
- Se reconecta cada 2s si pierde conexión
- Uso: fuente de navegador en OBS → transiciones a negro

### `instalar.bat` (Instalador de primera vez)
- Instala mpv y yt-dlp vía winget
- Crea carpeta `Videos\TikTok Directos`
- Muestra progreso y errores claros

## Dependencias

| Programa | Para qué | Cómo se instala |
|----------|----------|-----------------|
| mpv | Reproducir el stream | winget o manual (mpv.io) |
| yt-dlp | Extraer URL del stream | winget o manual (GitHub releases) |
| ntfy.sh | Solo overlay OBS | Nada, es un servicio web gratuito |
| winget | Instalar lo anterior | Ya viene con Windows 10/11 |

## Archivos locales (NO se suben al repo)

En `.gitignore`:
- `ultimo_usuario.txt` — último usuario ingresado
- `ultimo_error.txt` — último error de yt-dlp
- `ultima_actualizacion.txt` — fecha de última actualización
- `*.log`

## Grabaciones

Se guardan en `%USERPROFILE%\Videos\TikTok Directos\` como `.mkv`.

## Reglas del proyecto

1. **Solo Windows** — batch + VBS + Lua. No hay planes de portarlo.
2. **Todo en español** — comentarios, mensajes al usuario, variables descriptivas.
3. **Simple** — sin frameworks, sin instaladores complejos, sin Node/Python/npm.
4. **Sin cuentas** — no pedir login, API keys ni registro. Funciona sin registrarse en nada.
5. **Sin APIs de pago** — todo gratis, las dependencias son open source.
6. **Que funcione en cualquier PC** — no depender de mi PC, mis rutas ni mis archivos.

## Qué falta por hacer (en orden de prioridad)

### 1. Subir todo al repo de GitHub
- Hacer commit con todos los archivos actualizados (CLAUDE.md, README.md, instalar.bat, CORE NEGRO.vbs, motor.bat, vivo.lua, index.html, .gitignore, .github/FUNDING.yml, LICENSE)
- Push a main

### 2. Configurar monetización
- Activar GitHub Sponsors en mi cuenta (@arceusX222)
- Poner botón de Sponsor visible en el repo
- El FUNDING.yml ya está en `.github/FUNDING.yml`

### 3. Mejoras al programa (futuro)

Estas son cosas que quiero agregar después, no ahora:

- **Clips automáticos con IA**: que el programa detecte los momentos importantes del directo y saque clips solo. No quiero clips de cualquier cosa — quiero que una IA aprenda lo que le da risa a la comunidad CORE (vistas, likes, comentarios). Formato "core": varios momentos graciosos juntos en un video de 40-60s (mínimo 45s, máximo 1 min). Cada video empieza con el sonido del core. Sin subtítulos. Marca de agua "ARCEUS CORE" (solo texto, fondo transparente).
- **Formato 4:3**: porque la calidad en pantalla completa vertical sale mala.
- **Sin fondo ni doble vista**: el video sale limpio.
- **Entender el juego**: que el programa entienda lo que pasa en el juego (no solo lo que dicen) para no perder momentos buenos. Mayormente son juegos.
- **YouTube**: que también saque clips de directos de YouTube (míos y de otros) y los suba solo a YouTube (vía YouTube Studio).
- **Interfaz**: una interfaz para revisar y aprobar los clips antes de publicarlos.
- **Gastar menos créditos**: que el programa use la menor cantidad posible de consultas a Claude/IA.

## Estructura del repo

```
core-negro/
├── CLAUDE.md              ← Este archivo (instrucciones para Claude Code)
├── README.md              ← Documentación pública para los usuarios
├── LICENSE                ← MIT
├── .gitignore             ← Excluir archivos locales
├── .github/
│   └── FUNDING.yml        ← GitHub Sponsors + PayPal
├── CORE NEGRO.vbs         ← Lanzador (doble clic)
├── instalar.bat           ← Instalador de primera vez
├── motor.bat              ← Motor (extrae stream + lanza mpv)
├── vivo.lua               ← Script de mpv (sync + grabación)
└── index.html             ← Overlay de fondo negro para OBS
```
