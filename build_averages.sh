#!/bin/bash

# Script para compilar Gahoo Averages para producción
# Cambia automáticamente DEBUG_MODE a false, compila, y lo restaura

SDK_PATH="/Users/maxvelasco/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.4.1-2026-02-03-e9f77eeaa"
MONKEYBRAINS="$SDK_PATH/bin/monkeybrains.jar"

PROJECT_DIR="/Users/maxvelasco/Projects/Gahoo_Main"
DEVELOPER_KEY="developer_key"
DEVICE="edge530"
OUTPUT="bin/Gahoo_Averages_PRODUCTION.prg"

cd "$PROJECT_DIR"

echo "🔧 Preparando build de producción para Gahoo Averages..."

# Backup del archivo original
cp source/averages/Config_Averages.mc source/averages/Config_Averages.mc.backup

# Cambiar DEBUG_MODE a false
sed -i '' 's/static const DEBUG_MODE = true;/static const DEBUG_MODE = false;/' source/averages/Config_Averages.mc

echo "✅ DEBUG_MODE cambiado a false"

echo "🔨 Compilando Gahoo Averages para producción..."
java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true \
  -jar "$MONKEYBRAINS" \
  -o "$OUTPUT" \
  -f "$PROJECT_DIR/monkey_averages.jungle" \
  -y "$DEVELOPER_KEY" \
  -d "$DEVICE" \
  -w

if [ $? -ne 0 ]; then
  echo "❌ Error en la compilación"
  # Restaurar archivo original antes de salir
  mv source/averages/Config_Averages.mc.backup source/averages/Config_Averages.mc
  exit 1
fi

echo "✅ Compilación exitosa"
echo "📁 Archivo generado: $OUTPUT ($(du -h $OUTPUT | cut -f1))"

# Restaurar archivo original
mv source/averages/Config_Averages.mc.backup source/averages/Config_Averages.mc

echo "✅ DEBUG_MODE restaurado a true para desarrollo"
echo ""
echo "📁 Archivos generados:"
echo "   - bin/Gahoo_Averages.prg (desarrollo - con valores de ejemplo)"
echo "   - bin/Gahoo_Averages_PRODUCTION.prg (producción - valores reales)"
echo "✅ Listo!"