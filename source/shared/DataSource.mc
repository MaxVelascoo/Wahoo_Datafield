using Toybox.Activity;

// Data Source - Retrieves and formats activity data
// Abstracts data retrieval from Activity.Info
class DataSource {
    
    private var _activityInfo;
    private var _debugMode;
    
    // Grade calculation buffers (store last 5 readings)
    private var _altitudeBuffer;
    private var _distanceBuffer;
    private var _bufferIndex;
    private var _bufferFilled;
    
    function initialize(debugMode) {
        _activityInfo = null;
        _debugMode = debugMode;
        
        // Initialize grade calculation buffers
        _altitudeBuffer = new [5];
        _distanceBuffer = new [5];
        _bufferIndex = 0;
        _bufferFilled = false;
    }
    
    // Update internal state with latest activity data
    function update(info) {
        _activityInfo = info;
        
        // Update grade calculation buffers
        if (info != null && info.altitude != null && info.elapsedDistance != null) {
            _altitudeBuffer[_bufferIndex] = info.altitude;
            _distanceBuffer[_bufferIndex] = info.elapsedDistance;
            
            _bufferIndex = (_bufferIndex + 1) % 5;
            
            // Mark buffer as filled once we've cycled through all positions
            if (_bufferIndex == 0) {
                _bufferFilled = true;
            }
        }
    }
    
    // Get formatted value for a specific data type
    // Returns formatted string or null if data unavailable
    function getValue(dataType) {
        if (_activityInfo == null) {
            return null;
        }
        
        var rawValue = getRawValue(dataType);
        return formatValue(dataType, rawValue);
    }
    
    // Get raw numeric value for zone calculations
    // Returns number or null if data unavailable
    function getRawValue(dataType) {
        if (_activityInfo == null) {
            return null;
        }
        
        var value = null;
        
        if (dataType == :power) {
            value = _activityInfo.currentPower;
            if (value == null && _debugMode) { 
                value = 194; // Example value for testing
            }
        } else if (dataType == :heartRate) {
            value = _activityInfo.currentHeartRate;
            if (value == null && _debugMode) { 
                value = 149; // Example value for testing
            }
        } else if (dataType == :speed) {
            value = _activityInfo.currentSpeed;
            if (value == null) { 
                value = _debugMode ? 4.17 : 0; // 15 km/h or 0
            }
        } else if (dataType == :cadence) {
            value = _activityInfo.currentCadence;
            if (value == null) { 
                value = _debugMode ? 95 : 0; // Example or 0
            }
        } else if (dataType == :timerTime) {
            value = _activityInfo.timerTime;
            if (_debugMode) { 
                value = 4521000; // Always show 1:15:21 in debug mode
            } else if (value == null) {
                value = 0;
            }
        } else if (dataType == :distance) {
            value = _activityInfo.elapsedDistance;
            if (value == null) { 
                value = _debugMode ? 5000 : 0; // 5.0 km or 0.0 km
            }
        } else if (dataType == :elevationGain) {
            value = _activityInfo.totalAscent;
            if (value == null) { 
                value = _debugMode ? 150 : 0; // 150m or 0m
            }
        } else if (dataType == :calories) {
            value = _activityInfo.calories;
            if (value == null) { 
                value = _debugMode ? 250 : 0; // Example or 0
            }
        } else if (dataType == :normalizedPower) {
            // Normalized Power (current session)
            // Note: Connect IQ doesn't provide NP directly, we'll use averagePower as approximation
            value = _activityInfo.averagePower;
            if (value == null && _debugMode) { 
                value = 165; // Example NP value
            }
        } else if (dataType == :avgNormalizedPower) {
            // Average Normalized Power (same as above for now)
            value = _activityInfo.averagePower;
            if (value == null && _debugMode) { 
                value = 162; // Example avg NP value
            }
        } else if (dataType == :avgPower) {
            // Average Power
            value = _activityInfo.averagePower;
            if (value == null && _debugMode) { 
                value = 158; // Example avg power value
            }
        } else if (dataType == :avgSpeed) {
            // Average Speed
            value = _activityInfo.averageSpeed;
            if (value == null) { 
                value = _debugMode ? 2.78 : 0; // 10 km/h or 0
            }
        } else if (dataType == :avgHeartRate) {
            // Average Heart Rate
            value = _activityInfo.averageHeartRate;
            if (value == null && _debugMode) { 
                value = 142; // Example avg HR value
            }
        } else if (dataType == :grade) {
            // Grade (incline percentage)
            // Calculate based on altitude and distance change over last ~5 seconds
            // This method reduces noise from barometric sensor
            
            if (_debugMode) {
                value = -4; // Example 6.5% grade for testing
            } else if (_bufferFilled && _activityInfo.altitude != null && _activityInfo.elapsedDistance != null) {
                // Get oldest values from buffer (5 readings ago)
                var oldIndex = _bufferIndex; // This is the oldest value after buffer filled
                var oldAltitude = _altitudeBuffer[oldIndex];
                var oldDistance = _distanceBuffer[oldIndex];
                
                // Calculate change over the buffer period
                var altitudeChange = _activityInfo.altitude - oldAltitude;
                var distanceChange = _activityInfo.elapsedDistance - oldDistance;
                
                // Only calculate if we've moved at least 10 meters
                if (distanceChange > 10) {
                    // Grade = (altitude change / distance change) * 100
                    value = (altitudeChange.toFloat() / distanceChange.toFloat()) * 100.0;
                    
                    // Clamp to reasonable values (-25% to +25%)
                    if (value > 25.0) {
                        value = 25.0;
                    } else if (value < -25.0) {
                        value = -25.0;
                    }
                } else {
                    value = 0; // Not enough distance traveled
                }
            } else {
                value = 0; // Buffer not filled yet or no data
            }
        }
        
        return value;
    }
    
    // Format raw value based on data type
    private function formatValue(dataType, rawValue) {
        if (rawValue == null) {
            return null;
        }
        
        if (dataType == :power) {
            // Power: integer watts
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
            
        } else if (dataType == :heartRate) {
            // Heart rate: integer bpm
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
            
        } else if (dataType == :speed) {
            // Speed: convert m/s to km/h with decimal
            // Format as "12#3" where # will be detected and 3 rendered smaller
            return formatSpeedWithDecimal(rawValue);
            
        } else if (dataType == :cadence) {
            // Cadence: integer rpm
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
            
        } else if (dataType == :timerTime) {
            // Timer time: H:MM:SS or M:SS (moving time, pauses when activity is paused)
            return formatTime(rawValue);
            
        } else if (dataType == :distance) {
            // Distance: convert meters to kilometers with decimal
            // Format as "12#3" where # will be detected and 3 rendered smaller
            var km = rawValue / 1000.0;
            var kmInt = km.toNumber();
            var kmDec = ((km - kmInt) * 10).toNumber();
            return kmInt.format("%d") + "#" + kmDec.format("%d");
            
        } else if (dataType == :elevationGain) {
            // Elevation gain: integer meters
            var intValue = rawValue.toNumber();
            if (intValue < 0) {
                intValue = 0;  // No mostrar desniveles negativos
            }
            return intValue.format("%d");
            
        } else if (dataType == :calories) {
            // Calories: integer
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
        } else if (dataType == :normalizedPower) {
            // Normalized Power: integer watts
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
        } else if (dataType == :avgNormalizedPower) {
            // Average Normalized Power: integer watts
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
        } else if (dataType == :avgPower) {
            // Average Power: integer watts
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
        } else if (dataType == :avgSpeed) {
            // Average Speed: convert m/s to km/h with decimal
            // Format as "12#3" where # will be detected and 3 rendered smaller
            return formatSpeedWithDecimal(rawValue);
        } else if (dataType == :avgHeartRate) {
            // Average Heart Rate: integer bpm
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
        } else if (dataType == :grade) {
            // Grade: percentage as integer only
            var intValue = rawValue.toNumber();
            return intValue.format("%d");
        }
        
        return null;
    }
    
    // Format speed from m/s to km/h (integer)
    private function formatSpeed(metersPerSecond) {
        if (metersPerSecond == null) {
            return null;
        }
        
        // Convert m/s to km/h: multiply by 3.6
        var kmh = (metersPerSecond * 3.6).toNumber();
        return kmh.format("%d");
    }
    
    // Format speed from m/s to km/h with decimal (like distance format)
    private function formatSpeedWithDecimal(metersPerSecond) {
        if (metersPerSecond == null) {
            return null;
        }
        
        // Convert m/s to km/h: multiply by 3.6
        var kmh = metersPerSecond * 3.6;
        var kmhInt = kmh.toNumber();
        var kmhDec = ((kmh - kmhInt) * 10).toNumber();
        return kmhInt.format("%d") + "#" + kmhDec.format("%d");
    }
    
    // Get speed trend indicator (for triangle arrow)
    // Returns: 1 = up (current > average), -1 = down (current < average), 0 = equal/no data
    function getSpeedTrend() {
        if (_activityInfo == null) {
            return 0;
        }
        
        var currentSpeed = _activityInfo.currentSpeed;
        var avgSpeed = _activityInfo.averageSpeed;
        
        // Use debug values if no real data
        if (_debugMode) {
            if (currentSpeed == null) { currentSpeed = 4.17; } // 15 km/h (más rápido)
            if (avgSpeed == null) { avgSpeed = 2.78; } // 10 km/h (media)
        }
        
        if (currentSpeed == null || avgSpeed == null) {
            return 0; // No data available
        }
        
        // Compare with small threshold to avoid flickering
        var threshold = 0.1; // 0.1 m/s = 0.36 km/h
        
        if (currentSpeed > (avgSpeed + threshold)) {
            return 1; // Current speed is higher (triangle up)
        } else if (currentSpeed < (avgSpeed - threshold)) {
            return -1; // Current speed is lower (triangle down)
        } else {
            return 0; // Speeds are similar (no triangle)
        }
    }
    
    // Format elapsed time from milliseconds to H:MM:SS or M:SS
    private function formatTime(milliseconds) {
        if (milliseconds == null) {
            return null;
        }
        
        // Convert milliseconds to seconds
        var totalSecs = milliseconds / 1000;
        
        // Calculate hours, minutes, seconds
        var hours = totalSecs / 3600;
        var mins = (totalSecs % 3600) / 60;
        var secs = totalSecs % 60;
        
        // Always use # to separate seconds so they render with decimals35 font (elevated)
        if (hours > 0) {
            // H:MM#SS - colon between hours and minutes, # before seconds
            return hours.format("%d") + ":" + 
                   mins.format("%02d") + "#" + 
                   secs.format("%02d");
        } else {
            // M#SS
            return mins.format("%d") + "#" + 
                   secs.format("%02d");
        }
    }
}
