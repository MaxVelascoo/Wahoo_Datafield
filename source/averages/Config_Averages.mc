using Toybox.Graphics;

// Configuration module for Averages data field
// Shows all average/accumulated values for performance analysis
class Config_Averages {
    
    // Layout configuration - using 7 blocks for maximum data
    static const LAYOUT = {
        :blockCount => 7,           // Total number of blocks (1 large + 6 small)
        :largeBlockHeight => 105,   // Height in pixels for the large block
        :smallBlockRows => 3,       // Number of rows for small blocks
        :smallBlockCols => 2        // Number of columns for small blocks (MAX 2!)
    };
    
    // Block configurations - All averages and accumulated values
    static const BLOCKS = [
        // Large block - Average Normalized Power
        { 
            :dataType => :avgNormalizedPower, 
            :label => "AVG NP", 
            :isLarge => true, 
            :zoneColorEnabled => true, 
            :position => 0 
        },
        // Row 1, Col 1 - Average Heart Rate
        { 
            :dataType => :avgHeartRate, 
            :label => "AVG BPM", 
            :isLarge => false, 
            :zoneColorEnabled => true, 
            :position => 1 
        },
        // Row 1, Col 2 - Average Speed
        { 
            :dataType => :avgSpeed, 
            :label => "AVG KM/H", 
            :isLarge => false, 
            :zoneColorEnabled => false, 
            :position => 2 
        },
        // Row 2, Col 1 - Average Power
        { 
            :dataType => :avgPower, 
            :label => "AVG PWR", 
            :isLarge => false, 
            :zoneColorEnabled => true, 
            :position => 3 
        },
        // Row 2, Col 2 - Total Distance
        { 
            :dataType => :distance, 
            :label => "KM", 
            :isLarge => false, 
            :zoneColorEnabled => false, 
            :position => 4 
        },
        // Row 3, Col 1 - Timer Time
        { 
            :dataType => :timerTime, 
            :label => "TIME", 
            :isLarge => false, 
            :zoneColorEnabled => false, 
            :position => 5 
        },
        // Row 3, Col 2 - Total Ascent
        { 
            :dataType => :elevationGain, 
            :label => "M ASCENT", 
            :isLarge => false, 
            :zoneColorEnabled => false, 
            :position => 6 
        }
    ];
    
    // Debug mode - set to true for testing with example values, false for production
    static const DEBUG_MODE = true;  // Change to false before compiling for Garmin
    
    // Training thresholds (same as main config)
    static const FTP = 304;         // Functional Threshold Power in watts
    static const MAX_HR = 185;      // Maximum heart rate (set your real max HR)
    static const LTHR = null;       // Lactate threshold heart rate (null = not configured)
    
    // Power zone definitions (same as main config)
    static const POWER_ZONES = [
        { :min => 0.00, :max => 0.55, :color => 0x9B9B9B },  // Zone 1: Recovery (gray)
        { :min => 0.55, :max => 0.75, :color => 0x0046C7 },  // Zone 2: Endurance (dark blue)
        { :min => 0.75, :max => 0.90, :color => 0x7CB8E8 },  // Zone 3: Tempo (light blue)
        { :min => 0.90, :max => 1.05, :color => 0xD4A855 },  // Zone 4: Threshold (yellow)
        { :min => 1.05, :max => 1.20, :color => 0x6FB357 },  // Zone 5: VO2 Max (green)
        { :min => 1.20, :max => 1.50, :color => 0xE07856 },  // Zone 6: Anaerobic (light orange)
        { :min => 1.50, :max => 9.99, :color => 0xC85A4E }   // Zone 7: Neuromuscular (red-orange)
    ];
    
    // Heart rate zone definitions (same as main config)
    static const HR_ZONES = [
        { :min => 0.00, :max => 0.60, :color => 0x9B9B9B },  // Zone 1: Recovery (gray)
        { :min => 0.60, :max => 0.70, :color => 0x0046C7 },  // Zone 2: Easy (dark blue)
        { :min => 0.70, :max => 0.80, :color => 0x7CB8E8 },  // Zone 3: Aerobic (light blue)
        { :min => 0.80, :max => 0.90, :color => 0xD4A855 },  // Zone 4: Threshold (yellow)
        { :min => 0.90, :max => 1.00, :color => 0xE07856 },  // Zone 5: Maximum (orange)
        { :min => 1.00, :max => 9.99, :color => 0xC85A4E }   // Zone 6: Above max (red)
    ];
    
    // Grade zone definitions (not used in averages, but kept for compatibility)
    static const GRADE_ZONES = [
        { :min => -99.0, :max => 0.5, :color => 0xACAAAAD },   // < 0.5%: Light gray (flat/downhill)
        { :min => 0.5, :max => 4.0, :color => 0x6AE141 },     // 0.5%-3.99%: Green (easy)
        { :min => 4.0, :max => 8.0, :color => 0xDFC50A },     // 4%-7.99%: Yellow (moderate)
        { :min => 8.0, :max => 12.0, :color => 0xFE5400 },    // 8%-11.99%: Orange (hard)
        { :min => 12.0, :max => 20.0, :color => 0xE52C17 },   // 12%-19.99%: Red (very hard)
        { :min => 20.0, :max => 99.0, :color => 0x941C93 }    // ≥ 20%: Purple (extreme)
    ];
    
    // Supported data types
    static const SUPPORTED_DATA_TYPES = [
        :power,
        :heartRate,
        :speed,
        :cadence,
        :timerTime,
        :distance,
        :elevationGain,
        :calories,
        :normalizedPower,
        :avgNormalizedPower,
        :avgPower,
        :avgSpeed,
        :avgHeartRate,
        :grade
    ];
    
    // Public interface methods
    
    static function getLayoutConfig() {
        return LAYOUT;
    }
    
    static function getBlockConfigs() {
        return BLOCKS;
    }
    
    static function getFTP() {
        return FTP;
    }
    
    static function getMaxHR() {
        return MAX_HR;
    }
    
    static function getLTHR() {
        return LTHR;
    }
    
    static function getPowerZones() {
        return POWER_ZONES;
    }
    
    static function getHRZones() {
        return HR_ZONES;
    }
    
    static function getGradeZones() {
        return GRADE_ZONES;
    }
    
    // Validate configuration
    static function validate() {
        var errors = [];
        
        // Validate block count matches layout configuration
        if (BLOCKS.size() != LAYOUT[:blockCount]) {
            errors.add("Block count mismatch: BLOCKS has " + BLOCKS.size() + 
                      " entries but LAYOUT specifies " + LAYOUT[:blockCount]);
        }
        
        // Validate maximum 2 columns (for readability on small screens)
        if (LAYOUT[:smallBlockCols] > 2) {
            errors.add("Too many columns: " + LAYOUT[:smallBlockCols] + 
                      ". Maximum 2 columns recommended for readability.");
        }
        
        // Validate supported layouts: 5 blocks (2x2) or 7 blocks (3x2)
        var blockCount = LAYOUT[:blockCount];
        var rows = LAYOUT[:smallBlockRows];
        var cols = LAYOUT[:smallBlockCols];
        var isValid5 = (blockCount == 5 && rows == 2 && cols == 2);
        var isValid7 = (blockCount == 7 && rows == 3 && cols == 2);
        
        if (!isValid5 && !isValid7) {
            errors.add("Unsupported layout: " + blockCount + " blocks (" + rows + "x" + cols + 
                      "). Supported: 5 blocks (2x2) or 7 blocks (3x2)");
        }
        
        // Validate all data types are supported
        for (var i = 0; i < BLOCKS.size(); i++) {
            var dataType = BLOCKS[i][:dataType];
            var isSupported = false;
            
            for (var j = 0; j < SUPPORTED_DATA_TYPES.size(); j++) {
                if (SUPPORTED_DATA_TYPES[j] == dataType) {
                    isSupported = true;
                    break;
                }
            }
            
            if (!isSupported) {
                errors.add("Unsupported data type at position " + i + ": " + dataType);
            }
        }
        
        // Validate FTP is positive
        if (FTP <= 0) {
            errors.add("Invalid FTP value: " + FTP + " (must be > 0)");
        }
        
        // Log errors if any
        if (errors.size() > 0) {
            for (var i = 0; i < errors.size(); i++) {
                Toybox.System.println("Config validation error: " + errors[i]);
            }
            return false;
        }
        
        return true;
    }
}