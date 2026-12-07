using Toybox.Attention;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Timer;
using Toybox.WatchUi;

class DDRView extends WatchUi.View {
    const HIT_WINDOW_MS = 180;
    const NOTE_TRAVEL_MS = 1900;
    const LANE_COUNT = 4;

    var _width;
    var _height;
    var _timer;
    var _chart;
    var _hit;
    var _elapsed;
    var _score;
    var _combo;
    var _misses;
    var _started;
    var _finished;
    var _difficulty;
    var _audioStarted;

    function initialize() {
        View.initialize();
        _chart = GeneratedData.getChart(1);
        _hit = [];
        for (var i = 0; i < _chart.size(); i += 1) {
            _hit.add(false);
        }
        _elapsed = 0;
        _score = 0;
        _combo = 0;
        _misses = 0;
        _started = false;
        _finished = false;
        _difficulty = 1;
        _audioStarted = false;
    }

    function onLayout(dc) {
        _width = dc.getWidth();
        _height = dc.getHeight();
    }

    function onShow() {
        _timer = new Timer.Timer();
        _timer.start(method(:onTimer), 50, true);
    }

    function onHide() {
        if (_timer != null) {
            _timer.stop();
        }
    }

    function onTimer() {
        if (_started && !_finished) {
            _elapsed += 50;
            for (var i = 0; i < _chart.size(); i += 1) {
                if (!_hit[i] && _elapsed > _chart[i][0] + HIT_WINDOW_MS) {
                    _hit[i] = true;
                    _misses += 1;
                    _combo = 0;
                }
            }
            if (_chart.size() > 0 && _elapsed > _chart[_chart.size() - 1][0] + 2500) {
                _finished = true;
            }
            WatchUi.requestUpdate();
        }
    }

    function handleKey(key) {
        if (!_started) {
            if (key == WatchUi.KEY_ENTER) {
                startGame();
                return true;
            }
            if (key == WatchUi.KEY_ESC) {
                _difficulty = (_difficulty + 1) % 3;
                _chart = GeneratedData.getChart(_difficulty);
                resetHits();
                WatchUi.requestUpdate();
                return true;
            }
            return false;
        }

        if (_finished) {
            if (key == WatchUi.KEY_ENTER || key == WatchUi.KEY_ESC) {
                resetGame();
            }
            return true;
        }

        var lane = keyToLane(key);
        if (lane < 0) {
            return false;
        }

        var bestIndex = -1;
        var bestDelta = HIT_WINDOW_MS + 1;
        for (var i = 0; i < _chart.size(); i += 1) {
            if (!_hit[i] && _chart[i][1] == lane) {
                var delta = _chart[i][0] - _elapsed;
                var absDelta = delta;
                if (absDelta < 0) {
                    absDelta = -absDelta;
                }
                if (absDelta <= HIT_WINDOW_MS && absDelta < bestDelta) {
                    bestDelta = absDelta;
                    bestIndex = i;
                }
            }
        }

        if (bestIndex >= 0) {
            _hit[bestIndex] = true;
            _score += 100;
            _combo += 1;
        } else {
            _combo = 0;
        }
        WatchUi.requestUpdate();
        return true;
    }

    function keyToLane(key) {
        if (key == WatchUi.KEY_UP) { return 0; }
        if (key == WatchUi.KEY_DOWN) { return 1; }
        if (key == WatchUi.KEY_ENTER) { return 2; }
        if (key == WatchUi.KEY_ESC) { return 3; }
        return -1;
    }

    function resetHits() {
        _hit = [];
        for (var i = 0; i < _chart.size(); i += 1) {
            _hit.add(false);
        }
    }

    function resetGame() {
        _elapsed = 0;
        _score = 0;
        _combo = 0;
        _misses = 0;
        _started = false;
        _finished = false;
        _audioStarted = false;
        resetHits();
        WatchUi.requestUpdate();
    }

    function startGame() {
        _elapsed = 0;
        _score = 0;
        _combo = 0;
        _misses = 0;
        _finished = false;
        _started = true;
        _audioStarted = true;
        resetHits();
        playSongAudio();
        WatchUi.requestUpdate();
    }

    function playSongAudio() {
        if (!(Attention has :ToneProfile) || !(Attention has :playTone)) {
            return;
        }
        var profiles = [];
        var raw = GeneratedData.getToneProfiles();
        for (var i = 0; i < raw.size(); i += 1) {
            var frequency = raw[i][0];
            var duration = raw[i][1];
            profiles.add(new Attention.ToneProfile(frequency, duration));
        }
        if (profiles.size() > 0) {
            Attention.playTone({:toneProfile => profiles});
        }
    }

    function onUpdate(dc) {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var laneWidth = _width / LANE_COUNT;
        var targetY = _height - 34;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawText(_width / 2, 2, Graphics.FONT_TINY, GeneratedData.getSongTitle(), Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(2, 15, Graphics.FONT_TINY, "S:" + _score.toString(), Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(_width - 2, 15, Graphics.FONT_TINY, "M:" + _misses.toString(), Graphics.TEXT_JUSTIFY_RIGHT);

        for (var lane = 0; lane < LANE_COUNT; lane += 1) {
            var x = lane * laneWidth;
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_BLACK);
            dc.drawRectangle(x + 1, 28, laneWidth - 2, _height - 31);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.drawText(x + laneWidth / 2, targetY + 3, Graphics.FONT_TINY, laneLabel(lane), Graphics.TEXT_JUSTIFY_CENTER);
        }

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.drawLine(0, targetY, _width, targetY);

        if (!_started) {
            dc.drawText(_width / 2, _height / 2 - 12, Graphics.FONT_SMALL, "DDR WATCH", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(_width / 2, _height / 2 + 5, Graphics.FONT_TINY, "ENTER: START", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(_width / 2, _height / 2 + 18, Graphics.FONT_TINY, "ESC: DIFFICULTY", Graphics.TEXT_JUSTIFY_CENTER);
            return;
        }

        for (var i = 0; i < _chart.size(); i += 1) {
            if (!_hit[i]) {
                var untilHit = _chart[i][0] - _elapsed;
                if (untilHit >= 0 && untilHit <= NOTE_TRAVEL_MS) {
                    var y = targetY - ((untilHit * (targetY - 34)) / NOTE_TRAVEL_MS);
                    var noteLane = _chart[i][1];
                    var noteX = noteLane * laneWidth;
                    dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
                    dc.fillRectangle(noteX + 5, y - 4, laneWidth - 10, 8);
                }
            }
        }

        if (_finished) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
            dc.drawText(_width / 2, _height / 2, Graphics.FONT_SMALL, "FINISHED", Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(_width / 2, _height / 2 + 15, Graphics.FONT_TINY, "ENTER TO REPLAY", Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    function laneLabel(lane) {
        if (lane == 0) { return "UP"; }
        if (lane == 1) { return "DOWN"; }
        if (lane == 2) { return "A"; }
        return "B";
    }
}
