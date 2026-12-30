part of 'mordakte_game.dart';

/// Wer sich regt, kommt im Browser oben auf das fertige Bild.
///
/// Sonst entstand um jeden, der über den Markt geht, alles noch einmal: Boden, Häuser und Licht, bei einem vollen Platz
/// vier- bis fünfmal der ganze Schirm. Jetzt liegt nur noch die Figur selbst da, im selben Licht wie ihr Grund. Was vor ihr
/// steht, wird aus ihr herausgenommen: Dort zeigt sich, was ohnehin schon auf dem Schirm ist.
///
/// Wer sich im Schein der Taschenlampe, in der hellen Bahn eines Fensters oder am Rand der Karte regt, bekommt weiter sein
/// eigenes Feld ([_darfAufsBild]).
extension _AufDemBild on MordakteGame {
  /// Kommt, was sich in [feld] mit den Füßen bei [fuss] regt, einfach oben auf das Bild? [lampe] ist, wohin eine
  /// Taschenlampe reicht.
  bool _darfAufsBild(StaticScene scene, Rect feld, Offset fuss, {required bool tag, required bool innen, required Rect? lampe}) {
    if (!tag) return lampe == null || !lampe.overlaps(feld);
    final ort = Iso.toWorld(fuss.dx, fuss.dy), draussen = scene.map.roomAt(ort.dx.floor(), ort.dy.floor())?.outdoor ?? false;
    return (draussen || _fensterLicht(scene, feld).isEmpty) && (!innen || _ganzInnen(scene, feld));
  }

  /// Nimmt aus [dinge] und aus den Schatten heraus, was oben auf das fertige Bild kommt.
  _Aufgelegt _nimmAufsBild(StaticScene scene, List<_Ding> dinge, {required bool tag, required bool innen}) {
    final nacht = _nacht;
    // Beim Blitz und ohne fertiges Licht kommt es nachts erst danach über alles, auch über die Figuren.
    Rect? lampe;
    for (final l in nacht?.lights ?? const <SceneLight>[]) {
      final r = LightingRenderer.reichweite(l);
      lampe = lampe?.expandToInclude(r) ?? r;
    }
    bool darf(Rect feld, Offset fuss) => _darfAufsBild(scene, feld, fuss, tag: tag, innen: innen, lampe: lampe);
    final oben = <_Ding>[], rest = <_Ding>[];
    for (final d in dinge) {
      final r = _regsame[d.malen];
      // Wer nur dasteht, liegt schon im Bild. Vor einer Hauswand liefe die Sonne dort aber mitten durch ihn hindurch. Im
      // Schnee bräuchte dafür jeder seine eigene Ebene, bei einer ganzen Klasse am Kai wäre das zu viel.
      final ruht = _ruhende.containsKey(d.malen) && (!tag || (_sonne?.amSchnee ?? false) || (_sonne?.gleichmaessig(d.feld) ?? true));
      (r != null && !ruht && darf(d.feld, r.fuss) ? oben : rest).add(d);
    }
    oben.sort((a, b) => a.tiefe.compareTo(b.tiefe));
    final wuerfe = <({double x, double y, double breite, Wurf wurf, Rect feld})>[];
    for (var i = _schatten.length - 1; i >= 0; i--) {
      final f = _schatten[i];
      if (f.ruht) continue;
      final felder = [for (final w in f.wuerfe) wurfFelder(f.x, f.y, w, f.breite).reduce((a, b) => a.expandToInclude(b))];
      final fuss = Iso.toScreen(f.x, f.y);
      if (!felder.every((r) => darf(r, fuss))) continue;
      _schatten.removeAt(i);
      for (final (j, w) in f.wuerfe.indexed) {
        wuerfe.add((x: f.x, y: f.y, breite: f.breite, wurf: w, feld: felder[j]));
      }
    }
    return (oben: oben, rest: rest, schatten: wuerfe);
  }

  /// Legt [auf] über das fertige Bild: erst die Schatten auf den Boden, dann die Figuren von hinten nach vorn. Am Tag nimmt
  /// [farbe] das Licht vorweg, in der Sonne auf dem Schnee [schneelicht], nachts legt [licht] es über die Figur.
  void _legeAufsBild(Canvas c, StaticScene scene, Rect sicht, _Aufgelegt auf, {ColorFilter? Function(Offset o)? farbe, ImageFilter? Function(Offset o)? schneelicht, void Function(Canvas c)? licht}) {
    if (auf.oben.isEmpty && auf.schatten.isEmpty) return;
    final stehend = [for (final d in scene.drawables) if (d.feld.overlaps(sicht)) d];

    /// Zeichnet mit [malen] in [feld] und nimmt heraus, was davor steht. [selbst] färbt sich ohne Ebene.
    void lege(Rect feld, bool Function(double tiefe, int rang) davor, Offset fuss, {required bool selbst, ImageFilter? schnee, required void Function(Canvas c, ColorFilter? farbe) malen}) {
      final f = farbe?.call(fuss);
      final bilder = <StaticDrawable>[], andere = <void Function(Canvas c)>[];
      for (final d in stehend) {
        if (!d.feld.overlaps(feld) || !davor(d.depth, 0) || d.picture == null) continue;
        _nurBild(d) ? bilder.add(d) : andere.add((c) => _drawStatic(c, d, scene));
      }
      for (final d in auf.rest) {
        if (d.feld.overlaps(feld) && davor(d.tiefe, d.rang)) andere.add(d.malen);
      }
      if (selbst && licht == null && schnee == null && bilder.isEmpty && andere.isEmpty) return malen(c, f);
      final feldGanz = feld.inflate(1);
      c.saveLayer(feldGanz, schnee == null ? (Paint()..colorFilter = f) : (Paint()..imageFilter = schnee));
      c.clipRect(feldGanz, doAntiAlias: false);
      malen(c, null);
      for (final d in bilder) {
        final b = d.cut >= 1 && d.lowPicture != null ? d.lowBild! : d.bild!;
        b.seite?.benutzt = scene.runde;
        c.drawImageRect(b.bogen, b.quelle, b.ziel ?? d.bounds, _heraus);
      }
      if (andere.isNotEmpty) {
        c.saveLayer(feldGanz, _heraus);
        for (final m in andere) {
          m(c);
        }
        c.restore();
      }
      licht?.call(c);
      c.restore();
    }

    for (final s in auf.schatten) {
      if (!s.feld.overlaps(sicht)) continue;
      lege(s.feld, (_, _) => true, Iso.toScreen(s.x, s.y), selbst: true, malen: (c, farbe) {
        c.save();
        Iso.applyGround(c);
        figurSchatten(c, s.x, s.y, s.wurf, s.breite, farbe: farbe);
        c.restore();
      });
    }
    for (final d in auf.oben) {
      if (!d.feld.overlaps(sicht)) continue;
      final (:fuss, :alsBild) = _regsame[d.malen]!;
      lege(d.feld, (tiefe, rang) => tiefe > d.tiefe || (tiefe == d.tiefe && rang > d.rang), fuss, selbst: alsBild, schnee: schneelicht?.call(fuss), malen: (c, farbe) {
        _standfiguren.farbe = farbe;
        d.malen(c);
        _standfiguren.farbe = null;
      });
    }
  }

  static final _heraus = Paint()
    ..blendMode = BlendMode.dstOut
    ..filterQuality = FilterQuality.low;

  /// Besteht [d] gerade nur aus einem einzigen Bild vom Bogen?
  bool _nurBild(StaticDrawable d) {
    if (d.alpha < 0.99 || d.door != null || _ruettelnBei(d.x, d.y) != 0) return false;
    if (d.prop case final p?) {
      if (_dingGaenge[Pt(d.x, d.y)] != null || PropPainter.regung(p) != null) return false;
    }
    if (d.lowPicture != null && d.cut > 0.01) return d.cut >= 1 && d.lowBild != null;
    return d.bild != null;
  }
}

/// Was oben auf das Bild kommt, was weiter ein eigenes Feld braucht und die Schatten dazu.
typedef _Aufgelegt = ({List<_Ding> oben, List<_Ding> rest, List<({double x, double y, double breite, Wurf wurf, Rect feld})> schatten});
