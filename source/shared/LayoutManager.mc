using Toybox.System;

// Layout Manager - Calculates block positions and dimensions
// Handles different layout configurations (4, 5, 6, 8 blocks, etc.)
class LayoutManager {
    
    private var _screenWidth;
    private var _screenHeight;
    private var _layoutConfig;
    private var _blockDimensions;
    
    // Initialize with screen dimensions and layout configuration
    function initialize(screenWidth, screenHeight, layoutConfig) {
        _screenWidth = screenWidth;
        _screenHeight = screenHeight;
        _layoutConfig = layoutConfig;
        _blockDimensions = [];
        
        calculateDimensions();
    }
    
    // Get dimensions for a specific block position
    // Returns: { :x, :y, :width, :height }
    function getBlockDimensions(position) {
        if (position < 0 || position >= _blockDimensions.size()) {
            System.println("LayoutManager: Invalid block position: " + position);
            return { :x => 0, :y => 0, :width => 100, :height => 100 };
        }
        
        return _blockDimensions[position];
    }
    
    // Get all block dimensions as an array
    function getAllBlockDimensions() {
        return _blockDimensions;
    }
    
    // Calculate dimensions for all blocks based on layout configuration
    private function calculateDimensions() {
        var blockCount = _layoutConfig[:blockCount];
        var largeBlockHeight = _layoutConfig[:largeBlockHeight];
        var smallBlockRows = _layoutConfig[:smallBlockRows];
        var smallBlockCols = _layoutConfig[:smallBlockCols];
        
        // Calculate large block dimensions (position 0)
        // Large block occupies full width at the top
        var largeDims = {
            :x => 0,
            :y => 0,
            :width => _screenWidth,
            :height => largeBlockHeight
        };
        _blockDimensions.add(largeDims);
        
        // Calculate small block dimensions
        var remainingHeight = _screenHeight - largeBlockHeight;
        var smallBlockHeight = remainingHeight / smallBlockRows;
        var smallBlockWidth = _screenWidth / smallBlockCols;
        
        // Generate dimensions for each small block
        // Arranged in grid: left-to-right, top-to-bottom
        var position = 1;  // Start after large block
        for (var row = 0; row < smallBlockRows; row++) {
            for (var col = 0; col < smallBlockCols; col++) {
                if (position < blockCount) {
                    var dims = {
                        :x => col * smallBlockWidth,
                        :y => largeBlockHeight + (row * smallBlockHeight),
                        :width => smallBlockWidth,
                        :height => smallBlockHeight
                    };
                    _blockDimensions.add(dims);
                    position++;
                }
            }
        }
        
        // Validate calculated dimensions
        validateDimensions();
    }
    
    // Validate that calculated dimensions are reasonable
    private function validateDimensions() {
        var totalHeight = 0;
        
        for (var i = 0; i < _blockDimensions.size(); i++) {
            var dims = _blockDimensions[i];
            
            // Check for invalid dimensions
            if (dims[:width] <= 0 || dims[:height] <= 0) {
                System.println("LayoutManager: Invalid dimensions at position " + i + 
                             ": width=" + dims[:width] + ", height=" + dims[:height]);
            }
            
            // Check width bounds
            if (dims[:x] + dims[:width] > _screenWidth) {
                System.println("LayoutManager: Block at position " + i + 
                             " exceeds screen width");
            }
            
            // Accumulate height for position 0 (large block)
            if (i == 0) {
                totalHeight = dims[:height];
            }
        }
        
        // Calculate total height including small blocks
        if (_blockDimensions.size() > 1) {
            var smallBlockRows = _layoutConfig[:smallBlockRows];
            var smallBlockHeight = _blockDimensions[1][:height];
            totalHeight += smallBlockRows * smallBlockHeight;
        }
        
        // Warn if total height doesn't match screen height
        if (totalHeight != _screenHeight) {
            System.println("LayoutManager: Total height " + totalHeight + 
                         " does not match screen height " + _screenHeight);
        }
    }
}
