import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

//! Sync status for Screen 4: 0=sending, 1=success, 2=error
class ReadingApp extends Application.AppBase {
    private var _pagesModel as PagesModel;
    private var _timerModel as TimerModel;
    private var _syncStatus as Number;
    private var _syncError as String?;

    function initialize() {
        AppBase.initialize();
        _pagesModel = new PagesModel();
        _timerModel = new TimerModel();
        _syncStatus = 0;
        _syncError = null;
    }

    function setSyncSending() as Void {
        _syncStatus = 0;
        _syncError = null;
    }

    function setSyncResult(success as Boolean, errorMsg as String?) as Void {
        _syncStatus = success ? 1 : 2;
        _syncError = errorMsg;
    }

    function getSyncStatus() as Number {
        return _syncStatus;
    }

    function getSyncError() as String? {
        return _syncError;
    }

    function getInitialView() {
        return [ new Screen1View(), new Screen1Delegate() ];
    }

    function getPagesModel() as PagesModel {
        return _pagesModel;
    }

    function getTimerModel() as TimerModel {
        return _timerModel;
    }
}
