# Gahoo Main - Data Field Modular y Personalizable

Data field para Garmin Edge con arquitectura modular que permite personalizar qué datos se muestran en cada bloque sin modificar el código de renderizado.

## Características

- **Modular**: Separación clara entre configuración, datos, layout y renderizado
- **Personalizable**: Cambia qué datos mostrar editando solo `Config.mc`
- **Zonas de potencia**: Colores automáticos según FTP
- **8 tipos de datos soportados**: Power, Heart Rate, Speed, Cadence, Timer Time, Distance, Elevation Gain, Calories
- **Fuentes personalizadas**: Números grandes y legibles
- **Layouts optimizados**: 5 campos (2x2) o 7 campos (3x2) - máximo 2 columnas para pantallas pequeñas

## Cómo Personalizar

### 1. Editar Config.mc

Abre `source/Config.mc` y modifica las constantes según tus necesidades:

#### Elegir el layout (5 o 7 campos)

El data field soporta dos configuraciones optimizadas para pantallas pequeñas:

**Opción 1: 5 campos (1 grande + 4 pequeños en 2x2)**
```monkey-c
static const LAYOUT = {
    :blockCount => 5,
    :largeBlockHeight => 135,
    :smallBlockRows => 2,
    :smallBlockCols => 2
};
```

**Opción 2: 7 campos (1 grande + 6 pequeños en 3x2)**
```monkey-c
static const LAYOUT = {
    :blockCount => 7,
    :largeBlockHeight => 105,
    :smallBlockRows => 3,
    :smallBlockCols => 2
};
```

**IMPORTANTE**: Siempre usa máximo 2 columnas (`smallBlockCols => 2`). Más columnas harían los números ilegibles en pantallas pequeñas.

#### Cambiar el FTP

```monkey-c
static const FTP = 304;  // Cambia a tu FTP
```

#### Cambiar qué datos mostrar

Edita el array `BLOCKS` para cambiar qué dato aparece en cada posición. El número de bloques debe coincidir con `blockCount` en `LAYOUT`:

```monkey-c
static const BLOCKS = [
    // Posición 0: Bloque grande (arriba)
    { 
        :dataType => :power,        // Tipo de dato
        :label => "W",              // Etiqueta
        :isLarge => true,           // true = bloque grande
        :zoneColorEnabled => true,  // true = color por zona
        :position => 0 
    },
    // Posición 1: Top-left
    { 
        :dataType => :heartRate, 
        :label => "BPM", 
        :isLarge => false,
        :zoneColorEnabled => false, 
        :position => 1 
    },
    // ... más bloques
];
```

#### Tipos de datos disponibles

- `:power` - Potencia en watts
- `:heartRate` - Frecuencia cardíaca en bpm
- `:speed` - Velocidad en km/h
- `:cadence` - Cadencia en rpm
- `:timerTime` - Tiempo en movimiento (H:MM:SS o M:SS)
- `:distance` - Distancia en kilómetros
- `:elevationGain` - Desnivel acumulado en metros
- `:calories` - Calorías quemadas

### 2. Ejemplos de Configuración

#### Ejemplo 1: Layout de 5 campos - Heart Rate en el bloque grande

```monkey-c
static const LAYOUT = {
    :blockCount => 5,
    :largeBlockHeight => 135,
    :smallBlockRows => 2,
    :smallBlockCols => 2
};

static const BLOCKS = [
    { :dataType => :heartRate, :label => "BPM", :isLarge => true, 
      :zoneColorEnabled => false, :position => 0 },
    { :dataType => :power, :label => "W", :isLarge => false,
      :zoneColorEnabled => false, :position => 1 },
    { :dataType => :speed, :label => "KPH", :isLarge => false,
      :zoneColorEnabled => false, :position => 2 },
    { :dataType => :cadence, :label => "RPM", :isLarge => false,
      :zoneColorEnabled => false, :position => 3 },
    { :dataType => :timerTime, :label => "TIME", :isLarge => false,
      :zoneColorEnabled => false, :position => 4 }
];
```

#### Ejemplo 2: Layout de 7 campos - Más información

```monkey-c
static const LAYOUT = {
    :blockCount => 7,
    :largeBlockHeight => 105,
    :smallBlockRows => 3,
    :smallBlockCols => 2
};

static const BLOCKS = [
    { :dataType => :power, :label => "W", :isLarge => true, 
      :zoneColorEnabled => true, :position => 0 },
    { :dataType => :heartRate, :label => "BPM", :isLarge => false,
      :zoneColorEnabled => false, :position => 1 },
    { :dataType => :speed, :label => "KPH", :isLarge => false,
      :zoneColorEnabled => false, :position => 2 },
    { :dataType => :cadence, :label => "RPM", :isLarge => false,
      :zoneColorEnabled => false, :position => 3 },
    { :dataType => :distance, :label => "KM", :isLarge => false,
      :zoneColorEnabled => false, :position => 4 },
    { :dataType => :timerTime, :label => "TIME", :isLarge => false,
      :zoneColorEnabled => false, :position => 5 },
    { :dataType => :elevationGain, :label => "ELEV", :isLarge => false,
      :zoneColorEnabled => false, :position => 6 }
];
```

### 3. Personalizar Zonas de Potencia

Edita `POWER_ZONES` en `Config.mc`:

```monkey-c
static const POWER_ZONES = [
    { :min => 0.00, :max => 0.55, :color => 0x9B9B9B },  // Z1: Gris
    { :min => 0.55, :max => 0.75, :color => 0x0046C7 },  // Z2: Azul oscuro
    { :min => 0.75, :max => 0.90, :color => 0x7CB8E8 },  // Z3: Azul claro
    { :min => 0.90, :max => 1.05, :color => 0xD4A855 },  // Z4: Amarillo
    { :min => 1.05, :max => 1.20, :color => 0x6FB357 },  // Z5: Verde
    { :min => 1.20, :max => 1.50, :color => 0xE07856 },  // Z6: Naranja claro
    { :min => 1.50, :max => 9.99, :color => 0xC85A4E }   // Z7: Rojo-naranja
];
```

Los valores `:min` y `:max` son porcentajes del FTP (0.55 = 55%, 1.05 = 105%, etc.)

## Compilar y Desplegar

### Compilar para simulador

```bash
./run_simulator.sh
```

### Compilar para dispositivo físico

```bash
java -Xms1g -Dfile.encoding=UTF-8 -Dapple.awt.UIElement=true \
  -jar "$SDK_PATH/bin/monkeybrains.jar" \
  -o bin/Gahoo_Main.prg \
  -f monkey.jungle \
  -y ../developer_key \
  -d edge530 \
  -w
```

Luego copia `bin/Gahoo_Main.prg` a `/GARMIN/APPS/` en tu dispositivo.

## Arquitectura

El proyecto está organizado en componentes modulares:

- **Config.mc**: Configuración centralizada (FTP, bloques, zonas)
- **LayoutManager.mc**: Calcula posiciones y dimensiones de bloques
- **DataSource.mc**: Obtiene y formatea datos de actividad
- **ZoneColorManager.mc**: Calcula colores según zonas de potencia/HR
- **DataFieldRenderer.mc**: Renderiza bloques con estilos apropiados
- **Gahoo_MainView.mc**: Orquesta todos los componentes

## Validación

El archivo `Config.mc` incluye validación automática que verifica:

- El número de bloques coincide con la configuración de layout
- Todos los tipos de datos son soportados
- El FTP es un valor positivo
- El layout usa máximo 2 columnas (recomendado para legibilidad)

Si hay errores de configuración, se mostrarán en los logs del sistema.

## Layouts Soportados

Por diseño, este data field está optimizado para pantallas pequeñas (como Garmin Edge 530) y soporta únicamente:

- **5 campos**: 1 bloque grande + 4 bloques pequeños (2 filas x 2 columnas)
- **7 campos**: 1 bloque grande + 6 bloques pequeños (3 filas x 2 columnas)

**No se recomienda usar más de 2 columnas** ya que los números se vuelven demasiado pequeños e ilegibles durante la actividad.

Para más detalles sobre layouts, consulta [LAYOUTS.md](LAYOUTS.md).

## Fuentes Personalizadas

El data field usa tres fuentes personalizadas:

- **Numbers112**: Números grandes para el bloque principal (0-9)
- **Numbers56**: Números medianos para bloques pequeños (0-9, :, /, n, a)
- **Letters25**: Letras para títulos (A-Z mayúsculas)

Cuando un dato no está disponible, se muestra "n/a".

## Soporte

Este data field está diseñado para uso personal. Para modificaciones avanzadas, consulta el código fuente en `source/`.
