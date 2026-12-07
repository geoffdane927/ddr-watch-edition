using Toybox.Application;
using Toybox.WatchUi;

class DDRWatchApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var gameView = new DDRView();
        return [ gameView, new DDRInputDelegate(gameView) ];
    }
}
