using Toybox.Graphics;
using Toybox.System;

// Zone Color Manager - Calculates zone-based background colors
// Supports both power zones (FTP-based) and heart rate zones
class ZoneColorManager {
    
    private var _powerZones;
    private var _hrZones;
    private var _gradeZones;
    private var _ftp;
    private var _maxHR;
    
    // Initialize with zone configurations and thresholds
    function initialize(powerZones, hrZones, gradeZones, ftp, maxHR) {
        _powerZones = powerZones;
        _hrZones = hrZones;
        _gradeZones = gradeZones;
        _ftp = ftp;
        _maxHR = maxHR;
    }
    
    // Get color for power value based on FTP zones
    // Returns zone color or gray if value is null (to show "n/a" with background)
    function getPowerColor(currentPower) {
        if (currentPower == null || _ftp == null || _ftp == 0) {
            return 0x9B9B9B;  // Gray background for "n/a"
        }
        
        return getZoneColor(currentPower, _ftp, _powerZones);
    }
    
    // Get color for heart rate value based on HR zones
    // Returns zone color or gray if value is null (to show "n/a" with background)
    function getHRColor(currentHR) {
        if (currentHR == null || _hrZones == null || _maxHR == null || _maxHR == 0) {
            return 0x9B9B9B;  // Gray background for "n/a"
        }
        
        return getZoneColor(currentHR, _maxHR, _hrZones);
    }
    
    // Get color for grade value based on grade zones
    // Returns zone color based on percentage value (no threshold needed)
    function getGradeColor(currentGrade) {
        if (currentGrade == null || _gradeZones == null) {
            return Graphics.COLOR_WHITE;  // White background if no data
        }
        
        // Grade zones use absolute percentage values, not relative to threshold
        return getGradeZoneColor(currentGrade, _gradeZones);
    }
    
    // Private helper: Calculate zone color based on value, threshold, and zones
    // Algorithm: Calculate percentage (value / threshold), find matching zone
    private function getZoneColor(value, threshold, zones) {
        if (value == null || threshold == null || threshold == 0 || zones == null) {
            return Graphics.COLOR_WHITE;
        }
        
        var percentage = value.toFloat() / threshold.toFloat();
        
        // Find the zone where percentage falls within min/max range
        for (var i = 0; i < zones.size(); i++) {
            var zone = zones[i];
            if (percentage >= zone[:min] && percentage < zone[:max]) {
                return zone[:color];
            }
        }
        
        // No zone matched, return white
        return Graphics.COLOR_WHITE;
    }
    
    // Private helper: Calculate grade zone color based on absolute percentage value
    // Algorithm: Find zone where grade percentage falls within min/max range
    private function getGradeZoneColor(gradeValue, zones) {
        if (gradeValue == null || zones == null) {
            return Graphics.COLOR_WHITE;
        }
        
        // Find the zone where grade falls within min/max range
        for (var i = 0; i < zones.size(); i++) {
            var zone = zones[i];
            if (gradeValue >= zone[:min] && gradeValue < zone[:max]) {
                return zone[:color];
            }
        }
        
        // No zone matched, return white
        return Graphics.COLOR_WHITE;
    }
}
