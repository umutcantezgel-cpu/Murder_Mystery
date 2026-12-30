import 'dart:math' as math;
import 'dart:ui';

import 'package:mordakte_core/mordakte_core.dart' show Pt, Rng;

import '../../stil/schonung.dart';
import '../iso_math.dart';
import 'kulisse_altstadt.dart';

/// Eine Bodenkachel in ein paar Fassungen, die sich auf dem Pflaster abwechseln.
///
/// Fast zwei Drittel aller Striche einer Altstadt waren einzelne Pflastersteine. Im Browser liegen darum alle Fassungen
/// fertig auf einem Bogen, und jede Kachel ist ein Strich. In der App entsteht dieselbe Fassung Stein für Stein.
class Stempel {
  Stempel(this.anzahl, this._male, double dichte, {this.saum = 7}) {
    if (!Schonung.an) return;
    final rec = PictureRecorder(), c = Canvas(rec);
    for (var i = 0; i < anzahl; i++) {
      c
        ..save()
        ..scale(dichte)
        ..translate(_breit * (i % _jeZeile) + saum + Iso.halfW, _hoch * (i ~/ _jeZeile) + saum);
      Iso.applyGround(c);
      _male(c, i);
      c.restore();
    }
    final pic = rec.endRecording();
    _dichte = dichte;
    try {
      _bogen = pic.toImageSync((_breit * _jeZeile * dichte).ceil(), (_hoch * (anzahl / _jeZeile).ceil() * dichte).ceil());
    } catch (_) {
      // Dann Stein für Stein.
    } finally {
      pic.dispose();
    }
  }

  final int anzahl;

  /// Malt die Fassung auf die Kachel (0, 0). Sie darf etwas darüber hinausragen.
  final void Function(Canvas c, int fassung) _male;

  /// So weit darf eine Kachel über ihren Rand ragen (in Welt-Bildpunkten).
  final double saum;
  double get _breit => Iso.halfW * 2 + saum * 2;
  double get _hoch => Iso.halfH * 2 + saum * 2;
  static const _jeZeile = 8;

  double _dichte = 1;
  Image? _bogen;

  static final _pinsel = Paint()
    ..filterQuality = FilterQuality.low
    ..isAntiAlias = false;

  /// Setzt die [kacheln]. [c] steht auf dem Boden ([Iso.applyGround]).
  void setze(Canvas c, List<(Pt, int)> kacheln) {
    final bogen = _bogen;
    c.save();
    if (bogen != null) {
      // Der Bogen liegt schon schräg.
      c
        ..scale(1 / Iso.groundScale)
        ..rotate(-math.pi / 4)
        ..scale(1, 2);
    }
    for (final (t, i) in kacheln) {
      if (bogen != null) {
        final von = Rect.fromLTWH(_breit * (i % _jeZeile), _hoch * (i ~/ _jeZeile), _breit, _hoch);
        c.drawImageRect(bogen, Rect.fromLTRB(von.left * _dichte, von.top * _dichte, von.right * _dichte, von.bottom * _dichte), Iso.tileBounds(t.x, t.y, 0, saum), _pinsel);
      } else {
        c
          ..save()
          ..translate(t.x.toDouble(), t.y.toDouble());
        _male(c, i);
        c.restore();
      }
    }
    c.restore();
  }

  void dispose() => _bogen?.dispose();
}

/// Die Stempel für einen Ort. [dichte] sind die Bildpunkte je Welt-Bildpunkt auf dem Bogen.
class Stempelkasten {
  Stempelkasten(this.dichte);

  final double dichte;
  final Map<Object, Stempel> _stempel = {};
  final Map<Stempel, List<(Pt, int)>> _gesammelt = {};

  /// Kopfstein: acht Fassungen für jede der vier Stellen im Bogen der Steine.
  void kopfstein(Pt t, Rng rng, Color a, Color b) => _merke(
    ('kopfstein', a, b),
    t,
    t.x % 4 + 4 * rng.nextInt(8),
    () => Stempel(32, (c, i) => Altstadt.kopfstein(c, i % 4, Rng(i * 7919 + 5), a, b), dichte),
  );

  /// Gehwegplatten.
  void platten(Pt t, Rng rng, Color a, Color b) =>
      _merke(('platten', a, b), t, rng.nextInt(16), () => Stempel(16, (c, i) => Altstadt.platten(c, Rng(i * 104729 + 3), a, b), dichte));

  /// Alles, was [male] auf die Kachel (0, 0) streut: Halme, Steinchen, Sandkörner. [art] und die Farben sagen, was es ist.
  void streu(String art, Pt t, Rng rng, Color a, Color b, void Function(Canvas c, Rng rng) male, {double saum = 7}) =>
      _merke((art, a, b), t, rng.nextInt(24), () => Stempel(24, (c, i) => male(c, Rng(i * 15485863 + art.length)), dichte, saum: saum));

  void _merke(Object art, Pt t, int fassung, Stempel Function() neu) => (_gesammelt[_stempel[art] ??= neu()] ??= []).add((t, fassung));

  /// Setzt alles, was gesammelt ist.
  void setze(Canvas c) {
    for (final MapEntry(key: s, value: kacheln) in _gesammelt.entries) {
      s.setze(c, kacheln);
    }
    _gesammelt.clear();
  }

  /// Aufnahmen, in denen gestempelt wurde, behalten ihren Bogen.
  void dispose() {
    for (final s in _stempel.values) {
      s.dispose();
    }
    _stempel.clear();
  }
}
