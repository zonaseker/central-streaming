#!/bin/bash

# =====================================================================
# CONFIGURACIÓN: RUTAS DE CARPETA (SUSTITUYE POR TU PATH DONDE SE ENCUENTREN ALOJADOS LOS VIDEOS)
# =====================================================================
CARPETA1="/PATHTOFILE1"
CARPETA2="/PATHTOFILE2"
CARPETA3="/PATHTOFILE3"
CARPETA4="/PATHTOFILE4"
CARPETA5="/PATHTOFILE5"

# Arreglo para guardar los procesos de FFmpeg
declare -a PIDS_FFMPEG

# =====================================================================
# MENÚ DE SELECCIÓN DE CARPETA
# =====================================================================

#!/bin/bash

#Limpio pantalla

clear

PURPLE='\033[0;35m'
NC='\033[0m'

echo -e "${PURPLE}
███████╗ ██████╗ ███╗   ██╗ █████╗ ███████╗███████╗██╗  ██╗███████╗██████╗ 
╚══███╔╝██╔═══██╗████╗  ██║██╔══██╗██╔════╝██╔════╝██║ ██╔╝██╔════╝██╔══██╗
  ███╔╝ ██║   ██║██╔██╗ ██║███████║███████╗█████╗  █████╔╝ █████╗  ██████╔╝
 ███╔╝  ██║   ██║██║╚██╗██║██╔══██║╚════██║██╔══╝  ██╔═██╗ ██╔══╝  ██╔══██╗
███████╗╚██████╔╝██║ ╚████║██║  ██║███████║███████╗██║  ██╗███████╗██║  ██║
╚══════╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═╝╚══════╝╚══════╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═╝
${NC}"

echo "================================================="
echo "    SELECTOR DE CARPETAS DE STREAMING          "
echo "================================================="
echo "1) Lanzar videos de CARPETA 1"
echo "2) Lanzar videos de CARPETA 2"
echo "3) Lanzar videos de CARPETA 3"
echo "4) Lanzar videos de CARPETA 4"
echo "5) Lanzar videos de CARPETA 5"
echo "q) Salir"
echo "================================================="
read -p "Elige qué carpeta quieres reproducir en paralelo [1-5 o q]: " OPCION

case $OPCION in
    1) CARPETA_ELEGIDA=$CARPETA1 ;;
    2) CARPETA_ELEGIDA=$CARPETA2 ;;
    3) CARPETA_ELEGIDA=$CARPETA3 ;;
    4) CARPETA_ELEGIDA=$CARPETA4 ;;
    5) CARPETA_ELEGIDA=$CARPETA5 ;;
    q|Q) echo " ¡Saliendo!"; exit 0 ;;
    *) echo "❌ Opción no válida"; exit 1 ;;
esac

# Validar si la carpeta seleccionada realmente existe en el sistema
if [ ! -d "$CARPETA_ELEGIDA" ]; then
    echo "❌ Error: La carpeta especificada no existe en tu disco duro."
    echo "Ruta buscada: $CARPETA_ELEGIDA"
    exit 1
fi

# =====================================================================
# 1. ARRANCAR EL SERVIDOR MEDIAMTX ( sustituye donde tengas instalado mediamtx)
# =====================================================================
echo ""
echo " Iniciando servidor MediaMTX en segundo plano..."
/home/your_user/mediamtx > /dev/null 2>&1 &
PID_MTX=$!

# Esperar a que el servidor levante
sleep 2

# =====================================================================
# 2. LANZAR LOS VIDEOS DE LA CARPETA SELECCIONADA EN PARALELO
# =====================================================================
echo " Escaneando carpeta y levantando canales..."
echo "--------------------------------------------------------"

# Evita fallos si no encuentra archivos .mp4 o .mov
shopt -s nullglob
# Truco técnico: evita que los espacios en blanco en los nombres rompan el bucle
IFS=$'\n'

CONTADOR=1

# Buscamos de forma limpia los archivos .mp4 y .mov en la carpeta. Puedes cambiar estas extensiones sustituyendolas
for video in $(find "$CARPETA_ELEGIDA" -maxdepth 1 -type f \( -name "*.mp4" -o -name "*.MOV" -o -name "*.mov" \)); do
    
    NOMBRE_VIDEO=$(basename "$video")
    CANAL="video$CONTADOR"
    
    echo "📺 Canal [$CANAL] -> Transmitiendo: $NOMBRE_VIDEO"
    
    # IMPORTANTE: Envolvemos "$video" entre comillas dobles estrictas
    ffmpeg -re -stream_loop -1 -i "$video" -c:v libx264 -preset ultrafast -an -f rtsp -rtsp_transport tcp "rtsp://0.0.0.0:8554/$CANAL" > /dev/null 2>&1 &
    
    # Guardamos el identificador del proceso
    PIDS_FFMPEG+=($!)
    
    ((CONTADOR++))
done

# Restauramos el comportamiento normal del sistema para los espacios
unset IFS
shopt -u nullglob

# Comprobamos si realmente se llegó a transmitir algo
if [ $CONTADOR -eq 1 ]; then
    echo "❌ Error crítico: No se encontró ningún video válido (.mp4/.mov) en esta carpeta o las rutas están mal."
    kill $PID_MTX > /dev/null 2>&1
    exit 1
fi

echo "--------------------------------------------------------"
echo " Todos los videos están transmitiendo en paralelo y en bucle"
echo " Intenta sintonizarlos ahora desde el otro PC."
echo "--------------------------------------------------------"
echo " PRESIONA [ENTER] EN ESTA TERMINAL PARA APAGAR TODOS LOS CANALES"
read

# =====================================================================
# 3. LIMPIEZA TOTAL AL SALIR
# =====================================================================
echo ""
echo " Apagando transmisiones de FFmpeg..."
for pid in "${PIDS_FFMPEG[@]}"; do
    kill $pid > /dev/null 2>&1
done

echo " Apagando servidor MediaMTX..."
kill $PID_MTX > /dev/null 2>&1

echo " Servidores apagados de forma segura."
