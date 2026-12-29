part of 'mordakte_game.dart';

/// Am PC zeigt die Maus, was in der Welt antwortet: Das Ding leuchtet auf, und ein Schild nennt es beim Namen und sagt,
/// was ein Klick täte. Erst der Klick schickt die Figur hin ([MordakteGame.tippen]).
extension Mauszeiger on MordakteGame {
  /// Worauf die Maus zeigt (Tests).
  @visibleForTesting
  ActionTarget? get gezeigt => _gezeigt;

  /// Die Maus steht bei [p]; `null`: Sie hat die Welt verlassen.
  void zeige(Offset? p) {
    if (p == _maus) return;
    _maus = p;
    final vorher = _gezeigt?.id;
    _pruefeMaus(sofort: true);
    if (_gezeigt?.id != vorher) _wecke();
  }

  /// Wer selbst läuft, dem ist die liegengebliebene Maus gleich: Sie zählt erst wieder, wenn sie sich bewegt.
  void _pruefeMaus({bool sofort = false}) {
    if (_maus != null && (stick.distance > 0.05 || _keyboardDir().distance > 0.05)) _maus = null;
    final p = _maus;
    if (p == null || !bereit.value || _verdeckt || !_hasPos || !_actionPhase || _fuehrung?.eingabeGesperrt == true) {
      _gezeigt = null;
      greifbar.value = false;
      return;
    }
    // Leute gehen weiter, und die Kamera schwenkt: Auch unter der ruhenden Maus ändert sich etwas.
    if (!sofort && (_time - _mausGeprueft).abs() < 0.1) return;
    _mausGeprueft = _time;
    final ziel = _tippZiel(p)?.$1;
    _gezeigt = ziel == null ? null : _computeTarget(nur: ziel);
    greifbar.value = ziel != null || switch (_verfolgung) { final v? => _meintVerfolgten(p, v, null), null => false };
  }

  /// Wo die Person steht, auf die die Maus zeigt.
  Offset? get _gezeigterFuss {
    final g = _gezeigt;
    if (g == null || !g.figur || g.id == target.value?.id) return null;
    final spur = _tracks['n:${g.id}'];
    return Offset(spur?.x ?? g.x, spur?.y ?? g.y);
  }

  void _zeichneGezeigtes(Canvas c, StaticScene scene, MarkerPainter m, double kopf) {
    final g = _gezeigt;
    if (g == null) return;
    if (!g.figur) {
      final x = g.x.floor(), y = g.y.floor();
      if (scene.propAt[Pt(x, y)] ?? _tuerAn(x, y) case final d?) {
        c.save();
        c.translate(size.x / 2, size.y * MordakteGame._camY);
        c.scale(_zoom);
        c.translate(-_cam.dx, -_cam.dy);
        c.saveLayer(d.feld.inflate(2), Paint()..colorFilter = ColorFilter.mode(Color.lerp(_pal.accent, const Color(0xFFFFFFFF), 0.6)!.withValues(alpha: 0.24), BlendMode.srcIn));
        _drawStatic(c, d, scene);
        c.restore();
        c.restore();
      }
    }
    // Was in Reichweite ist, trägt schon sein eigenes Schild.
    if (g.id == target.value?.id) return;
    final fuss = _gezeigterFuss ?? Offset(g.x, g.y);
    final text = g.name.isEmpty ? g.label : '${g.name} · ${g.label}';
    var anker = _toView(Iso.toScreen(fuss.dx, fuss.dy, g.figur ? 0 : g.z)).translate(0, g.figur ? -kopf - 10 : -18 * _zoom - 10);
    // Über dem Anstecker einer Person, die zur Wahl steht, nicht darauf.
    if (_wahlSzene?.wahl.containsKey(g.id) ?? false) anker = anker.translate(0, -(WahlZeichen.ansteckerHoehe + 4) * _ansteckerMass * _zoom);
    // Am Rand rückt das Schild ins Bild.
    final r = m.targetLabelRect(anker, text);
    anker = anker.translate(math.max(0, 8 - r.left) - math.max(0, r.right + 8 - size.x), math.max(0, 8 - r.top));
    m.targetLabel(c, anker, text, 0.94);
  }
}
