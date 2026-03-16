#!/bin/bash

# Script para compilar en modo producción
# Cambia automáticamente DEBUG_MODE a false, compila, y lo restaura

echo "🔧 Preparando build de producción..."

# Backup del archivo original
cp source/main/Config.mc source/main/Config.mc.backup

# Cambiar DEBUG_MODE a false
sed -i '' 's/static const DEBUG_MODE = true;/static const DEBUG_MODE = false;/' source/main/Config.mc

echo "✅ DEBUG_MODE cambiado a false"

# Compilar
echo "🔨 Compilando para producción..."
java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true \
  -jar "/Users/maxvelasco/Library/Application Support/Garmin/ConnectIQ/Sdks/connectiq-sdk-mac-8.4.1-2026-02-03-e9f77eeaa/bin/monkeybrains.jar" \
  -o bin/Gahoo_Main_PRODUCTION.prg \
  -f monkey_main.jungle \
  -y developer_key \
  -d edge530 \
  -w

if [ $? -eq 0 ]; then
    echo "✅ Build de producción exitoso: bin/Gahoo_Main_PRODUCTION.prg"
else
    echo "❌ Error en el build de producción"
fi

# Restaurar archivo original
mv source/main/Config.mc.backup source/main/Config.mc

echo "✅ DEBUG_MODE restaurado a true para desarrollo"
echo ""
echo "📁 Archivos generados:"
echo "   - bin/Gahoo_Main.prg (desarrollo - con valores de ejemplo)"
echo "   - bin/Gahoo_Main_PRODUCTION.prg (producción - valores reales)"