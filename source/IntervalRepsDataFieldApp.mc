import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class IntervalRepsDataFieldApp extends Application.AppBase {

    var defaultTag as Lang.String = "INT. REPS";
    var repsValueFormat as Lang.String = "× $2$";
    var updateLimit as Lang.Number = 5;
    var fieldReset as Lang.Boolean = true;

    function initialize() {
        AppBase.initialize();
        refreshSettings();
    }

    function onSettingsChanged() as Void {
        refreshSettings();
    }

    hidden function refreshSettings() as Void {
        defaultTag = "INT. REPS";
        repsValueFormat = "× $2$";
        updateLimit = 5;
        fieldReset = true;

        var tag = Properties.getValue("DefaultTag");
        if (tag != null) {
            defaultTag = tag as Lang.String;
        }

        var format = Properties.getValue("RepsValueFormat");
        if (format != null) {
            repsValueFormat = format as Lang.String;
        }

        var limit = Properties.getValue("UpdateLimit");
        if (limit != null) {
            updateLimit = limit as Lang.Number;
        }

        var reset = Properties.getValue("FieldReset");
        if (reset != null) {
            fieldReset = reset as Lang.Boolean;
        }
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new IntervalRepsDataFieldView() ];
    }

}

function getApp() as IntervalRepsDataFieldApp {
    return Application.getApp() as IntervalRepsDataFieldApp;
}