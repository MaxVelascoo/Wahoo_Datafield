# Layouts Soportados

Este data field está optimizado para pantallas pequeñas (Garmin Edge 530) y soporta únicamente 2 configuraciones de layout.

## Layout de 5 Campos (2x2)

**Configuración:**
```monkey-c
static const LAYOUT = {
    :blockCount => 5,
    :largeBlockHeight => 135,
    :smallBlockRows => 2,
    :smallBlockCols => 2
};
```

**Distribución visual:**
```
┌─────────────────────────┐
│                         │
│      BLOQUE GRANDE      │  135px
│                         │
├────────────┬────────────┤
│  Bloque 1  │  Bloque 2  │  90px
├────────────┼────────────┤
│  Bloque 3  │  Bloque 4  │  90px
└────────────┴────────────┘
```

**Características:**
- Bloque grande más alto (135px) para mejor visibilidad del dato principal
- 4 bloques pequeños en cuadrícula 2x2
- Ideal para mostrar las 4-5 métricas más importantes

## Layout de 7 Campos (3x2)

**Configuración:**
```monkey-c
static const LAYOUT = {
    :blockCount => 7,
    :largeBlockHeight => 105,
    :smallBlockRows => 3,
    :smallBlockCols => 2
};
```

**Distribución visual:**
```
┌─────────────────────────┐
│                         │
│      BLOQUE GRANDE      │  105px
│                         │
├────────────┬────────────┤
│  Bloque 1  │  Bloque 2  │  70px
├────────────┼────────────┤
│  Bloque 3  │  Bloque 4  │  70px
├────────────┼────────────┤
│  Bloque 5  │  Bloque 6  │  70px
└────────────┴────────────┘
```

**Características:**
- Bloque grande más compacto (105px) para dar espacio a más datos
- 6 bloques pequeños en cuadrícula 3x2
- Ideal para mostrar más información simultáneamente

## Restricciones de Diseño

### ¿Por qué máximo 2 columnas?

En pantallas pequeñas como el Garmin Edge 530 (260x322 px), usar más de 2 columnas hace que:
- Los números sean demasiado pequeños para leer durante la actividad
- Las etiquetas se superpongan o sean ilegibles
- La experiencia de usuario sea pobre

### ¿Por qué no otros layouts?

Estos dos layouts han sido optimizados específicamente para:
- Legibilidad durante actividad física
- Tamaño de fuentes personalizadas
- Dimensiones del Edge 530
- Balance entre cantidad de información y claridad

## Validación Automática

El código incluye validación que rechazará configuraciones no soportadas:

```
Config validation error: Unsupported layout: 6 blocks (2x3). 
Supported: 5 blocks (2x2) or 7 blocks (3x2)
```

Si intentas usar más de 2 columnas:

```
Config validation error: Too many columns: 3. 
Maximum 2 columns recommended for readability.
```

## Ejemplo de Configuración Completa

### Layout 5 campos - Enfoque en potencia

```monkey-c
static const LAYOUT = {
    :blockCount => 5,
    :largeBlockHeight => 135,
    :smallBlockRows => 2,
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
    { :dataType => :timerTime, :label => "TIME", :isLarge => false,
      :zoneColorEnabled => false, :position => 4 }
];
```

### Layout 7 campos - Máxima información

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
