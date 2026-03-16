#!/bin/bash

# Script para compilar sin firma (solo para desarrollo/testing)
SDK_PATH="/Users/maxvelasco/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.4.1-2026-02-03-e9f77eeaa"
MONKEYBRAINS="$SDK_PATH/bin/monkeybrains.jar"

PROJECT_DIR="/Users/maxvelasco/Projects/Gahoo_Main"
DEVICE="edge530"
OUTPUT="bin/Gahoo_Main.prg"

cd "$PROJECT_DIR"

# Crear una clave temporal si no existe
TEMP_KEY="bin/temp_key"
if [ ! -f "$TEMP_KEY" ]; then
    echo "Creando clave temporal..."
    openssl genrsa -out "$TEMP_KEY" 2048 2>/dev/null
fi

echo "🔨 Compilando proyecto..."
java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true \
  -jar "$MONKEYBRAINS" \
  -o "$OUTPUT" \
  -f "$PROJECT_DIR/monkey_main.jungle" \
  -y "$TEMP_KEY" \
  -d ${DEVICE}_sim \
  -w

if [ $? -eq 0 ]; then
    echo "✅ Compilación exitosa: $OUTPUT"
    echo "📁 Tamaño: $(du -h $OUTPUT | cut -f1)"
else
    echo "❌ Error en la compilación"
    exit 1
fi
