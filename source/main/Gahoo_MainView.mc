using Toybox.Activity;
using Toybox.Graphics;
using Toybox.WatchUi;
using Toybox.System;

class Gahoo_MainView extends WatchUi.DataField {

    // Component instances
    private var _layoutManager;
    private var _dataSource;
    private var _zoneColorManager;
    private var _renderer;
    private var _blockConfigs;

    function initialize() {
        DataField.initialize();
        
        // Validate configuration
        if (!Config.validate()) {
            System.println("Config validation failed, using defaults");
        }
        
        // Initialize DataSource with debug mode from Config
        _dataSource = new DataSource(Config.DEBUG_MODE);
        
        // Initialize ZoneColorManager
        _zoneColorManager = new ZoneColorManager(
            Config.getPowerZones(),
            Config.getHRZones(),
            Config.getGradeZones(),
            Config.getFTP(),
            Config.getMaxHR()
        );
        
        // Load fonts based on layout configuration
        var layoutConfig = Config.getLayoutConfig();
        var blockCount = layoutConfig[:blockCount];
        
        var fontNumbers112, fontNumbers56, fontLetters25, fontDecimals47;
        
        if (blockCount == 5) {
            // Load fonts for 5-block layout
            fontNumbers112 = loadFontWithFallback(
                Rez.Fonts.Numbers124_5, 
                Graphics.FONT_NUMBER_HOT
            );
            fontNumbers56 = loadFontWithFallback(
                Rez.Fonts.Numbers56_5,
                Graphics.FONT_SMALL
            );
            fontLetters25 = loadFontWithFallback(
                Rez.Fonts.Letters33_5,
                Graphics.FONT_SMALL
            );
            fontDecimals47 = loadFontWithFallback(
                Rez.Fonts.Decimals47_5,
                Graphics.FONT_SMALL
            );
        } else {
            // Load fonts for 7-block layout (smaller fonts)
            fontNumbers112 = loadFontWithFallback(
                Rez.Fonts.Numbers105_7,  // Testing 105px instead of 84px
                Graphics.FONT_NUMBER_HOT
            );
            fontNumbers56 = loadFontWithFallback(
                Rez.Fonts.Numbers62_7,   // Testing 62px instead of 42px
                Graphics.FONT_SMALL
            );
            fontLetters25 = loadFontWithFallback(
                Rez.Fonts.Letters26_7,  // Testing 26px instead of 30px
                Graphics.FONT_SMALL
            );
            fontDecimals47 = loadFontWithFallback(
                Rez.Fonts.Decimals35_7,
                Graphics.FONT_SMALL
            );
        }
        
        // Initialize Renderer
        _renderer = new DataFieldRenderer(fontNumbers112, fontNumbers56, fontLetters25, fontDecimals47);
        
        // Store block configurations
        _blockConfigs = Config.getBlockConfigs();
    }
    
    function onLayout(dc) {
        // Initialize layout manager with screen dimensions
        _layoutManager = new LayoutManager(
            dc.getWidth(),
            dc.getHeight(),
            Config.getLayoutConfig()
        );
    }
    
    function compute(info as Activity.Info) {
        // Update data source with latest activity data
        _dataSource.update(info);
    }
    
    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        
        // Render each configured block
        for (var i = 0; i < _blockConfigs.size(); i++) {
            var blockConfig = _blockConfigs[i];
            var dimensions = _layoutManager.getBlockDimensions(i);
            var value = _dataSource.getValue(blockConfig[:dataType]);
            
            // Get speed trend for speed blocks
            var speedTrend = null;
            if (blockConfig[:dataType] == :speed) {
                speedTrend = _dataSource.getSpeedTrend();
            }
            
            // Use placeholder if value is null
            if (value == null) {
                value = "n/a";
            }
            
            if (blockConfig[:isLarge]) {
                // Render large block with zone coloring
                var bgColor = Graphics.COLOR_WHITE;
                if (blockConfig[:zoneColorEnabled]) {
                    var rawValue = _dataSource.getRawValue(blockConfig[:dataType]);
                    if (blockConfig[:dataType] == :power) {
                        bgColor = _zoneColorManager.getPowerColor(rawValue);
                    } else if (blockConfig[:dataType] == :heartRate) {
                        bgColor = _zoneColorManager.getHRColor(rawValue);
                    } else if (blockConfig[:dataType] == :grade) {
                        bgColor = _zoneColorManager.getGradeColor(rawValue);
                    }
                }
                
                // Note: Large grade blocks would need special handling too, but typically
                // grade is used in small blocks. If needed, add renderLargeGradeBlock function
                _renderer.renderLargeBlock(
                    dc, dimensions, blockConfig[:label], value, bgColor
                );
            } else {
                // Render small block
                if (blockConfig[:zoneColorEnabled]) {
                    // Small block with zone coloring
                    var bgColor = Graphics.COLOR_WHITE;
                    var rawValue = _dataSource.getRawValue(blockConfig[:dataType]);
                    if (blockConfig[:dataType] == :power) {
                        bgColor = _zoneColorManager.getPowerColor(rawValue);
                    } else if (blockConfig[:dataType] == :heartRate) {
                        bgColor = _zoneColorManager.getHRColor(rawValue);
                    } else if (blockConfig[:dataType] == :grade) {
                        bgColor = _zoneColorManager.getGradeColor(rawValue);
                    }
                    
                    // Use special grade rendering for grade blocks
                    if (blockConfig[:dataType] == :grade) {
                        _renderer.renderGradeBlock(
                            dc, dimensions, blockConfig[:label], value, bgColor, blockConfig[:position], rawValue
                        );
                    } else {
                        _renderer.renderSmallBlockWithZone(
                            dc, dimensions, blockConfig[:label], value, bgColor, blockConfig[:position], speedTrend
                        );
                    }
                } else {
                    // Regular small block with white background and line
                    _renderer.renderSmallBlock(
                        dc, dimensions, blockConfig[:label], value, speedTrend
                    );
                }
            }
        }
    }
    
    // Helper function to load font with fallback
    private function loadFontWithFallback(resourceId, fallbackFont) {
        try {
            var font = WatchUi.loadResource(resourceId);
            if (font != null) {
                return font;
            }
        } catch (e) {
            System.println("Font load error: " + e.getErrorMessage());
        }
        return fallbackFont;
    }
}
