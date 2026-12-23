part of 'mordakte_game.dart';

/// Wie die Spielwelt im Browser entsteht (siehe [Schonung]).
///
/// Sonst malt das Spiel je Bild: Umgebung, Räume, Licht, Sonne, Rand. Jede dieser Schichten füllt
/// den ganzen Schirm. Im Browser liegt alles, was steht, in fertigen Stücken bereit
/// ([Standbild.fertig]), am Tag schon beleuchtet und samt Rand der Karte. Je Bild werden nur die
/// Rechtecke neu gemalt, in denen sich etwas bewegt, mit denselben Schichten in derselben Folge.
extension _ImBrowser on MordakteGame {
  /// Der Verlauf außerhalb der Karte. Er liegt hier fest in der Welt statt am Bildschirm, sonst
  /// müsste er mit jedem Schwenk neu entstehen.
  Paint _randFarbe(SzenenUmgebung u, StaticScene scene) => Paint()
    ..shader = Gradient.radial(scene.worldBounds.center, scene.worldBounds.longestSide * 0.8, [u.mitte, u.rand], const [0.0, 1.0]);

  /// Räume, Möbel und alles, was sich bewegt.
  void _zeichneFertig(
    Canvas canvas,
    Standbild sb,
    StaticScene scene,
    CaseView? cv,
    Rect view,
    Rect cull,
    List<_Ding> dinge, {
    required SzenenUmgebung? umg,
    required bool randUnten,
    required bool tag,
    required double schleier,
  }) {
    // Am Tag gehören auch die Lichtbahnen der Fenster dazu, aber nur in Räumen, die man kennt.
    final offen = tag && _sichtbar != null ? Object.hashAll([for (final r in scene.map.rooms) (_nebel[r.id]?.sicht ?? 1) > 0.5]) : 0;
    final licht = (umg?.mitte, umg?.rand, randUnten, tag, schleier, _sonne != null, offen);
    if (licht != _fertigFuer) {
      _fertigFuer = licht;
      sb.verwerfen();
    }
    final rand = umg == null ? null : _randFarbe(umg, scene);
    void grund(Canvas c, Rect feld) {
      c.drawRect(feld.inflate(3), randUnten && rand != null ? rand : (Paint()..color = backgroundColor()));
      _maleGrund(c, scene, feld);
    }

    void male(Canvas c, Rect feld, Iterable<StaticDrawable> stehend, {bool leben = true}) {
      // Ein Stück größer: Sonst endete jede Schicht am Rand des Zuschnitts mit einer blassen Linie.
      final weit = feld.inflate(3);
      if (!leben || !sb.zeichneGrund(c, feld, grund)) grund(c, feld);
      if (leben) _renderGround(c, scene, cv, cull);
      final items = <_Ding>[
        if (leben)
          for (final d in dinge)
            if (d.feld.overlaps(feld)) d,
        for (final d in stehend)
          if (d.feld.overlaps(feld)) (tiefe: d.depth, rang: 0, feld: d.feld, malen: () => _drawStatic(c, d, scene, ruhig: !leben)),
      ]..sort((a, b) {
        final r = a.tiefe.compareTo(b.tiefe);
        return r != 0 ? r : a.rang.compareTo(b.rang);
      });
      for (final it in items) {
        it.malen();
      }
      if (tag) _lighting!.tageslicht(c, weit, schleier: schleier, fenster: _fensterLicht(scene, weit), fensterFarbe: _fensterFarbe(scene, tag: true));
      _sonne
        ?..belichten(c, weit)
        ..bahnen(c, weit, 0);
      if (!randUnten && rand != null && !_ganzInnen(scene, feld)) _ausserhalb(c, scene, weit, weit, rand);
    }

    if (_time - _wuenscheErfuellt > 0.25 || _time < _wuenscheErfuellt) {
      _wuenscheErfuellt = _time;
      scene.erfuelleWuensche();
    }
    sb.beginne(view.inflate(2));
    for (final d in dinge) {
      sb.bewegt(d.feld);
    }
    _bodenFelder(scene, cv).forEach(sb.bewegt);
    for (final d in scene.drawables) {
      if (!d.bounds.overlaps(cull)) continue;
      if (PropPainter.bewegtesFeld(d.prop) case final feld?) sb.bewegt(feld);
    }
    sb.abgleichen(stand: _standVon, malen: (c, feld, teile) => male(c, feld, teile, leben: false), jetzt: _time);
    sb.zeichne(canvas);
    _lebendig = true;
    for (final feld in sb.felder()) {
      canvas.save();
      canvas.clipRect(feld, doAntiAlias: false);
      male(canvas, feld, scene.drawables);
      canvas.restore();
    }
    _lebendig = false;
  }

  /// Ein Bild über der ganzen Karte, aber nur dort, wo eines der [felder] liegt.
  void _legeStellenweise(Canvas c, Image bild, double res, Offset ecke, Rect sicht, List<Rect> felder, Paint p) {
    final zelle = math.max(48.0, sicht.longestSide / 16);
    for (var y = sicht.top; y < sicht.bottom; y += zelle) {
      double? von;
      for (var x = sicht.left; ; x += zelle) {
        final voll = x < sicht.right && felder.any(Rect.fromLTWH(x, y, zelle, zelle).overlaps);
        if (voll) {
          von ??= x;
          continue;
        }
        if (von != null) {
          final ziel = Rect.fromLTRB(von, y, x, y + zelle).intersect(Rect.fromLTWH(ecke.dx, ecke.dy, bild.width / res, bild.height / res));
          if (ziel.width > 0 && ziel.height > 0) c.drawImageRect(bild, Rect.fromLTRB((ziel.left - ecke.dx) * res, (ziel.top - ecke.dy) * res, (ziel.right - ecke.dx) * res, (ziel.bottom - ecke.dy) * res), ziel, p);
          von = null;
        }
        if (x >= sicht.right) break;
      }
    }
  }

  /// Füllt [feld] ohne den Kreis um [mitte], in dem ohnehin nichts zu sehen wäre.
  void _fuelleRand(Canvas c, Rect feld, Offset mitte, double frei, Paint p) {
    p.isAntiAlias = false;
    const baender = 12;
    final hoch = feld.height / baender;
    for (var i = 0; i < baender; i++) {
      final o = feld.top + i * hoch, u = i == baender - 1 ? feld.bottom : o + hoch;
      final weg = math.max((o - mitte.dy).abs(), (u - mitte.dy).abs());
      if (weg >= frei) {
        c.drawRect(Rect.fromLTRB(feld.left, o, feld.right, u), p);
        continue;
      }
      final halb = math.sqrt(frei * frei - weg * weg);
      if (mitte.dx - halb > feld.left) c.drawRect(Rect.fromLTRB(feld.left, o, mitte.dx - halb, u), p);
      if (mitte.dx + halb < feld.right) c.drawRect(Rect.fromLTRB(mitte.dx + halb, o, feld.right, u), p);
    }
  }

  /// Liegt [feld] ganz in der Karte? Dann gibt es dort keinen Rand zu malen.
  bool _ganzInnen(StaticScene scene, Rect feld) {
    const zelle = 32.0;
    if (!identical(_innenSzene, scene)) {
      _innenSzene = scene;
      _innenZellen.clear();
    }
    final umriss = _kartenUmriss(scene);
    for (var y = (feld.top / zelle).floor(); y * zelle < feld.bottom; y++) {
      for (var x = (feld.left / zelle).floor(); x * zelle < feld.right; x++) {
        final innen = _innenZellen[(x, y)] ??= [
          for (final (dx, dy) in const [(0.0, 0.0), (1.0, 0.0), (0.0, 1.0), (1.0, 1.0), (0.5, 0.5)]) Offset((x + dx) * zelle, (y + dy) * zelle),
        ].every(umriss.contains);
        if (!innen) return false;
      }
    }
    return true;
  }

  /// Das Licht der Nacht: Festes als ein Bild, dazu [lights] und der Schein der Lampen.
  void _zeichneRuhigesLicht(
    Canvas canvas,
    Rect view,
    StaticScene scene, {
    required LightMode mode,
    required double darkness,
    required List<SceneLight> lights,
    required List<GlowLight> glows,
    required FestesLicht Function(Rect alles) festes,
    required bool aussen,
    double flash = 0,
  }) {
    // Etwas mehr als zu sehen ist: So reicht ein Bild ein paar Schritte weit.
    if (!identical(_lichtSzene, scene) || !_lichtFeld.contains(view.topLeft) || !_lichtFeld.contains(view.bottomRight)) {
      _lichtSzene = scene;
      _lichtFeld = view.inflate(math.max(160, view.longestSide * 0.3));
      _lichtGeprueft = -1;
    }
    final alles = _lichtFeld;
    _lighting!.renderRuhig(
      canvas,
      view,
      mode: mode,
      darkness: darkness,
      lights: lights,
      glows: glows,
      raeume: scene.scenario.map.rooms,
      flash: flash,
      feld: alles,
      aussen: aussen ? (c) => _lichtUmland(c, scene, alles, alles, Paint()..color = const Color(0xFFFFFFFF)) : null,
      // Lampen gehen selten an oder aus: Fünfmal in der Sekunde nachsehen reicht.
      festes: () {
        if (_lichtGeprueft >= 0 && (_time - _lichtGeprueft).abs() < 0.2) return null;
        _lichtGeprueft = _time;
        return festes(alles);
      },
    );
  }
}
