import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../stil/eingabe.dart';
import '../stil/fokus_rahmen.dart';
import '../stil/widgets/m_fokus_fang.dart';
import 'schreibmaschine.dart';

/// Der Controller am Rechner. Das Fenster (`windows/`, `linux/`, `macos/`) meldet
/// jede Änderung als `pad` über den Kanal `mordakte/fenster`; hier werden daraus
/// die Tasten, die [Tastatur] und die Szene schon kennen:
///
/// | Controller | Taste | Wirkung |
/// |---|---|---|
/// | Kreuz, linker Stick | Pfeile | auswählen, laufen |
/// | A | Eingabe | drücken, ansprechen, durchsuchen |
/// | B | Escape | zurück |
/// | Start | Pause | Pause des Abends, sonst zurück |
/// | X, Y | L, N | Liste und Notizbuch auf der Karte |
/// | rechter Stick, LB, RB | Bild auf und ab | lesen |
///
/// Die Fernbedienung am Fernseher hat nur Kreuz, OK (A) und Zurück (B). In einer Szene ist OK gehalten das X.
///
/// In einem Textfeld öffnet A die [Schreibmaschine]. Solange sie steht, bekommt sie alle Knöpfe.
///
/// Auch das Steam Deck und jedes Gerät, das Steam als Xbox-Pad weitergibt,
/// läuft damit ohne eigene Belegung.
class Steuergeraet {
  Steuergeraet._();

  static final Steuergeraet instanz = Steuergeraet._();

  static const _tasten = <(LogicalKeyboardKey, PhysicalKeyboardKey, String?)>[
    (LogicalKeyboardKey.arrowUp, PhysicalKeyboardKey.arrowUp, null),
    (LogicalKeyboardKey.arrowDown, PhysicalKeyboardKey.arrowDown, null),
    (LogicalKeyboardKey.arrowLeft, PhysicalKeyboardKey.arrowLeft, null),
    (LogicalKeyboardKey.arrowRight, PhysicalKeyboardKey.arrowRight, null),
    (LogicalKeyboardKey.enter, PhysicalKeyboardKey.enter, null),
    (LogicalKeyboardKey.escape, PhysicalKeyboardKey.escape, null),
    (LogicalKeyboardKey.keyL, PhysicalKeyboardKey.keyL, null),
    (LogicalKeyboardKey.keyN, PhysicalKeyboardKey.keyN, null),
    (LogicalKeyboardKey.pageUp, PhysicalKeyboardKey.pageUp, null),
    (LogicalKeyboardKey.pageDown, PhysicalKeyboardKey.pageDown, null),
    (LogicalKeyboardKey.pause, PhysicalKeyboardKey.pause, null),
  ];
  static const _hoch = 0, _runter = 1, _links = 2, _rechts = 3, _eingabe = 4, _zurueck = 5, _liste = 6, _notizbuch = 7, _seiteHoch = 8, _seiteRunter = 9, _start = 10;

  /// Zurück und die Lautstärke gehören bei Android zum Gerät. Wer sie drückt, hat keine Tastatur vor sich.
  static final _amGeraet = {LogicalKeyboardKey.goBack, LogicalKeyboardKey.audioVolumeUp, LogicalKeyboardKey.audioVolumeDown, LogicalKeyboardKey.audioVolumeMute, LogicalKeyboardKey.power, LogicalKeyboardKey.goHome};

  /// Tasten, die sich beim Halten wiederholen: Pfeile und Blättern.
  static bool _wiederholt(int taste) => taste <= _rechts || taste == _seiteHoch || taste == _seiteRunter;

  /// Ab hier gilt der Stick als gedrückt; losgelassen erst deutlich darunter,
  /// damit er an der Grenze nicht flattert.
  static const _an = 16000, _aus = 10000;

  final _gedrueckt = <int>{};
  Timer? _wiederholung, _halten;
  bool _horcht = false;

  /// Meldung des Fensters: verbunden, Tasten, linker Stick x y, rechter Stick x y. Am Fernseher folgt eine 1, wenn es die
  /// Fernbedienung war.
  void empfange(List<int> w) {
    if (w.length < 6) return;
    _horche();
    final [verbunden, tasten, lx, ly, _, ry, ...] = w;
    // Im Hintergrund (Steam-Overlay, anderes Fenster) steuert der Controller nichts.
    final vorn = WidgetsBinding.instance.lifecycleState == null || WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    final soll = <int>{};
    if (verbunden == 1 && vorn) {
      bool knopf(int bit) => tasten & (1 << bit) != 0;
      bool stick(int wert, int taste) => wert > (_gedrueckt.contains(taste) ? _aus : _an);
      // Schräg gilt der stärkere Weg, außer beide Achsen sind voll gedrückt: Die Szene läuft auch schräg.
      final quer = lx.abs() * 2 > ly.abs(), laengs = ly.abs() * 2 > lx.abs();
      if (knopf(0) || (laengs && stick(-ly, _hoch))) soll.add(_hoch);
      if (knopf(1) || (laengs && stick(ly, _runter))) soll.add(_runter);
      if (knopf(2) || (quer && stick(-lx, _links))) soll.add(_links);
      if (knopf(3) || (quer && stick(lx, _rechts))) soll.add(_rechts);
      if (knopf(4)) soll.add(_eingabe);
      if (knopf(5)) soll.add(_zurueck);
      if (knopf(10)) soll.add(_start);
      if (knopf(6)) soll.add(_liste);
      if (knopf(7)) soll.add(_notizbuch);
      if (knopf(8) || stick(-ry, _seiteHoch)) soll.add(_seiteHoch);
      if (knopf(9) || stick(ry, _seiteRunter)) soll.add(_seiteRunter);
    }
    if (soll.isNotEmpty) {
      Eingabe.fernbedienung.value = w.length > 6 && w[6] == 1;
      Eingabe.pad.value = true;
      FokusRahmen.zeigen();
    }
    for (final t in _gedrueckt.difference(soll)) {
      _gedrueckt.remove(t);
      if (t == _eingabe && _halten != null) {
        _halten!.cancel();
        _halten = null;
        _sende(ui.KeyEventType.down, t);
      }
      _sende(ui.KeyEventType.up, t);
    }
    var neu = false;
    for (final t in soll.difference(_gedrueckt)) {
      _gedrueckt.add(t);
      neu = true;
      _druecke(ui.KeyEventType.down, t);
    }
    if (neu || !_gedrueckt.any(_wiederholt)) _plane(const Duration(milliseconds: 420));
  }

  void _plane(Duration dauer) {
    _wiederholung?.cancel();
    _wiederholung = null;
    if (!_gedrueckt.any(_wiederholt)) return;
    _wiederholung = Timer(dauer, () {
      for (final t in _gedrueckt.where(_wiederholt).toList()) {
        _druecke(ui.KeyEventType.repeat, t);
      }
      _plane(const Duration(milliseconds: 130));
    });
  }

  void _druecke(ui.KeyEventType art, int taste) {
    final m = Schreibmaschine.instanz;
    if (!m.offen) {
      // Im Textfeld holt A die Schreibmaschine.
      if (taste == _eingabe && art == ui.KeyEventType.down && m.oeffne()) return;
      // Die Fernbedienung hat kein X: In einer Szene hält man dafür OK gedrückt. Ob es ein Druck war, zeigt erst das Loslassen.
      if (taste == _eingabe && Eingabe.fernbedienung.value && MFokus.szeneVorn) {
        _halten?.cancel();
        _halten = Timer(const Duration(milliseconds: 420), () {
          _halten = null;
          _sende(ui.KeyEventType.down, _liste);
          _sende(ui.KeyEventType.up, _liste);
        });
        return;
      }
      return _sende(art, taste);
    }
    switch (taste) {
      case _hoch:
        m.gehe(TraversalDirection.up);
      case _runter:
        m.gehe(TraversalDirection.down);
      case _links:
        m.gehe(TraversalDirection.left);
      case _rechts:
        m.gehe(TraversalDirection.right);
      case _eingabe:
        m.druecke();
      case _zurueck:
        m.schliesse();
      case _liste:
        m.loesche();
      case _notizbuch:
        m.schreibe(' ');
      case _seiteHoch:
        m.ruecke(-1);
      case _seiteRunter:
        m.ruecke(1);
      case _start:
        m.fertig();
    }
  }

  void _sende(ui.KeyEventType art, int taste) {
    final (logisch, physisch, zeichen) = _tasten[taste];
    // Hält jemand dieselbe Taste auf der Tastatur, gehört sie der Tastatur.
    final haelt = HardwareKeyboard.instance.physicalKeysPressed.contains(physisch);
    if (haelt == (art == ui.KeyEventType.down)) return;
    ui.PlatformDispatcher.instance.onKeyData?.call(ui.KeyData(
      type: art,
      timeStamp: Duration(microseconds: DateTime.now().microsecondsSinceEpoch),
      physical: physisch.usbHidUsage,
      logical: logisch.keyId,
      character: zeichen,
      synthesized: true,
    ));
  }

  /// Maus und echte Tasten nehmen die Hinweise wieder an sich. Bekommt ein Textfeld von selbst den
  /// Fokus (ein Fenster fragt nach dem Namen), steht die Schreibmaschine schon bereit. Wer nur mit
  /// dem Kreuz daran vorbeikommt, öffnet sie mit A.
  void _horche() {
    if (_horcht) return;
    _horcht = true;
    HardwareKeyboard.instance.addHandler((e) {
      if (!e.synthesized && !_amGeraet.contains(e.logicalKey)) Eingabe.pad.value = false;
      return false;
    });
    WidgetsBinding.instance.pointerRouter.addGlobalRoute((e) {
      if (e is PointerDownEvent || (e is PointerHoverEvent && e.delta.distanceSquared > 4)) Eingabe.pad.value = false;
    });
    FocusNode? zuletzt;
    FocusManager.instance.addListener(() {
      final jetzt = FocusManager.instance.primaryFocus;
      if (identical(jetzt, zuletzt)) return;
      zuletzt = jetzt;
      if (Eingabe.pad.value && !_gedrueckt.any((t) => t <= _rechts)) scheduleMicrotask(Schreibmaschine.instanz.oeffne);
    });
  }
}
