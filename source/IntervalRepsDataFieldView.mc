import Toybox.Activity;
import Toybox.Application;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.WatchUi;

class IntervalRepsDataFieldView extends WatchUi.SimpleDataField {

    hidden var currentTotalDistance as Lang.Float = 0.0;
    hidden var lastIntervalDistance as Lang.Number = 0;
    hidden var repeatCounter as Lang.Number = 0;
    hidden var updateCounter as Lang.Number = 0;
    hidden var isYardsPool as Lang.Boolean = false;

    // Set the label of the data field here.
    function initialize() {
        SimpleDataField.initialize();
        label = getApp().defaultTag;
    }

    // The given info object contains all the current workout
    // information. Calculate a value and return it in this method.
    // Note that compute() and onUpdate() are asynchronous, and there is no
    // guarantee that compute() will be called before onUpdate().
    function compute(info as Activity.Info) as Numeric or Duration or String or Null {
        // See Activity.Info in the documentation for available information.
        var app = getApp();
        label = app.defaultTag;
        if (updateCounter < app.updateLimit) {
            updateRepeatCounter();
            updateCounter += 1;
        }
        if (info.elapsedDistance != null) {
            var elapsedDistance = info.elapsedDistance as Lang.Float;
            if (elapsedDistance > currentTotalDistance) {
                return convertDistance(elapsedDistance - currentTotalDistance);
            }
        }
        if (repeatCounter > 1) {
            var frmt = app.repsValueFormat;
            if (System.getClockTime().sec % 3 == 0) {
                return format(frmt, [repeatCounter, lastIntervalDistance]) as Lang.String;
            }
            return frmt.find("$1$") == null ? repeatCounter : lastIntervalDistance;
        }
        return lastIntervalDistance; 
    }

    function onTimerLap() as Void {
        updateRepeatCounter();
        updateCounter = 0;
    }

    function onTimerStop() as Void {
        if (getApp().fieldReset) {
            repeatCounter = 0;
            lastIntervalDistance = 0;
            currentTotalDistance = 0.0;
            isYardsPool = false;
        }
    }

    function onWorkoutStepComplete() as Void {
        updateRepeatCounter();
    }

    function updateRepeatCounter() as Void {
        var info = Activity.getActivityInfo();
        if (info.elapsedDistance != null) {
            var elapsedDistance = info.elapsedDistance as Lang.Float;
            if (elapsedDistance > currentTotalDistance) {
                var intervalDist = convertDistance(elapsedDistance - currentTotalDistance);
                if (intervalDist > 0) {
                    if (lastIntervalDistance != intervalDist) {
                        lastIntervalDistance = intervalDist;
                        repeatCounter = 1;
                    } else {
                        repeatCounter += 1;
                    }
                    currentTotalDistance = elapsedDistance;
                }
            }
        }
    }

    function convertDistance(meters as Lang.Float) as Lang.Number {
        var yards = meters * 1.0936133;
        var meterDiff = meters - Math.round(meters);
        if (meterDiff < 0) {
            meterDiff = -meterDiff;
        }
        var yardDiff = yards - Math.round(yards);
        if (yardDiff < 0) {
            yardDiff = -yardDiff;
        }
        if (yardDiff < 0.05 && meterDiff > 0.05) {
            isYardsPool = true;
        } else if (meterDiff < 0.05 && yardDiff > 0.05) {
            isYardsPool = false;
        }
        if (isYardsPool) {
            return Math.round(yards).toNumber();
        }
        return Math.round(meters).toNumber();
    }

}