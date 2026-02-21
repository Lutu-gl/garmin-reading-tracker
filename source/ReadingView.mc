import Toybox.Application;
import Toybox.Communications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//! Screen 1: Reading Tracker: Press start to read
class Screen1View extends WatchUi.View {

    function initialize() {
        View.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, centerY - 15, Graphics.FONT_MEDIUM, "Reading Tracker", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(centerX, centerY + 20, Graphics.FONT_SMALL, "Press start to read", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

//! Screen 2: Pages on top, minutes below (timer running)
class Screen2View extends WatchUi.View {

    private var _app as ReadingApp;
    private var _timer as Timer.Timer?;

    function initialize() {
        View.initialize();
        _app = Application.getApp() as ReadingApp;
        _timer = null;
    }

    function onShow() as Void {
        _startTimer();
    }

    function onHide() as Void {
        _stopTimer();
    }

    private function _startTimer() as Void {
        _stopTimer();
        _timer = new Timer.Timer();
        _timer.start(method(:_onTick), 1000, true);
    }

    private function _stopTimer() as Void {
        if (_timer != null) {
            _timer.stop();
            _timer = null;
        }
    }

    function _onTick() as Void {
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        var model = _app.getPagesModel();
        var sec = _app.getTimerModel().getTotalSeconds();
        var mins = (sec / 60).toNumber();
        var secs = (sec % 60).toNumber();
        var timeStr = Lang.format("$1$:$2$", [mins.format("%d"), secs.format("%02d")]);

        dc.drawText(centerX, 55, Graphics.FONT_NUMBER_HOT, model.getPages().toString(), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(centerX, 100, Graphics.FONT_XTINY, "pages", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.drawText(centerX, height / 2 + 20, Graphics.FONT_NUMBER_HOT, timeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(centerX, height / 2 + 60, Graphics.FONT_XTINY, "minutes", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        //! dc.drawText(centerX, height - 30, Graphics.FONT_XTINY, "Up/Down  Select=Stop  Back", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

//! Screen 3: Final stats (Minutes and Pages)
class Screen3View extends WatchUi.View {

    private var _app as ReadingApp;

    function initialize() {
        View.initialize();
        _app = Application.getApp() as ReadingApp;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        var sec = _app.getTimerModel().getTotalSeconds();
        var mins = (sec / 60).toNumber();
        var secs = (sec % 60).toNumber();
        var timeStr = Lang.format("$1$:$2$", [mins.format("%d"), secs.format("%02d")]);
        var pages = _app.getPagesModel().getPages();

        dc.drawText(centerX, centerY - 75, Graphics.FONT_SMALL, "Time", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(centerX, centerY - 40, Graphics.FONT_NUMBER_HOT, timeStr, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        dc.drawText(centerX, centerY + 25, Graphics.FONT_SMALL, "Pages", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(centerX, centerY + 65, Graphics.FONT_NUMBER_HOT, pages.toString(), Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        //! dc.drawText(centerX, height - 25, Graphics.FONT_XTINY, "Select=Done  Back=Continue", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}

//! Screen 4: Sync to server – sends POST, shows success or failure
class Screen4View extends WatchUi.View {

    private var _app as ReadingApp;

    function initialize() {
        View.initialize();
        _app = Application.getApp() as ReadingApp;
    }

    function onShow() as Void {
        _app.setSyncSending();
        _sendToServer();
    }

    private function _sendToServer() as Void {
        var pages = _app.getPagesModel().getPages();
        var totalSec = _app.getTimerModel().getTotalSeconds();
        var params = {
            "pages_read" => pages,
            "seconds_read" => totalSec,
        };

        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_POST,
            :headers => {
                "Content-Type" => Communications.REQUEST_CONTENT_TYPE_JSON,
                "x-api-key" => ApiConfig.API_KEY
            },
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        Communications.makeWebRequest(
            ApiConfig.API_URL,
            params,
            options,
            method(:onReceive)
        );
    }

    function onReceive(responseCode as Number, data as Dictionary or String or Null) as Void {
        var app = Application.getApp() as ReadingApp;
        if (responseCode == 200) {
            app.setSyncResult(true, null);
        } else {
            var err = data != null ? data.toString() : responseCode.toString();
            app.setSyncResult(false, "Error " + responseCode.toString());
            System.println("Sync failed: " + err);
        }
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

        var status = _app.getSyncStatus();
        if (status == 0) {
            dc.drawText(centerX, centerY - 20, Graphics.FONT_MEDIUM, "Sending...", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else if (status == 1) {
            dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, centerY - 20, Graphics.FONT_MEDIUM, "Sent!", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        } else {
            dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, centerY - 30, Graphics.FONT_SMALL, "Failed", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            var err = _app.getSyncError();
            if (err != null && err.length() > 0) {
                dc.drawText(centerX, centerY + 15, Graphics.FONT_XTINY, err, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
            }
        }

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height - 30, Graphics.FONT_XTINY, "Select = Done", Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }
}
