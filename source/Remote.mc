// Tactus - a vibrating metronome for Garmin watches
// Copyright (C) 2026 Jon Solberg
// GNU General Public License v3.0 or later. See LICENSE.

import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// Follows an app on the phone (Side B, Stämma Player, Plektrum) through
// Garmin Connect. The phone sends
//   { "t" => "tempo", "bpm" => 120, "sig" => "4/4", "play" => true, "from" => "Side B" }
// when its tempo, time signature or play/stop changes ("sig" may be left out).
// Off with "Follow the phone" in the menu.
module Remote {

    var from = null;     // name of the app that sent last
    var when = 0;

    function receive(data, engine) {
        if (!Prefs.follow || !(data instanceof Lang.Dictionary)) {
            return;
        }
        var t = data["t"];
        if (t == null || !t.equals("tempo")) {
            return;
        }
        var bpm = data["bpm"];
        if (bpm instanceof Lang.Number || bpm instanceof Lang.Float || bpm instanceof Lang.Double) {
            Prefs.setBpm(bpm.toNumber());
        }
        var sig = data["sig"];
        if (sig instanceof Lang.String) {
            for (var i = 0; i < Prefs.SIG_LABELS.size(); i++) {
                if (Prefs.SIG_LABELS[i].equals(sig)) {
                    Prefs.sig = i;
                    Prefs.save();
                }
            }
        }
        var f = data["from"];
        from = (f instanceof Lang.String) ? f : null;
        when = Time.now().value();
        var play = data["play"];
        if (play instanceof Lang.Boolean) {
            if (play && !engine.playing) {
                engine.start();
            } else if (!play && engine.playing) {
                engine.stop();
            }
        }
        WatchUi.requestUpdate();
    }

    // "Side B" while that app has sent in the last 30 minutes
    function source() {
        if (from != null && Time.now().value() - when < 1800) {
            return from;
        }
        return null;
    }
}
