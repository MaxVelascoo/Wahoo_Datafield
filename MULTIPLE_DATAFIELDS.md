# Multiple Data Fields System

## Overview
The project now supports two separate data fields that can be installed simultaneously on your Garmin device:

1. **Gahoo Main** - Current performance metrics
2. **Gahoo Averages** - Average and accumulated values

## Project Structure

```
source/
├── shared/           # Shared components used by both data fields
│   ├── DataSource.mc
│   ├── LayoutManager.mc
│   ├── ZoneColorManager.mc
│   └── DataFieldRenderer.mc
├── main/             # Main data field (current values)
│   ├── Config.mc
│   ├── Gahoo_MainApp.mc
│   ├── Gahoo_MainView.mc
│   └── Gahoo_MainBackground.mc
└── averages/         # Averages data field
    ├── Config_Averages.mc
    ├── Gahoo_AveragesApp.mc
    └── Gahoo_AveragesView.mc
```

## Data Field Configurations

### Main Data Field (Current Values)
- **Large Block**: Power (WATTS 3S) with power zone coloring
- **Small Blocks**: Heart Rate (BPM), Speed (KM/H), Cadence (RPM), Distance (KM), Timer Time (TIME), Elevation Gain (M ASCENT)
- **Features**: Speed trend triangle, zone-based coloring for power/HR

### Averages Data Field (Accumulated Values)
- **Large Block**: Average Normalized Power (AVG NP) with power zone coloring
- **Small Blocks**: Average Heart Rate (AVG BPM), Average Speed (AVG KM/H), Average Power (AVG PWR), Distance (KM), Timer Time (TIME), Total Ascent (M ASCENT)
- **Features**: Zone-based coloring for power/HR averages, no speed triangles

## Build Scripts

### Development Builds (with debug values)
```bash
./run_simple.sh          # Compile main data field for testing
# No specific script for averages development build yet
```

### Production Builds (real sensor values)
```bash
./build_production.sh    # Main data field production build
./build_averages.sh      # Averages data field production build
```

## Generated Files

After running the build scripts, you'll find these files in the `bin/` directory:

- `Gahoo_Main.prg` - Development version with example values
- `Gahoo_Main_PRODUCTION.prg` - Production version for Garmin
- `Gahoo_Averages.prg` - Development version with example values  
- `Gahoo_Averages_PRODUCTION.prg` - Production version for Garmin

## Installation

1. Copy both `*_PRODUCTION.prg` files to your Garmin device
2. Both data fields will appear in your device's data field selection
3. You can navigate between them using the device's arrow keys during activities

## Debug vs Production Mode

- **Debug Mode** (`DEBUG_MODE = true`): Shows example values for testing
  - Power: 172W, HR: 149 bpm, Speed: 15 km/h, etc.
- **Production Mode** (`DEBUG_MODE = false`): Shows real sensor data
  - Sensors without data show "n/a"
  - Other fields show 0 when no data available

The build scripts automatically handle switching between modes during compilation.