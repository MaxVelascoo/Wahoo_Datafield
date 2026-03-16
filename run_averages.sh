#!/bin/bash

# Script para compilar y cargar Gahoo Averages
SDK_PATH="/Users/maxvelasco/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.4.1-2026-02-03-e9f77eeaa"
MONKEYBRAINS="$SDK_PATH/bin/monkeybrains.jar"
MONKEYDO="$SDK_PATH/bin/monkeydo"
SIMULATOR="$SDK_PATH/bin/connectiq"

PROJECT_DIR="/Users/maxvelasco/Projects/Gahoo_Main"
DEVELOPER_KEY="/Users/maxvelasco/Documents/Personal/Garmin/developer_key"
DEVICE="edge530"
OUTPUT="bin/Gahoo_Averages.prg"

cd "$PROJECT_DIR"

echo "🔨 Compilando Gahoo Averages..."
java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true \
  -jar "$MONKEYBRAINS" \
  -o "$OUTPUT" \
  -f "$PROJECT_DIR/monkey_averages.jungle" \
  -y "$DEVELOPER_KEY" \
  -d ${DEVICE}_sim \
  -w

if [ $? -ne 0 ]; then
  echo "❌ Error en la compilación"
  exit 1
fi

echo "✅ Compilación exitosa"
echo "📁 Archivo generado: $OUTPUT ($(du -h $OUTPUT | cut -f1))"

# Verificar que el simulador esté corriendo
if ! pgrep -f "connectiq" > /dev/null; then
  echo "🚀 Iniciando simulador..."
  "$SIMULATOR" &
  sleep 5
fi

echo "📱 Cargando aplicación en el simulador..."
"$MONKEYDO" "$OUTPUT" "$DEVICE"

echo "✅ Listo!"