// Tactus - a vibrating metronome for Garmin watches
// Copyright (C) 2026 Jon Solberg
//
// This program is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// This program is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with this program. If not, see <https://www.gnu.org/licenses/>.

import Toybox.Application;
import Toybox.Communications;
import Toybox.Lang;
import Toybox.WatchUi;

class TactusApp extends Application.AppBase {

    hidden var _engine = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
        Prefs.load();
        Theme.apply();
        _engine = new MetronomeEngine();
        if (Communications has :registerForPhoneAppMessages) {
            Communications.registerForPhoneAppMessages(method(:onPhone));
        }
    }

    // Tempo (and start/stop) from Side B, Stämma or Plektrum on the phone.
    function onPhone(msg as Communications.PhoneAppMessage) as Void {
        if (msg != null) {
            Remote.receive(msg.data, _engine);
        }
    }

    function onStop(state) {
        if (_engine != null) {
            _engine.stop();
        }
        Prefs.save();
    }

    function getInitialView() {
        return [new MetronomeView(_engine), new MetronomeDelegate(_engine)];
    }
}
