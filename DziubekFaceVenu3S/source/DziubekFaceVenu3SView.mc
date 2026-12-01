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
    const DAY_NAMES = [
        "Nd", "Pon", "Wt", "Śr", "Czw", "Pt", "Sob"
    ];

    const TURTLE_CHANGE_INTERVAL = 600; // 10 minutes

    // Available turtle themes.
    const THEME_DEFAULT = 0;
    const THEME_SAFARI = 1;
    const THEME_WINTER = 2;

    // Select the active turtle theme.
    const TURTLE_THEME = THEME_WINTER;

    // Available time periods.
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

    // Resource IDs for each time period.
    var morningIds = [];
    var afternoonIds = [];
    var eveningIds = [];
    var nightIds = [];

    // Resource IDs for the currently active time period.
    var activeTurtleIds = [];

    var currentTurtleIndex = 0;
    var currentPeriod = -1;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {

        setLayout(Rez.Layouts.WatchFace(dc));

        // Load activity icons.
        stepsIcon = WatchUi.loadResource(
            Rez.Drawables.IconShoes
        );

        heartIcon = WatchUi.loadResource(
            Rez.Drawables.IconHeart
        );

        stepsIconWidth = stepsIcon.getWidth();
        heartIconWidth = heartIcon.getWidth();

        // Load resource IDs for the selected theme.
        loadThemeResources();

        // Reset turtle state.
        showTurtle = true;
        turtleToShow = null;

        currentPeriod = -1;
        currentTurtleIndex = 0;
        lastTurtleChangeTime = Time.now().value();

        // Initialize the current time period.
        var clockTime = System.getClockTime();

        checkAndUpdatePeriod(clockTime.hour);
    }

    function loadThemeResources() as Void {

        switch (TURTLE_THEME) {
            case THEME_SAFARI:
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
                break;

            case THEME_WINTER:
                morningIds = [
                    Rez.Drawables.turtle_winter_morning_1,
                    Rez.Drawables.turtle_winter_morning_2,
                    Rez.Drawables.turtle_winter_morning_3,
                    Rez.Drawables.turtle_winter_morning_4,
                    Rez.Drawables.turtle_winter_morning_5,
                    Rez.Drawables.turtle_winter_morning_6,
                    Rez.Drawables.turtle_winter_morning_7
                ];
                afternoonIds = [
                    Rez.Drawables.turtle_winter_afternoon_1,
                    Rez.Drawables.turtle_winter_afternoon_2,
                    Rez.Drawables.turtle_winter_afternoon_3,
                    Rez.Drawables.turtle_winter_afternoon_4,
                    Rez.Drawables.turtle_winter_afternoon_5,
                    Rez.Drawables.turtle_winter_afternoon_6,
                    Rez.Drawables.turtle_winter_afternoon_7,
                    Rez.Drawables.turtle_winter_afternoon_8,
                    Rez.Drawables.turtle_winter_afternoon_9
                ];
                eveningIds = [
                    Rez.Drawables.turtle_winter_evening_1,
                    Rez.Drawables.turtle_winter_evening_2,
                    Rez.Drawables.turtle_winter_evening_3,
                    Rez.Drawables.turtle_winter_evening_4,
                    Rez.Drawables.turtle_winter_evening_5,
                    Rez.Drawables.turtle_winter_evening_6,
                    Rez.Drawables.turtle_winter_evening_7,
                    Rez.Drawables.turtle_winter_evening_8,
                    Rez.Drawables.turtle_winter_evening_9
                ];
                nightIds = [
                    Rez.Drawables.turtle_winter_night_1,
                    Rez.Drawables.turtle_winter_night_2,
                    Rez.Drawables.turtle_winter_night_3,
                    Rez.Drawables.turtle_winter_night_4,
                    Rez.Drawables.turtle_winter_night_5,
                    Rez.Drawables.turtle_winter_night_6,
                    Rez.Drawables.turtle_winter_night_7,
                    Rez.Drawables.turtle_winter_night_8,
                    Rez.Drawables.turtle_winter_night_9
                ];
                break;

            case THEME_DEFAULT:
            default:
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
                break;
        }
    }

    function checkAndUpdatePeriod(hour as Number) as Void {

        var newPeriod = PERIOD_NIGHT;

        // Determine the current time period.
        if (hour >= 6 && hour < 12) {
            // 06:00 - 11:59
            newPeriod = PERIOD_MORNING;

        } else if (hour >= 12 && hour < 18) {
            // 12:00 - 17:59
            newPeriod = PERIOD_AFTERNOON;

        } else if (hour >= 18 && hour < 22) {
            // 18:00 - 21:59
            newPeriod = PERIOD_EVENING;

        } else {
            // 22:00 - 05:59
            newPeriod = PERIOD_NIGHT;
        }

        // Skip processing if the period has not changed.
        if (newPeriod == currentPeriod) {
            return;
        }

        currentPeriod = newPeriod;

        // Select resource IDs for the current period.
        switch (currentPeriod) {
            case PERIOD_MORNING:
                activeTurtleIds = morningIds;
                break;

            case PERIOD_AFTERNOON:
                activeTurtleIds = afternoonIds;
                break;

            case PERIOD_EVENING:
                activeTurtleIds = eveningIds;
                break;

            case PERIOD_NIGHT:
            default:
                activeTurtleIds = nightIds;
                break;
        }

        // Reset the turtle rotation for the new period.
        currentTurtleIndex = 0;

        // Load the first turtle of the new period.
        loadCurrentTurtle();

        // Reset the rotation timer.
        lastTurtleChangeTime = Time.now().value();
    }

    function loadCurrentTurtle() as Void {

        // Release the previous bitmap reference.
        turtleToShow = null;

        // Validate available resources.
        if (activeTurtleIds.size() == 0) {
            return;
        }

        // Validate the current index.
        if (
            currentTurtleIndex < 0 ||
            currentTurtleIndex >= activeTurtleIds.size()
        ) {
            currentTurtleIndex = 0;
        }

        // Load only the currently selected bitmap.
        try {

            turtleToShow = WatchUi.loadResource(
                activeTurtleIds[currentTurtleIndex]
            ) as WatchUi.BitmapResource;

        } catch (ex) {

            turtleToShow = null;

            System.println(
                "Failed to load turtle bitmap: " +
                ex.toString()
            );
        }
    }

    function changeTurtle() as Void {

        var turtleCount = activeTurtleIds.size();

        // Skip rotation if there are no available turtles.
        if (turtleCount == 0) {
            return;
        }

        // Avoid reloading the same bitmap unnecessarily.
        if (turtleCount > 1 || turtleToShow == null) {

            if (turtleCount > 1) {

                currentTurtleIndex =
                    (currentTurtleIndex + 1) % turtleCount;
            }

            loadCurrentTurtle();
        }

        // Reset the rotation timer.
        lastTurtleChangeTime = Time.now().value();
    }

    function checkTurtleRotation() as Void {

        if (!showTurtle || activeTurtleIds.size() == 0) {
            return;
        }

        var nowSec = Time.now().value();

        var elapsed = nowSec - lastTurtleChangeTime;

        // Handle system clock adjustments.
        if (elapsed < 0) {

            lastTurtleChangeTime = nowSec;
            return;
        }

        // Rotate the turtle after the configured interval.
        if (elapsed >= TURTLE_CHANGE_INTERVAL) {
            changeTurtle();
        }
    }

    function drawTurtle(
        dc as Dc,
        centerX as Number,
        centerY as Number
    ) as Void {

        if (!showTurtle || turtleToShow == null) {
            return;
        }

        var bitmap = turtleToShow as WatchUi.BitmapResource;

        var turtleWidth = bitmap.getWidth();
        var turtleHeight = bitmap.getHeight();

        // Center the turtle on the watch display.
        var turtleX = centerX - (turtleWidth / 2);
        var turtleY = centerY - (turtleHeight / 2);

        dc.drawBitmap(
            turtleX,
            turtleY,
            bitmap
        );
    }

    function onShow() as Void {
    }

    function onHide() as Void {
    }

    function onEnterSleep() as Void {
    }

    function onExitSleep() as Void {

        // Preserve the configured rotation interval.
        // Do not force a turtle change on every wake-up.
        var clockTime = System.getClockTime();

        checkAndUpdatePeriod(clockTime.hour);
        checkTurtleRotation();
    }

    function onUpdate(dc as Dc) as Void {

        View.onUpdate(dc);

        var width = dc.getWidth();
        var height = dc.getHeight();

        var centerX = width / 2;
        var centerY = height / 2;

        var clockTime = System.getClockTime();

        var hours = clockTime.hour;

        // Update the active time period.
        checkAndUpdatePeriod(hours);

        // Check the turtle rotation interval.
        checkTurtleRotation();

        // Render the turtle behind the watch face elements.
        drawTurtle(dc, centerX, centerY);

        // Set the foreground text color.
        dc.setColor(
            Graphics.COLOR_WHITE,
            Graphics.COLOR_TRANSPARENT
        );

        // Render watch face elements.
        drawTime(dc, centerX, height, clockTime);
        drawSteps(dc, width, centerY);
        drawHeartRate(dc, width, centerY);
        drawDate(dc, centerX, height);
    }

    function drawTime(
        dc as Dc,
        centerX as Number,
        height as Number,
        clockTime
    ) as Void {

        var hours = clockTime.hour;

        var timeFormat = "$1$:$2$";

        // Handle 12-hour and 24-hour time formats.
        if (!System.getDeviceSettings().is24Hour) {

            if (hours == 0) {
                hours = 12;
            } else if (hours > 12) {
                hours = hours - 12;
            }

        } else if (
            Application.Properties.getValue("UseMilitaryFormat")
        ) {

            timeFormat = "$1$$2$";

            hours = hours.format("%02d");
        }

        var timeString = Lang.format(
            timeFormat,
            [
                hours,
                clockTime.min.format("%02d")
            ]
        );

        dc.drawText(
            centerX,
            height * 0.15,
            Graphics.FONT_NUMBER_MEDIUM,
            timeString,
            Graphics.TEXT_JUSTIFY_CENTER |
            Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    function drawSteps(
        dc as Dc,
        width as Number,
        centerY as Number
    ) as Void {

        var steps = ActivityMonitor.getInfo().steps;

        if (steps == null) {
            steps = 0;
        }

        var stepsText = steps.toString();

        // Calculate icon position.
        var iconStepsX = width * 0.05;
        var iconStepsY = centerY - 15;

        dc.drawBitmap(
            iconStepsX,
            iconStepsY,
            stepsIcon
        );

        // Calculate text position.
        var stepsTextX =
            iconStepsX + stepsIconWidth + 6;

        dc.drawText(
            stepsTextX,
            centerY,
            Graphics.FONT_MEDIUM,
            stepsText,
            Graphics.TEXT_JUSTIFY_LEFT |
            Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    function drawHeartRate(
        dc as Dc,
        width as Number,
        centerY as Number
    ) as Void {

        var hr = getHeartRate();

        var hrText = (hr == null)
            ? "--"
            : hr.toString();

        // Calculate icon position.
        var iconHrX =
            (width * 0.95) - heartIconWidth;

        var iconHrY = centerY - 15;

        dc.drawBitmap(
            iconHrX,
            iconHrY,
            heartIcon
        );

        // Calculate text position.
        var hrTextX = iconHrX - 6;

        dc.drawText(
            hrTextX,
            centerY,
            Graphics.FONT_MEDIUM,
            hrText,
            Graphics.TEXT_JUSTIFY_RIGHT |
            Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    function drawDate(
        dc as Dc,
        centerX as Number,
        height as Number
    ) as Void {

        var now = Gregorian.info(
            Time.now(),
            Time.FORMAT_SHORT
        );

        var dayName = DAY_NAMES[now.day_of_week - 1];

        var dateString = Lang.format(
            "$1$, $2$.$3$",
            [
                dayName,
                now.day,
                now.month
            ]
        );

        dc.drawText(
            centerX,
            height * 0.90,
            Graphics.FONT_TINY,
            dateString,
            Graphics.TEXT_JUSTIFY_CENTER |
            Graphics.TEXT_JUSTIFY_VCENTER
        );
    }

    function getHeartRate() as Number or Null {

        // Try to retrieve the current heart rate.
        var activityInfo = Activity.getActivityInfo();

        if (
            activityInfo != null &&
            activityInfo.currentHeartRate != null
        ) {
            return activityInfo.currentHeartRate;
        }

        // Fall back to the most recent historical sample.
        var hrHistory = ActivityMonitor.getHeartRateHistory(1, true);

        if (hrHistory == null) {
            return null;
        }

        var sample = hrHistory.next();

        if (
            sample != null &&
            sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE
        ) {
            return sample.heartRate;
        }

        return null;
    }
}