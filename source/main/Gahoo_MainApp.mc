import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class Gahoo_MainApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart() is called on application start up
    function onStart(state as Dictionary?) as Void {
    }

    // onStop() is called when your application is exiting
    function onStop(state as Dictionary?) as Void {
    }

    //! Return the initial view of your application here
    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [ new Gahoo_MainView() ];
    }

}

function getApp() as Gahoo_MainApp {
    return Application.getApp() as Gahoo_MainApp;
}