# 📺 Central de Streaming Multi-Canal (RTSP)

Sistema automatizado en Bash para levantar un CCTV local con transmisión RTSP de múltiples canales simultáneos en paralelo utilizando **FFmpeg** y **MediaMTX**.

## 🚀 Características
* **Selector de Carpetas:** Menú interactivo para elegir qué librería de videos transmitir.
* **Transmisión en Paralelo:** Mapea automáticamente cada video `.mp4` o `.mov` a un canal independiente (`/video1`, `/video2`...).
* **Bucle Infinito:** Transmisión continua 24/7 de los flujos de video.
* **Acceso Remoto:** Configurado para sintonizar los canales desde cualquier dispositivo de la red local con VLC o MPV.

## 🛠️ Requisitos
* **Sistema Operativo:** Linux (Manjaro/Arch), macOS o Windows (vía Git Bash / WSL).
* **Dependencias:** `ffmpeg`, `mediamtx`, `mpv` o `vlc`.

## 📦 Instrucciones de Uso

### En Linux (Manjaro/Arch) y macOS:
1. Clona este repositorio o descarga los scripts.
2. Edita las rutas de tus carpetas de video dentro de `multistreaming.sh`.
3. Dale permisos de ejecución en tu terminal:
   ```bash
   chmod +x multistreaming.sh
