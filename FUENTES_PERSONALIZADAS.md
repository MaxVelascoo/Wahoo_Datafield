ah# Solución para Fuentes Personalizadas en Garmin Connect IQ

## Problema
Las fuentes personalizadas generadas con herramientas como snowB no funcionaban en Garmin Connect IQ. Los números no se mostraban en el simulador ni en el dispositivo.

## Causa
Las fuentes exportadas tenían configuraciones incompatibles con el SDK de Garmin:
- Formato PNG: RGBA 32-bit (incorrecto)
- Canales en .fnt: `alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4` (incorrecto)
- yoffset muy alto (23-24px) que desplazaba los números fuera de la caja

## Solución Final

### 1. Formato PNG Correcto
El PNG debe ser **8-bit grayscale** (no RGBA 32-bit).

**Comando de conversión con ImageMagick:**
```bash
convert WahooBig.png -alpha extract -depth 8 WahooBig_converted.png
mv WahooBig_converted.png WahooBig.png
```

Este comando:
- Extrae el canal alpha de la imagen RGBA
- Lo convierte a 8-bit grayscale
- Reduce el tamaño del archivo

### 2. Configuración del archivo .fnt

**Canales correctos:**
```
alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0
```

**Comando para corregir los canales:**
```bash
sed -i '' 's/alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4/alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0/' WahooBig.fnt
```

### 3. Ajustar yoffset

Los yoffset demasiado altos (23-24px) desplazan los números hacia abajo y se cortan.

**Comando para reducir yoffset:**
```bash
sed -i '' 's/yoffset=23/yoffset=5/g' WahooBig.fnt
sed -i '' 's/yoffset=24/yoffset=6/g' WahooBig.fnt
```

### 4. Configuración en fonts.xml

```xml
<fonts>
    <font id="WahooBig" filename="WahooBig.fnt" filter="0123456789" />
</fonts>
```

El atributo `filter` es **crítico** - indica qué caracteres están disponibles en la fuente.

### 5. Cargar la fuente en el código

```monkey-c
var _fontWahooBig;

function initialize() {
    DataField.initialize();
    try {
        _fontWahooBig = WatchUi.loadResource(Rez.Fonts.WahooBig);
        System.println("Fuente WahooBig cargada: " + (_fontWahooBig != null ? "SI" : "NO"));
    } catch (e) {
        System.println("Error cargando fuente: " + e.getErrorMessage());
        _fontWahooBig = Graphics.FONT_NUMBER_HOT;
    }
    
    if (_fontWahooBig == null) {
        _fontWahooBig = Graphics.FONT_NUMBER_HOT;
    }
}
```

## Especificaciones de la Fuente que Funciona

### Archivo .fnt (primera línea):
```
info face="Wahoo-Bold" size=90 bold=1 italic=0 charset="32,48-57" unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=0,0 outline=0
```

### Línea common:
```
common lineHeight=90 base=90 scaleW=256 scaleH=256 pages=1 packed=0 alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0
```

### Archivo PNG:
- Formato: 8-bit grayscale
- Tamaño: 256x256 píxeles
- Contenido: Letras blancas sobre fondo transparente

## Comparación con Fuente de Ejemplo de Garmin

Fuente de ejemplo del SDK: `/samples/Analog/resources/resource/fonts/blackdiamond.fnt`

**Características:**
- PNG: 8-bit grayscale
- Tamaño: 256x256
- alphaChnl=1, redChnl=0, greenChnl=0, blueChnl=0
- yoffset positivos pero pequeños (0-11px)

## Proceso Completo de Conversión

1. **Generar fuente con snowB** (o BMFont en Windows)
   - Font size: 90px
   - Texture size: 256x256
   - Exportar como PNG + FNT

2. **Convertir PNG a 8-bit grayscale:**
   ```bash
   convert WahooBig.png -alpha extract -depth 8 WahooBig.png
   ```

3. **Corregir canales en .fnt:**
   ```bash
   sed -i '' 's/alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4/alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0/' WahooBig.fnt
   ```

4. **Ajustar yoffset si es necesario:**
   ```bash
   sed -i '' 's/yoffset=23/yoffset=5/g' WahooBig.fnt
   sed -i '' 's/yoffset=24/yoffset=6/g' WahooBig.fnt
   ```

5. **Verificar que no haya decimales:**
   ```bash
   grep -E "[0-9]+\.[0-9]+" WahooBig.fnt
   ```
   Si hay decimales, eliminarlos con:
   ```bash
   awk '{
       while (match($0, /[0-9]+\.[0-9]+/)) {
           num = substr($0, RSTART, RLENGTH)
           int_num = int(num + 0.5)
           $0 = substr($0, 1, RSTART-1) int_num substr($0, RSTART+RLENGTH)
       }
       print
   }' WahooBig.fnt > WahooBig_temp.fnt && mv WahooBig_temp.fnt WahooBig.fnt
   ```

6. **Crear fonts.xml con filter:**
   ```xml
   <fonts>
       <font id="WahooBig" filename="WahooBig.fnt" filter="0123456789" />
   </fonts>
   ```

7. **Compilar y probar**

## Notas Importantes

- El atributo `filter` en fonts.xml es obligatorio
- Los decimales en .fnt causan errores de compilación
- El formato PNG debe ser exactamente 8-bit grayscale
- Los yoffset altos causan que los números se corten
- El tamaño recomendado de textura es 256x256 (máximo 512x512)

## Resultado

Con estos ajustes, la fuente personalizada Wahoo funciona correctamente en el Garmin Edge 530 y muestra los números de potencia con el estilo deseado.
