import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.ActivityMonitor;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.Activity;

class DziubekFaceVenu3SView extends WatchUi.WatchFace {

    const DAY_NAMES = ["Nd", "Pon", "Wt", "Śr", "Czw", "Pt", "Sob"];
    const TURTLE_CHANGE_INTERVAL = 3;
    
    var stepsIcon;
    var heartIcon;
    
    var turtleToShow as WatchUi.BitmapResource or Null; 
    
    var showTurtle = true;
    var lastTurtleChangeTime = 0;
    var turtleBitmaps = [];
    var currentTurtleIndex = 0;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        
        stepsIcon = WatchUi.loadResource(Rez.Drawables.IconBolt);
        heartIcon = WatchUi.loadResource(Rez.Drawables.IconHeart);

        // Load all turtle drawables into an array so we can cycle through them.
        var ids = [
            Rez.Drawables.turtle_1, Rez.Drawables.turtle_2, Rez.Drawables.turtle_3,
            Rez.Drawables.turtle_4, Rez.Drawables.turtle_5, Rez.Drawables.turtle_6,
            Rez.Drawables.turtle_7, Rez.Drawables.turtle_8, Rez.Drawables.turtle_9,
            Rez.Drawables.turtle_10, Rez.Drawables.turtle_11, Rez.Drawables.turtle_12,
            Rez.Drawables.turtle_13, Rez.Drawables.turtle_14, Rez.Drawables.turtle_15,
            Rez.Drawables.turtle_16, Rez.Drawables.turtle_17, Rez.Drawables.turtle_18
        ];
        turtleBitmaps = [];
        for (var i = 0; i < ids.size(); i++) {
            try {
                turtleBitmaps.add(WatchUi.loadResource(ids[i]));
            } catch (ex) {
                // ignore missing resources
            }
        }
        if (turtleBitmaps.size() > 0) {
            currentTurtleIndex = 0;
            turtleToShow = turtleBitmaps[currentTurtleIndex] as WatchUi.BitmapResource;
        } else {
            turtleToShow = null;
        }
        showTurtle = true;
        lastTurtleChangeTime = Time.now().value();
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        // Cycle turtle image every TURTLE_CHANGE_INTERVAL seconds.
        var nowSec = Time.now().value();
        if (showTurtle && turtleBitmaps.size() > 0) {
            var elapsed = nowSec - lastTurtleChangeTime; 
            if (elapsed >= TURTLE_CHANGE_INTERVAL) {
                currentTurtleIndex = (currentTurtleIndex + 1) % turtleBitmaps.size();
                turtleToShow = turtleBitmaps[currentTurtleIndex] as WatchUi.BitmapResource; 
                lastTurtleChangeTime = nowSec;
            }
        }

        // Render the turtle graphic behind the watch text and icons.
        if (showTurtle && turtleToShow != null) {
            var tw = 32;
            var th = 32;
            try {
                if (turtleToShow.getWidth() != null) { tw = turtleToShow.getWidth(); }
                if (turtleToShow.getHeight() != null) { th = turtleToShow.getHeight(); }
            } catch (ex) {

            }
            var tx = centerX - (tw / 2);
            var ty = centerY - (th / 2);
            dc.drawBitmap(tx, ty, turtleToShow);
        }

        var timeFormat = "$1$:$2$";
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        
        if (!System.getDeviceSettings().is24Hour) {
            if (hours > 12) {
                hours = hours - 12;
            }
        } else if (Application.Properties.getValue("UseMilitaryFormat")) {
            timeFormat = "$1$$2$";
            hours = hours.format("%02d");
        }
        var timeString = Lang.format(timeFormat, [hours, clockTime.min.format("%02d")]);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        dc.drawText(centerX, height * 0.15, Graphics.FONT_NUMBER_MEDIUM, timeString,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        var steps = ActivityMonitor.getInfo().steps;
        if (steps == null) { steps = 0; }
        var stepsText = steps.toString();
        var stepsX = width * 0.05; 
        
        dc.drawText(stepsX, centerY, Graphics.FONT_MEDIUM, stepsText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            
        var stepsTextWidth = dc.getTextWidthInPixels(stepsText, Graphics.FONT_MEDIUM);
        var iconStepsX = stepsX + (stepsTextWidth / 2) + 5; 
        var iconStepsY = centerY - 15;
        
        dc.drawBitmap(iconStepsX, iconStepsY, stepsIcon);

        var hr = getHeartRate();
        var hrText = (hr == null) ? "--" : hr.toString();
        var hrX = width * 0.85; 
        
        dc.drawText(hrX, centerY, Graphics.FONT_MEDIUM, hrText,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            
        var hrTextWidth = dc.getTextWidthInPixels(hrText, Graphics.FONT_MEDIUM);
        var iconHrX = hrX + (hrTextWidth / 2) + 5;
        var iconHrY = centerY - 15; 
        
        dc.drawBitmap(iconHrX, iconHrY, heartIcon);

        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT); 
        var dayName = DAY_NAMES[now.day_of_week - 1];
        var dateString = Lang.format("$1$, $2$.$3$", [dayName, now.day, now.month]);

        dc.drawText(centerX, height * 0.90, Graphics.FONT_TINY, dateString,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function getHeartRate() as Number or Null {
        var activityInfo = Activity.getActivityInfo();
        if (activityInfo != null && activityInfo.currentHeartRate != null) {
            return activityInfo.currentHeartRate;
        }
        var hrHistory = ActivityMonitor.getHeartRateHistory(1, true);
        var sample = hrHistory.next();
        if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return sample.heartRate;
        }
        return null;
    }

    function onHide() as Void {
    }
}