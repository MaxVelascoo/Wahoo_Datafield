#!/bin/bash

# Script para convertir fuentes al formato compatible con Garmin Connect IQ
# Uso: ./convert_font.sh nombre_fuente (sin extensión)
# Ejemplo: ./convert_font.sh WahooSmall

if [ -z "$1" ]; then
    echo "❌ Error: Debes proporcionar el nombre de la fuente"
    echo "Uso: ./convert_font.sh nombre_fuente"
    echo "Ejemplo: ./convert_font.sh WahooSmall"
    exit 1
fi

FONT_NAME=$1
FNT_FILE="resources/fonts/${FONT_NAME}.fnt"
PNG_FILE="resources/fonts/${FONT_NAME}.png"

# Verificar que existen los archivos
if [ ! -f "$FNT_FILE" ]; then
    echo "❌ Error: No se encuentra $FNT_FILE"
    exit 1
fi

if [ ! -f "$PNG_FILE" ]; then
    echo "❌ Error: No se encuentra $PNG_FILE"
    exit 1
fi

echo "🔧 Convirtiendo fuente: $FONT_NAME"
echo ""

# 1. Convertir PNG a 8-bit grayscale
echo "📸 Paso 1: Convirtiendo PNG a 8-bit grayscale..."
if command -v magick &> /dev/null; then
    magick "$PNG_FILE" -alpha extract -depth 8 "${PNG_FILE}.tmp" && mv "${PNG_FILE}.tmp" "$PNG_FILE"
elif command -v convert &> /dev/null; then
    convert "$PNG_FILE" -alpha extract -depth 8 "${PNG_FILE}.tmp" && mv "${PNG_FILE}.tmp" "$PNG_FILE"
else
    echo "❌ Error: ImageMagick no está instalado"
    exit 1
fi
echo "   ✅ PNG convertido"

# 2. Corregir canales en .fnt
echo "🔧 Paso 2: Corrigiendo canales en .fnt..."
sed -i '' 's/alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4/alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0/' "$FNT_FILE"
echo "   ✅ Canales corregidos"

# 3. Ajustar yoffset
echo "📏 Paso 3: Ajustando yoffset..."
# Detectar el yoffset más común y reducirlo
COMMON_YOFFSET=$(grep "char id=" "$FNT_FILE" | grep -o "yoffset=[0-9]*" | sort | uniq -c | sort -rn | head -1 | awk '{print $2}' | cut -d= -f2)

if [ ! -z "$COMMON_YOFFSET" ] && [ "$COMMON_YOFFSET" -gt 10 ]; then
    NEW_YOFFSET=$((COMMON_YOFFSET / 4))
    echo "   Reduciendo yoffset de $COMMON_YOFFSET a $NEW_YOFFSET"
    sed -i '' "s/yoffset=$COMMON_YOFFSET/yoffset=$NEW_YOFFSET/g" "$FNT_FILE"
    
    # Ajustar otros yoffsets comunes
    for offset in 23 24 15 16; do
        if grep -q "yoffset=$offset" "$FNT_FILE"; then
            new_val=$((offset / 4))
            sed -i '' "s/yoffset=$offset/yoffset=$new_val/g" "$FNT_FILE"
        fi
    done
fi
echo "   ✅ yoffset ajustado"

# 4. Eliminar decimales si existen
echo "🔢 Paso 4: Verificando decimales..."
if grep -q "[0-9]\+\.[0-9]\+" "$FNT_FILE"; then
    echo "   Eliminando decimales..."
    awk '{
        while (match($0, /[0-9]+\.[0-9]+/)) {
            num = substr($0, RSTART, RLENGTH)
            int_num = int(num + 0.5)
            $0 = substr($0, 1, RSTART-1) int_num substr($0, RSTART+RLENGTH)
        }
        print
    }' "$FNT_FILE" > "${FNT_FILE}.tmp" && mv "${FNT_FILE}.tmp" "$FNT_FILE"
    echo "   ✅ Decimales eliminados"
else
    echo "   ✅ No hay decimales"
fi

# 5. Verificar formato final
echo ""
echo "📋 Verificación final:"
echo "   PNG: $(file "$PNG_FILE" | grep -o "8-bit grayscale" || echo "⚠️  No es 8-bit grayscale")"
echo "   Canales: $(grep "^common" "$FNT_FILE" | grep -o "alphaChnl=[0-9] redChnl=[0-9] greenChnl=[0-9] blueChnl=[0-9]")"
echo "   Decimales: $(grep -q "[0-9]\+\.[0-9]\+" "$FNT_FILE" && echo "⚠️  Aún hay decimales" || echo "✅ Sin decimales")"

echo ""
echo "✅ Conversión completada: $FONT_NAME"
echo ""
echo "Siguiente paso: Añadir a fonts.xml:"
echo "<font id=\"${FONT_NAME}\" filename=\"${FONT_NAME}.fnt\" filter=\"...\" />"
