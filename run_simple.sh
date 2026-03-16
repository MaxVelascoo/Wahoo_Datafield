#!/bin/bash

# Script simple para compilar sin cargar en simulador
SDK_PATH="/Users/maxvelasco/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.4.1-2026-02-03-e9f77eeaa"
MONKEYBRAINS="$SDK_PATH/bin/monkeybrains.jar"

PROJECT_DIR="/Users/maxvelasco/Projects/Gahoo_Main"
DEVELOPER_KEY="$PROJECT_DIR/developer_key"
DEVICE="edge530"
OUTPUT="bin/Gahoo_Main.prg"

cd "$PROJECT_DIR"

echo "🔨 Compilando proyecto..."
java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true \
  -jar "$MONKEYBRAINS" \
  -o "$OUTPUT" \
  -f "$PROJECT_DIR/monkey_main.jungle" \
  -y "$DEVELOPER_KEY" \
  -d ${DEVICE}_sim \
  -w

if [ $? -ne 0 ]; then
  echo "❌ Error en la compilación"
  exit 1
fi

echo "✅ Compilación exitosa: $OUTPUT"
echo "📁 Tamaño: $(du -h $OUTPUT | cut -f1)"

# Verificar que el simulador esté corriendo
if ! pgrep -f "connectiq" > /dev/null; then
  echo "🚀 Iniciando simulador..."
  "$SDK_PATH/bin/connectiq" &
  sleep 5
fi

echo "📱 Cargando aplicación en el simulador..."
"$SDK_PATH/bin/monkeydo" "$OUTPUT" "$DEVICE"

echo "✅ Listo!"