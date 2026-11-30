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
    const TURTLE_CHANGE_INTERVAL = 6000;
    const SAFARI = true;
    
    const PERIOD_MORNING = 0;
    const PERIOD_AFTERNOON = 1;
    const PERIOD_EVENING = 2;
    const PERIOD_NIGHT = 3;
    
    var stepsIcon;
    var heartIcon;
    var stepsIconWidth = 24;
    var heartIconWidth = 24;
    
    var turtleToShow as WatchUi.BitmapResource or Null; 
    
    var showTurtle = true;
    var lastTurtleChangeTime = 0;
    
    var morningIds = [];
    var afternoonIds = [];
    var eveningIds = [];
    var nightIds = [];
    
    var turtleBitmaps = [];
    var currentTurtleIndex = 0;
    var currentPeriod = -1;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        
        stepsIcon = WatchUi.loadResource(Rez.Drawables.IconShoes);
        heartIcon = WatchUi.loadResource(Rez.Drawables.IconHeart);
        stepsIconWidth = stepsIcon.getWidth();
        heartIconWidth = heartIcon.getWidth();
        
        if (SAFARI) {
            morningIds = [
                Rez.Drawables.turtle_safari_morning_1,
                Rez.Drawables.turtle_safari_morning_2,
                Rez.Drawables.turtle_safari_morning_3,
                Rez.Drawables.turtle_safari_morning_4
            ];

            afternoonIds = [
                Rez.Drawables.turtle_safari_afternoon_1,
                Rez.Drawables.turtle_safari_afternoon_2,
                Rez.Drawables.turtle_safari_afternoon_3,
                Rez.Drawables.turtle_safari_afternoon_4,
                Rez.Drawables.turtle_safari_afternoon_5
            ];

            eveningIds = [
                Rez.Drawables.turtle_safari_evening_1,
                Rez.Drawables.turtle_safari_evening_2,
                Rez.Drawables.turtle_safari_evening_3
            ];

            nightIds = [
                Rez.Drawables.turtle_safari_night_1,
                Rez.Drawables.turtle_safari_night_2,
                Rez.Drawables.turtle_safari_night_3
            ];
        } else {
            morningIds = [
                Rez.Drawables.turtle_morning_1,
                Rez.Drawables.turtle_morning_2,
                Rez.Drawables.turtle_morning_3,
                Rez.Drawables.turtle_morning_4
            ];

            afternoonIds = [
                Rez.Drawables.turtle_afternoon_1,
                Rez.Drawables.turtle_afternoon_2,
                Rez.Drawables.turtle_afternoon_3,
                Rez.Drawables.turtle_afternoon_4,
                Rez.Drawables.turtle_afternoon_5,
                Rez.Drawables.turtle_afternoon_6
            ];

            eveningIds = [
                Rez.Drawables.turtle_evening_1,
                Rez.Drawables.turtle_evening_2,
                Rez.Drawables.turtle_evening_3,
                Rez.Drawables.turtle_evening_4
            ];

            nightIds = [
                Rez.Drawables.turtle_night_1
            ];
        }

        showTurtle = true;
        lastTurtleChangeTime = Time.now().value();
        
        var clockTime = System.getClockTime();
        checkAndUpdatePeriod(clockTime.hour);
    }

    function checkAndUpdatePeriod(hour as Number) as Void {
        var newPeriod = PERIOD_NIGHT; // Domyślnie noc
        
        if (hour >= 6 && hour < 12) {
            newPeriod = PERIOD_MORNING;       // 6:00 - 11:59 - MORNING
        } else if (hour >= 12 && hour < 18) {
            newPeriod = PERIOD_AFTERNOON;     // 12:00 - 17:59 - AFTERNOON
        } else if (hour >= 18 && hour < 22) {
            newPeriod = PERIOD_EVENING;       // 18:00 - 21:59 - EVENING
        } else {
            newPeriod = PERIOD_NIGHT;         // 22:00 - 5:59 - NIGHT
        }

        if (newPeriod != currentPeriod) {
            currentPeriod = newPeriod;
            
            var idsToLoad = [];
            if (currentPeriod == PERIOD_MORNING) { idsToLoad = morningIds; }
            else if (currentPeriod == PERIOD_AFTERNOON) { idsToLoad = afternoonIds; }
            else if (currentPeriod == PERIOD_EVENING) { idsToLoad = eveningIds; }
            else { idsToLoad = nightIds; }

            turtleBitmaps = []; 
            
            for (var i = 0; i < idsToLoad.size(); i++) {
                try {
                    turtleBitmaps.add(WatchUi.loadResource(idsToLoad[i]));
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
            lastTurtleChangeTime = Time.now().value();
        }
    }

    function changeTurtle() as Void {
        if (turtleBitmaps.size() > 0) {
            currentTurtleIndex = (currentTurtleIndex + 1) % turtleBitmaps.size();
            turtleToShow = turtleBitmaps[currentTurtleIndex] as WatchUi.BitmapResource; 
            lastTurtleChangeTime = Time.now().value();
        }
    }

    function onExitSleep() as Void {
        changeTurtle();
    }

    function onEnterSleep() as Void {
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        View.onUpdate(dc);

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;
        
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        
        checkAndUpdatePeriod(hours);

        var nowSec = Time.now().value();
        if (showTurtle && turtleBitmaps.size() > 0) {
            var elapsed = nowSec - lastTurtleChangeTime; 
            if (elapsed >= TURTLE_CHANGE_INTERVAL) {
                changeTurtle();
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

        var iconStepsX = width * 0.05;
        var iconStepsY = centerY - 15;
        dc.drawBitmap(iconStepsX, iconStepsY, stepsIcon);

        var stepsTextX = iconStepsX + stepsIconWidth + 6;
        dc.drawText(stepsTextX, centerY, Graphics.FONT_MEDIUM, stepsText,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);

        var hr = getHeartRate();
        var hrText = (hr == null) ? "--" : hr.toString();

        var iconHrX = (width * 0.95) - heartIconWidth;
        var iconHrY = centerY - 15;
        dc.drawBitmap(iconHrX, iconHrY, heartIcon);

        var hrTextX = iconHrX - 6;
        dc.drawText(hrTextX, centerY, Graphics.FONT_MEDIUM, hrText,
            Graphics.TEXT_JUSTIFY_RIGHT | Graphics.TEXT_JUSTIFY_VCENTER);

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