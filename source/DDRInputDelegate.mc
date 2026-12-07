using Toybox.WatchUi;

class DDRInputDelegate extends WatchUi.InputDelegate {
    var _gameView;

    function initialize(gameView) {
        InputDelegate.initialize();
        _gameView = gameView;
    }

    function onKey(keyEvent) {
        return _gameView.handleKey(keyEvent.getKey());
    }
}
