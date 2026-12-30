part of 'figur_rig.dart';

/// Sitzende Figur: Die Hüfte ruht auf der Sitzfläche, die Oberschenkel liegen in
/// Blickrichtung auf dem Boden der Welt, die Schienbeine hängen senkrecht. Sitze
/// schauen immer entlang der Kacheln, darum gibt es nur den Blick schräg nach
/// vorn und schräg nach hinten.
extension _SitzMaler on FigurRig {
  /// Halbe Dicke des Oberschenkels: So weit liegt die Hüfte über dem Sitz.
  static const _polster = 2.7;

  void _sitzend(Canvas c, _Pose p, _Pose kopf, double sitz, SitzTeil teil) {
    final huefte = -sitz - _polster * p.wm, tiefer = huefte - p.hueftY;
    final vorn = p.vorY >= 0;
    void oben(void Function() malen) {
      c.save();
      c.translate(p.gewicht * 0.4, tiefer - p.wippen);
      malen();
      c.restore();
    }

    void beine() {
      _sitzBein(c, p, huefte, sitz, fern: true);
      _sitzBein(c, p, huefte, sitz, fern: false);
      _schoss(c, p, huefte);
    }

    if (teil == SitzTeil.beine) return beine();
    if (!vorn && teil == SitzTeil.ganz) beine();
    if (teil == SitzTeil.rumpf) {
      for (final fern in const [true, false]) {
        _oberschenkel(c, p, huefte, fern: fern);
      }
      _schoss(c, p, huefte);
    }
    oben(() {
      _arm(c, p, p.fernSeite, hinten: true);
      _haarHinten(c, _kopfMitte(kopf), _Kopf._r, kopf);
      // Was im Stehen unter der Hüfte hängt, liegt jetzt auf dem Schoß.
      c.save();
      c.clipRect(Rect.fromLTRB(-40, -120, 40, p.hueftY + _polster + 0.6));
      _rumpf(c, p, ghost: false);
      c.restore();
    });
    if (vorn && teil == SitzTeil.ganz) beine();
    final decken = p.a.gewand.zier.contains(Zier.wolldecken);
    if (decken) _wolldecken(c, p, huefte: huefte, tiefer: tiefer - p.wippen);
    oben(() {
      if (!decken) _arm(c, p, p.nahSeite, hinten: false);
      if (p.a.gewand.zier.contains(Zier.stola)) _stola(c, p);
      _kopf(c, kopf);
      if (p.armVorKopf) _arm(c, p, p.nahSeite, hinten: false);
    });
  }

  /// Seitlicher Versatz eines Beins: das nahe liegt näher am Betrachter.
  Offset _versatz(_Pose p, bool fern) => Offset(-p.vorX.sign * (p.vorY >= 0 ? 1 : -1) * 2.0, 1.0) * (fern ? -1.0 : 1.0) * p.wm;

  /// Vom Rumpf bis zum Knie, flach auf dem Sitz.
  Offset _vor(_Pose p) => Offset(p.vorX, p.vorY) * (10.4 * p.hm);

  /// Nur der Teil auf der Sitzfläche, für die Ansicht von hinten.
  void _oberschenkel(Canvas c, _Pose p, double huefte, {required bool fern}) {
    final g = p.a.gewand, h = Offset(0, huefte) + _versatz(p, fern), knie = h + _vor(p) * 0.94;
    if (g.kleid) return;
    var stoff = _stoff(g.hose);
    if (fern) stoff = shade(stoff, -0.22);
    final w = (g.weiteHose ? 5.9 : g.engeHose ? 3.9 : 4.9) * p.wm;
    _schlauch(c, h, Offset.lerp(h, knie, 0.5)!, knie, w * 1.12, w * 1.1, w * 1.06, stoff);
  }

  void _sitzBein(Canvas c, _Pose p, double huefte, double sitz, {required bool fern}) {
    final a = p.a, g = a.gewand;
    final h = Offset(0, huefte) + _versatz(p, fern), knie = h + _vor(p);
    // Reichen die Beine nicht bis zum Boden, baumeln sie.
    final lang = math.min(-huefte - 0.9, (p.unterschenkel + 2.2) * 1.3);
    final fuss = knie.translate(p.vorX * (fern ? 0.6 : -0.6), lang), knoechel = fuss.translate(0, -2.2);
    var haut = g.kleid || g.kurzeHose ? mix(a.haut, const Color(0xFF33242C), g.kurzeHose || g.robe ? 0.12 : 0.5) : _stoff(g.hose);
    if (fern) haut = shade(haut, -0.22);
    final w = (g.kleid ? 3.7 : g.weiteHose ? 5.9 : g.engeHose ? 3.9 : 4.9) * p.wm;
    _schuh(c, p, fuss, fern, fern ? p.fernSeite : p.nahSeite);
    _schlauch(c, h, knie, knoechel, w * 1.12, w * 1.06, w * (g.weiteHose ? 1.02 : g.kleid ? 0.74 : 0.86), haut);
    if (g.kurzeHose) {
      final hose = _stoff(fern ? shade(g.hose, -0.22) : g.hose), ende = Offset.lerp(h, knie, 0.8)!;
      _schlauch(c, h, Offset.lerp(h, ende, 0.5)!, ende, w * 1.3, w * 1.3, w * 1.36, hose);
      final socke = Offset.lerp(knoechel, knie, 0.3)!;
      _schlauch(c, socke, Offset.lerp(socke, knoechel, 0.5)!, knoechel, w * 0.95, w * 0.92, w * 0.9, const Color(0xFFE6DFCF));
    } else if (g.kniehose) {
      _strumpf(c, knie, knoechel, w, fern, g.strumpf);
    } else if (!g.kleid) {
      c.drawLine(knoechel.translate(-w * 0.38, -1.4), knoechel.translate(w * 0.3, -0.8), _linie(withAlpha(shade(haut, -0.45), 0.5), 0.5));
    }
    if (g.schuhwerk == Schuhwerk.stiefel) {
      final schaft = _stoff(fern ? shade(g.schuh, -0.2) : g.schuh), oben = Offset.lerp(knoechel, knie, 0.42)!;
      _schlauch(c, oben, Offset.lerp(oben, knoechel, 0.5)!, knoechel.translate(0, 0.6), w, w * 0.96, w * 0.92, schaft);
    }
  }

  /// Mantelschöße und Röcke fallen über die Knie, kurze Jacken enden an der Hüfte.
  void _schoss(Canvas c, _Pose p, double huefte) {
    final g = p.a.gewand;
    if (g.saum >= 15) return;
    final fern = Offset(0, huefte) + _versatz(p, true), nah = Offset(0, huefte) + _versatz(p, false), vor = _vor(p) * (g.kleid ? 1.06 : 0.86);
    final dick = (g.kleid ? 3.4 : 3.2) * p.wm;
    // Ein Rock hängt vorn über die Knie, ein Mantel rutscht nur seitlich herab.
    final fall = (g.kleid ? (-huefte - g.saum * p.hm).clamp(3.0, 12.0) : 3.4) * 1.0, weit = p.vorX.sign * (g.kleid ? 1.2 : 0.2);
    final form = Path()
      ..moveTo(fern.dx - p.vorX.sign * 2.4, fern.dy - dick)
      ..lineTo(fern.dx + vor.dx, fern.dy + vor.dy - dick)
      ..quadraticBezierTo(fern.dx + vor.dx + p.vorX.sign * 2.6, fern.dy + vor.dy - dick + 0.4, fern.dx + vor.dx + p.vorX.sign * 2.6 + weit, fern.dy + vor.dy + fall)
      ..lineTo(nah.dx + vor.dx + p.vorX.sign * 1.6 + weit, nah.dy + vor.dy + fall + 0.8)
      ..quadraticBezierTo(nah.dx + vor.dx * 0.5, nah.dy + vor.dy * 0.6 + fall * 0.75 + 1.4, nah.dx - p.vorX.sign * 4.4 * p.wm, nah.dy + dick + 0.6)
      ..close();
    final stoff = _stoff(g.schnitt == Schnitt.latzhose || g.schnitt == Schnitt.schuerze ? g.unter : g.offeneJacke ?? g.farbe);
    _umriss(c, form, stoff, 1.5);
    c.drawPath(form, Paint()..shader = Gradient.linear(Offset(0, huefte - 4), Offset(0, huefte + fall + 7), [shade(stoff, 0.14), stoff, shade(stoff, -0.32)], const [0, 0.42, 1]));
    c.save();
    c.clipPath(form);
    final falte = _linie(withAlpha(shade(stoff, -0.5), 0.5), 0.7);
    for (final t in const [0.42, 0.74]) {
      final o = nah + vor * t;
      c.drawPath(Path()..moveTo(o.dx - p.vorX.sign * 1.4, o.dy - dick * 0.6)..quadraticBezierTo(o.dx, o.dy + 1.6, o.dx - p.vorX.sign * 0.4, o.dy + fall + 3), falte);
    }
    c.restore();
  }
}
