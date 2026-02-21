import Toybox.Application;
import Toybox.WatchUi;

class PagesModel {
    private var _pages;

    function initialize() {
        _pages = 0;
    }

    function getPages() {
        return _pages;
    }

    function add() {
        _pages = _pages + 1;
    }

    function subtract() {
        if (_pages > 0) {
            _pages = _pages - 1;
        }
    }

    function reset() {
        _pages = 0;
    }
}

class TimerModel {
    private var _TotalSeconds;
    private var _sessionStartTime;

    function initialize() {
        _TotalSeconds = 0;
    }

    function stopSession() {
        if (_sessionStartTime != null) {
            _TotalSeconds += (System.getTimer() - _sessionStartTime) / 1000;
        }
        _sessionStartTime = null;
    }

    function startSession() {
        _sessionStartTime = System.getTimer();
    }

    function getTotalSeconds() {
        if (_sessionStartTime != null) {
            return _TotalSeconds + (System.getTimer() - _sessionStartTime) / 1000;
        }
        return _TotalSeconds;
    }

    function setTotalSeconds(sec) {
        _TotalSeconds = sec;
    }
}

//! Screen 1: Select = Start → push Screen 2
class Screen1Delegate extends WatchUi.InputDelegate {

    function initialize() {
        InputDelegate.initialize();
    }

    function onSelect() {
        _goToScreen2();
        return true;
    }

    function onKey(keyEvent as KeyEvent) {
        var k = keyEvent.getKey();
        if (k == WatchUi.KEY_ENTER || k == WatchUi.KEY_START) {
            _goToScreen2();
            return true;
        }
        return false;
    }

    function _goToScreen2() {
        var app = Application.getApp() as ReadingApp;
        app.getPagesModel().reset();
        app.getTimerModel().setTotalSeconds(0);
        app.getTimerModel().startSession();
        WatchUi.pushView(new Screen2View(), new Screen2Delegate(), WatchUi.SLIDE_UP);
    }
}

//! Screen 2: Up/Down = pages, Select = Stop → push Screen 3
class Screen2Delegate extends WatchUi.InputDelegate {

    function initialize() {
        InputDelegate.initialize();
    }

    function onSelect() {
        _goToScreen3();
        return true;
    }

    function onKey(keyEvent as KeyEvent) {
        var k = keyEvent.getKey();
        if (k == WatchUi.KEY_ENTER || k == WatchUi.KEY_START) {
            _goToScreen3();
            return true;
        }
        if (k == WatchUi.KEY_UP) {
            _changePages(1);
            return true;
        }
        if (k == WatchUi.KEY_DOWN) {
            _changePages(-1);
            return true;
        }
        if (k == WatchUi.KEY_ESC) {
            _goBack();
            return true;
        }
        return false;
    }

    function onNextPage() {
        _changePages(1);
        return true;
    }

    function onPreviousPage() {
        _changePages(-1);
        return true;
    }

    function onBack() {
        _goBack();
        return true;
    }

    function _goToScreen3() {
        var app = Application.getApp() as ReadingApp;
        app.getTimerModel().stopSession();
        WatchUi.pushView(new Screen3View(), new Screen3Delegate(), WatchUi.SLIDE_UP);
    }

    function _goBack() {
        var app = Application.getApp() as ReadingApp;
        app.getTimerModel().stopSession();
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    function _changePages(delta) {
        var app = Application.getApp() as ReadingApp;
        if (delta > 0) {
            app.getPagesModel().add();
        } else {
            app.getPagesModel().subtract();
        }
        WatchUi.requestUpdate();
    }
}

//! Screen 3: Select = confirm → push Screen 4 (sync). Back = return to Screen 2 (timer continues)
class Screen3Delegate extends WatchUi.InputDelegate {
    function initialize() {
        InputDelegate.initialize();
    }

    function onSelect() {
        var app = Application.getApp() as ReadingApp;
        app.getTimerModel().stopSession();
        WatchUi.pushView(new Screen4View(), new Screen4Delegate(), WatchUi.SLIDE_UP);
        return true;
    }

    function onKey(keyEvent as KeyEvent) {
        var k = keyEvent.getKey();
        if (k == WatchUi.KEY_ENTER || k == WatchUi.KEY_START) {
            var app = Application.getApp() as ReadingApp;
            app.getTimerModel().stopSession();
            WatchUi.pushView(new Screen4View(), new Screen4Delegate(), WatchUi.SLIDE_UP);
            return true;
        }
        if (k == WatchUi.KEY_ESC) {
            _goBack();
            return true;
        }
        if (k == WatchUi.KEY_UP) {
            _changePages(1);
            return true;
        }
        if (k == WatchUi.KEY_DOWN) {
            _changePages(-1);
            return true;
        }
        return false;
    }

    function onBack() {
        _goBack();
        return true;
    }

    function _goBack() {
        var app = Application.getApp() as ReadingApp;
        app.getTimerModel().startSession();
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }

    function onNextPage() {
        _changePages(1);
        return true;
    }

    function onPreviousPage() {
        _changePages(-1);
        return true;
    }

    function _changePages(delta) {
        var app = Application.getApp() as ReadingApp;
        if (delta > 0) {
            app.getPagesModel().add();
        } else {
            app.getPagesModel().subtract();
        }
        WatchUi.requestUpdate();
    }
}

//! Screen 4: Sync result – Select or Back = return to Screen 1
class Screen4Delegate extends WatchUi.InputDelegate {

    function initialize() {
        InputDelegate.initialize();
    }

    function onSelect() {
        _goHome();
        return true;
    }

    function onKey(keyEvent as KeyEvent) {
        var k = keyEvent.getKey();
        if (k == WatchUi.KEY_ENTER || k == WatchUi.KEY_START) {
            _goHome();
            return true;
        }
        if (k == WatchUi.KEY_ESC) {
            _goBack();
            return true;
        }
        return false;
    }

    function onBack() {
        _goBack();
        return true;
    }

    function _goBack() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    }


    function _goHome() {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        WatchUi.popView(WatchUi.SLIDE_DOWN);
    
    }
}
