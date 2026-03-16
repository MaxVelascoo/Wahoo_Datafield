using Toybox.Graphics;

// Data Field Renderer - Renders individual data blocks with appropriate styling
// Handles both large blocks (with zone coloring) and small blocks (white background)
class DataFieldRenderer {
    
    private var _fontNumbers112;
    private var _fontNumbers56;
    private var _fontLetters25;
    private var _fontDecimals47;
    
    // Initialize with custom fonts
    function initialize(fontNumbers112, fontNumbers56, fontLetters25, fontDecimals47) {
        _fontNumbers112 = fontNumbers112;
        _fontNumbers56 = fontNumbers56;
        _fontLetters25 = fontLetters25;
        _fontDecimals47 = fontDecimals47;
    }
    
    // Render a large block with zone-based background color
    // Large block: full width at top, uses Numbers112 font for value
    function renderLargeBlock(dc, dimensions, label, value, backgroundColor) {
        var x = dimensions[:x];
        var y = dimensions[:y];
        var w = dimensions[:width];
        var h = dimensions[:height];
        
        // Draw background with zone color
        dc.setColor(backgroundColor, backgroundColor);
        dc.fillRectangle(x, y, w, h);
        
        // Draw label in white (5px higher)
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            x + w - 5,              // 5px from right edge
            y + 1,                  // 1px from top (was y + 6, now -5px = y + 1)
            _fontLetters25,
            label,
            Graphics.TEXT_JUSTIFY_RIGHT
        );
        
        // Draw value in white
        // Check if value is null (show "n/a" with numbers font)
        if (value.equals("n/a")) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            // Use smaller numbers font for "n/a" since large font doesn't have letters
            var fontHeight = dc.getFontHeight(_fontNumbers56);
            var valueY = y + h - fontHeight - 20 + 15;  // +15px to move down
            dc.drawText(
                x + w - 10,
                valueY,
                _fontNumbers56,
                "n/a",
                Graphics.TEXT_JUSTIFY_RIGHT
            );
        } else {
            // Numbers112: height=78px with yoffset=28px (for some chars) or yoffset=6px (for others)
            // Total visual height ~106px. Position so visible bottom edge is 6px from block bottom
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            var valueY = y + h - 106 + 13;
            dc.drawText(
                x + w - 10,
                valueY,
                _fontNumbers112,
                value,
                Graphics.TEXT_JUSTIFY_RIGHT
            );
        }
    }
    
    // Render a small block with zone-based background color (like large block but smaller)
    // Small block with zone coloring: no horizontal line, colored background
    // For heart rate block (position 1), no top separation to connect with power block
    function renderSmallBlockWithZone(dc, dimensions, label, value, backgroundColor, blockPosition, speedTrend) {
        var x = dimensions[:x];
        var y = dimensions[:y];
        var w = dimensions[:width];
        var h = dimensions[:height];
        
        // Only add white separation strip if NOT the heart rate block (position 1)
        // Heart rate block should connect directly to power block above
        if (blockPosition != 1) {
            // Fill the top 2px with white (separation strip)
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
            dc.fillRectangle(x, y, w, 2);
            
            // Draw background with zone color (2px smaller from top)
            dc.setColor(backgroundColor, backgroundColor);
            dc.fillRectangle(x, y + 2, w, h - 2);
        } else {
            // Heart rate block: no separation, full height background
            dc.setColor(backgroundColor, backgroundColor);
            dc.fillRectangle(x, y, w, h);
        }
        
        // Draw label in white (no horizontal line)
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        
        // Draw speed trend triangle if provided
        if (speedTrend != null && speedTrend != 0) {
            drawSpeedTriangle(dc, x, y, speedTrend, false); // false = zone background (not white)
        }
        
        dc.drawText(
            x + w - 5,              // 5px from right edge
            y,                      // At the top of the original block
            _fontLetters25,
            label,
            Graphics.TEXT_JUSTIFY_RIGHT
        );
        
        // Check if value contains # (decimal format like "12#3" without comma)
        var hashIndex = value.find("#");
        if (hashIndex != null) {
            // Split into integer and decimal parts
            var intPart = value.substring(0, hashIndex);
            var decPart = value.substring(hashIndex + 1, value.length());
            
            // Draw integer part with Numbers56/Numbers42 in white
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            var fontHeight = dc.getFontHeight(_fontNumbers56);
            
            // Adjust Y position based on whether there's a separation strip
            var adjustedH = (blockPosition != 1) ? h - 2 : h;
            var valueY = y + adjustedH - fontHeight - 8 + 17;  // +17px to move numbers down
            
            // Calculate width of decimal part to reserve proper space
            var decWidth = dc.getTextWidthInPixels(decPart, _fontDecimals47);
            
            // Draw integer part - flush against the decimal part with no extra gap
            dc.drawText(
                x + w - 5 - decWidth,
                valueY,
                _fontNumbers56,
                intPart,
                Graphics.TEXT_JUSTIFY_RIGHT
            );
            
            // Draw decimal part with Decimals47/Decimals35 font (elevated, no comma) in white
            // Time fields have 2-digit decPart (seconds), others have 1 digit
            var isTimeField = (decPart.length() == 2);
            var decY = isTimeField ? valueY - 2 : valueY - 5;
            dc.drawText(
                x + w - 5,
                decY,
                _fontDecimals47,
                decPart,  // Just the number, no comma
                Graphics.TEXT_JUSTIFY_RIGHT
            );
        } else {
            // Normal rendering without decimal, white text
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            
            if (value.equals("n/a")) {
                // Use numbers font for "n/a" (numbers42px for layout 7, numbers56px for layout 5)
                var fontHeight = dc.getFontHeight(_fontNumbers56);
                
                // Adjust Y position based on whether there's a separation strip
                var adjustedH = (blockPosition != 1) ? h - 2 : h;
                var valueY = y + adjustedH - fontHeight - 8 + 17 - 10;  // -7px to move up
                dc.drawText(
                    x + w - 5,
                    valueY,
                    _fontNumbers56,
                    "n/a",
                    Graphics.TEXT_JUSTIFY_RIGHT
                );
            } else {
                // Use numbers font for actual values
                var fontHeight = dc.getFontHeight(_fontNumbers56);
                
                // Adjust Y position based on whether there's a separation strip
                var adjustedH = (blockPosition != 1) ? h - 2 : h;
                var valueY = y + adjustedH - fontHeight - 8 + 17;  // +17px to move numbers down
                dc.drawText(
                    x + w - 5,
                    valueY,
                    _fontNumbers56,
                    value,
                    Graphics.TEXT_JUSTIFY_RIGHT
                );
            }
        }
    }
    
    // Render a small block with white background and horizontal line
    // Small block: grid arrangement, uses Numbers56 font for value
    function renderSmallBlock(dc, dimensions, label, value, speedTrend) {
        var x = dimensions[:x];
        var y = dimensions[:y];
        var w = dimensions[:width];
        var h = dimensions[:height];
        
        // Draw white background
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
        dc.fillRectangle(x, y, w, h);
        
        // Draw horizontal black line
        // 111px wide from right edge, 1px thick, 2px from bottom
        var lineWidth = 111;
        var lineX = x + w - lineWidth;
        var lineY = y + h - 2;
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.fillRectangle(lineX, lineY, lineWidth, 1);
        
        // Draw label in black
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        
        // Draw speed trend triangle if provided
        if (speedTrend != null && speedTrend != 0) {
            drawSpeedTriangle(dc, x, y, speedTrend, true); // true = white background
        }
        
        dc.drawText(
            x + w - 5,              // 5px from right edge
            y - 2,                  // Adjusted -2px from original y + 6
            _fontLetters25,
            label,
            Graphics.TEXT_JUSTIFY_RIGHT
        );
        
        // Check if value contains # (decimal format like "12#3" without comma)
        var hashIndex = value.find("#");
        if (hashIndex != null) {
            // Split into integer and decimal parts
            var intPart = value.substring(0, hashIndex);
            var decPart = value.substring(hashIndex + 1, value.length());
            
            // Draw integer part with Numbers56/Numbers42
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            var fontHeight = dc.getFontHeight(_fontNumbers56);
            var valueY = lineY + 9 - fontHeight;
            
            // Calculate width of decimal part to reserve proper space
            var decWidth = dc.getTextWidthInPixels(decPart, _fontDecimals47);
            
            // Draw integer part - flush against the decimal part with no extra gap
            dc.drawText(
                x + w - 5 - decWidth,
                valueY,
                _fontNumbers56,
                intPart,
                Graphics.TEXT_JUSTIFY_RIGHT
            );
            
            // Draw decimal part with Decimals47/Decimals35 font (elevated, no comma)
            // Time fields have 2-digit decPart (seconds), others have 1 digit
            var isTimeField = (decPart.length() == 2);
            var decY = isTimeField ? valueY - 2 : valueY - 5;
            dc.drawText(
                x + w - 5,
                decY,
                _fontDecimals47,
                decPart,  // Just the number, no comma
                Graphics.TEXT_JUSTIFY_RIGHT
            );
        } else {
            // Normal rendering without decimal
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            var fontHeight = dc.getFontHeight(_fontNumbers56);
            var valueY = lineY + 9 - fontHeight;
            dc.drawText(
                x + w - 5,
                valueY,
                _fontNumbers56,
                value,
                Graphics.TEXT_JUSTIFY_RIGHT
            );
        }
    }
    
    // Draw speed trend triangle
    // speedTrend: 1 = up triangle, -1 = down triangle
    private function drawSpeedTriangle(dc, blockX, blockY, speedTrend, isWhiteBackground) {
        // Triangle proportions based on your specs: 34:23:15 (horizontal:diagonal:vertical)
        // Scaling up for better visibility: base=12px, height=9px (maintaining 34:15 ratio)
        var triangleBase = 31; // Horizontal width (increased from 8px)
        var triangleHeight = 14; // Vertical height (increased from 6px)
        var triangleX = blockX + 44; // 25px from left edge (moved more to the right)
        var triangleY = blockY + 10; // 10px from top edge of block
        
        // Set color based on background
        if (isWhiteBackground) {
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        } else {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        }
        
        if (speedTrend == 1) {
            // Up triangle (current speed > average)
            // Points: bottom-left, bottom-right, top-center
            var points = [
                [triangleX - triangleBase/2, triangleY + triangleHeight/2],  // bottom-left
                [triangleX + triangleBase/2, triangleY + triangleHeight/2],  // bottom-right
                [triangleX, triangleY - triangleHeight/2]                    // top-center
            ];
            dc.fillPolygon(points);
            
        } else if (speedTrend == -1) {
            // Down triangle (current speed < average)
            // Points: top-left, top-right, bottom-center
            var points = [
                [triangleX - triangleBase/2, triangleY - triangleHeight/2],  // top-left
                [triangleX + triangleBase/2, triangleY - triangleHeight/2],  // top-right
                [triangleX, triangleY + triangleHeight/2]                    // bottom-center
            ];
            dc.fillPolygon(points);
        }
    }
    
    // Render a grade block with slope shape instead of rectangle
    // The slope gets steeper based on the grade zone (more pronounced for higher grades)
    function renderGradeBlock(dc, dimensions, label, value, backgroundColor, blockPosition, gradeValue) {
        var x = dimensions[:x];
        var y = dimensions[:y];
        var w = dimensions[:width];
        var h = dimensions[:height];
        
        // Calculate slope steepness based on grade value
        var slopeHeight = calculateSlopeHeight(gradeValue, h);
        
        // Only add white separation strip if NOT the heart rate block (position 1)
        if (blockPosition != 1) {
            // Fill the top 2px with white (separation strip)
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
            dc.fillRectangle(x, y, w, 2);
            
            // Draw slope shape with zone color (2px smaller from top)
            drawSlopeShape(dc, x, y + 2, w, h - 2, backgroundColor, slopeHeight, gradeValue);
        } else {
            // Heart rate block: no separation, full height background
            drawSlopeShape(dc, x, y, w, h, backgroundColor, slopeHeight, gradeValue);
        }
        
        // Draw label in BLACK (same as numbers for consistency)
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.drawText(
            x + w - 5,              // 5px from right edge
            y - 2,                  // 2px higher (moved up)
            _fontLetters25,
            label,
            Graphics.TEXT_JUSTIFY_RIGHT
        );
        
        // Draw value in BLACK (since background is mostly white now)
        var hashIndex = value.find("#");
        if (hashIndex != null) {
            // Split into integer and decimal parts
            var intPart = value.substring(0, hashIndex);
            var decPart = value.substring(hashIndex + 1, value.length());
            
            // Draw integer part with Numbers56 in BLACK
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            var fontHeight = dc.getFontHeight(_fontNumbers56);
            
            // Adjust Y position based on whether there's a separation strip
            var adjustedH = (blockPosition != 1) ? h - 2 : h;
            var valueY = y + adjustedH - fontHeight - 8 + 17;  // +17px to move numbers down
            
            // Calculate width of decimal part to reserve proper space
            var decWidth = dc.getTextWidthInPixels(decPart, _fontDecimals47);
            
            // Draw integer part
            dc.drawText(
                x + w - 5 - decWidth - 5,  // Reserve space for decimal part + 5px margin
                valueY,
                _fontNumbers56,
                intPart,
                Graphics.TEXT_JUSTIFY_RIGHT
            );
            
            // Draw decimal part with Decimals47 font (elevated) in BLACK
            var decY = valueY - 5;  // Elevate 5px to position it higher
            dc.drawText(
                x + w - 5,
                decY,
                _fontDecimals47,
                decPart,  // Just the number, no comma
                Graphics.TEXT_JUSTIFY_RIGHT
            );
        } else {
            // Normal rendering without decimal, BLACK text
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
            
            if (value.equals("n/a")) {
                var fontHeight = dc.getFontHeight(_fontNumbers56);
                var adjustedH = (blockPosition != 1) ? h - 2 : h;
                var valueY = y + adjustedH - fontHeight - 8 + 17 - 10;  // -7px to move up
                dc.drawText(
                    x + w - 5,
                    valueY,
                    _fontNumbers56,
                    "n/a",
                    Graphics.TEXT_JUSTIFY_RIGHT
                );
            } else {
                var fontHeight = dc.getFontHeight(_fontNumbers56);
                var adjustedH = (blockPosition != 1) ? h - 2 : h;
                var valueY = y + adjustedH - fontHeight - 8 + 17;  // +17px to move numbers down
                dc.drawText(
                    x + w - 5,
                    valueY,
                    _fontNumbers56,
                    value,
                    Graphics.TEXT_JUSTIFY_RIGHT
                );
            }
        }
    }
    
    // Calculate slope height based on grade value
    // Returns the height offset for the slope (0 = flat, higher = steeper)
    private function calculateSlopeHeight(gradeValue, blockHeight) {
        if (gradeValue == null) {
            return 0; // Flat if no data
        }
        
        var absGrade = gradeValue;
        if (absGrade < 0) { absGrade = -absGrade; } // Use absolute value
        
        // Map grade ranges to slope heights (as percentage of block height)
        // More subtle slopes that better represent real gradients
        var slopePercent = 0;
        
        if (absGrade < 0.5) {
            slopePercent = 0.02;      // Almost flat (2%)
        } else if (absGrade < 4.0) {
            slopePercent = 0.08;      // Gentle slope (8%) - for 0.5%-3.99%
        } else if (absGrade < 8.0) {
            slopePercent = 0.10;      // Moderate slope (15%) - for 4%-7.99% (6% grade)
        } else if (absGrade < 12.0) {
            slopePercent = 0.25;      // Steep slope (25%) - for 8%-11.99%
        } else if (absGrade < 20.0) {
            slopePercent = 0.30;      // Very steep (35%) - for 12%-19.99%
        } else {
            slopePercent = 0.35;      // Extreme slope (45%) - for ≥20%
        }
        
        return (blockHeight * slopePercent).toNumber();
    }
    
    // Draw the slope shape using a polygon
    // Bottom is flat, top has slope based on slopeHeight
    // Draw slope shape for grade blocks
    // Bottom is flat, top has slope based on slopeHeight
    // First fill the entire area with white, then draw the colored slope
    // If gradeValue is negative, slope goes down (left higher, right lower)
    private function drawSlopeShape(dc, x, y, w, h, color, slopeHeight, gradeValue) {
        // First, fill the entire block area with white background
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_WHITE);
        dc.fillRectangle(x, y, w, h);
        
        // Then draw the slope shape with the zone color
        dc.setColor(color, color);
        
        // Create trapezoid with slope effect:
        // - Base: completely flat at bottom
        // - Sides: vertical 
        // - Top: sloped based on grade direction
        // - Left edge: aligned with horizontal line start of other right-column fields
        
        var lineWidth = 111;                           // Same as horizontal line in other fields
        var leftX = x + w - lineWidth;                 // Left edge aligned with line start
        
        var bottomY = y + h;                           // Base level (bottom of block)
        
        var topLeftY;
        var topRightY;
        
        if (gradeValue != null && gradeValue < 0) {
            // Negative grade: slope goes down (left higher, right lower)
            topLeftY = y + h - (h * 0.3) - slopeHeight;  // Left top (higher)
            topRightY = y + h - (h * 0.3);               // Right top (lower)
        } else {
            // Positive grade: slope goes up (left lower, right higher)
            topLeftY = y + h - (h * 0.3);                // Left top (lower)
            topRightY = y + h - (h * 0.3) - slopeHeight; // Right top (higher)
        }
        
        var points = [
            [leftX, bottomY],       // bottom-left (aligned with line start)
            [x + w, bottomY],       // bottom-right (full width)
            [x + w, topRightY],     // top-right
            [leftX, topLeftY]       // top-left (aligned with line start)
        ];
        
        dc.fillPolygon(points);
    }
}
