part of 'figur_rig.dart';

/// Körper der Figur: Beine, Arme, Hände und die Kleidung nach dem [Gewand].
extension _Koerper on FigurRig {
  // --- Gemeinsame Pinsel ------------------------------------------------------

  /// Stoffe versinken im Dunkeln: sehr dunkle Farben leicht anheben.
  Color _stoff(Color f) {
    final l = luminance(f);
    return l > 0.2 ? f : mix(f, const Color(0xFF6A6A80), (0.2 - l) * 1.1);
  }

  Paint _linie(Color f, double w) => Paint()
    ..color = f
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Dunkle Eigenfarbe für Umrisse: weicher als Schwarz, trennt trotzdem.
  Color _rand(Color f) => mix(shade(f, -0.66), FigurRig._tinte, 0.45);

  void _umriss(Canvas c, Path p, Color f, [double w = 1.7]) => c.drawPath(p, _linie(_rand(f), w));

  /// Fläche mit Licht von oben links und Schatten unten rechts.
  void _koerperflaeche(Canvas c, Path p, Color f, Rect r) {
    c.drawPath(
      p,
      Paint()..shader = Gradient.linear(Offset(r.left, r.top), Offset(r.right, r.top + r.height * 0.75), [shade(f, 0.2), f, shade(f, -0.32)], const [0, 0.42, 1]),
    );
  }

  /// Schlauch über drei Punkte (Hüfte, Knie, Knöchel) mit eigener Weite: zwei
  /// Glieder mit rundem Gelenk, damit auch ein spitzer Winkel sauber bleibt.
  void _schlauch(Canvas c, Offset a, Offset m, Offset b, double wa, double wm, double wb, Color f) {
    Offset quer(Offset p, Offset q) {
      final d = q - p;
      final l = d.distance;
      return l < 1e-6 ? const Offset(0, 1) : Offset(-d.dy / l, d.dx / l);
    }

    // Alle Teilflächen laufen im Uhrzeigersinn: So bleibt die Summe ohne Löcher.
    Path glied(Offset p, Offset q, Offset n, double w1, double w2, double r) => Path()
      ..addPolygon([p - n * (w1 / 2), q - n * (w2 / 2), q + n * (w2 / 2), p + n * (w1 / 2)], true)
      ..addOval(Rect.fromCircle(center: p, radius: r));
    final n1 = quer(a, m), n2 = quer(m, b);
    final oben = glied(a, m, n1, wa, wm, wa / 2), unten = glied(m, b, n2, wm, wb, wm / 2);
    final rand = _linie(_rand(f), 1.5);
    c.drawPath(oben, rand);
    c.drawPath(unten, rand);
    // Licht von links oben, für jedes Glied quer zu seiner Richtung.
    Paint licht(Offset p, Offset q, Offset n) {
      final v = n.dx + n.dy * 0.6 < 0 ? -n : n;
      final o = (p + q) / 2;
      return Paint()..shader = Gradient.linear(o - v * (wm * 0.6), o + v * (wm * 0.6), [shade(f, 0.18), f, shade(f, -0.34)], const [0, 0.4, 1]);
    }

    c.drawPath(oben, licht(a, m, n1));
    c.drawPath(unten, licht(m, b, n2));
  }

  // --- Beine -----------------------------------------------------------------

  void _bein(Canvas c, _Pose p, double seite) {
    final a = p.a, g = a.gewand;
    // Von der Seite liegen die Hüften hintereinander, das ferne Bein etwas höher.
    final hueftX = seite * p.hueftBreite * 0.44 * (0.12 + 0.88 * p.frontAbs * p.frontAbs);
    final tief = seite == p.fernSeite ? -0.9 * p.seiteAbs : 0.0;
    final huefte = Offset(hueftX + p.gewicht + p.wiegen, p.hueftY + p.hm + tief - p.wippen + p.sinken);
    final phase = p.walk + (seite > 0 ? 0 : math.pi);
    final schwung = math.sin(phase) * p.move;
    // Fußziel: Schritt in Gehrichtung, in der Schwungphase angehoben, sonst am Boden.
    final heben = math.max(0.0, math.cos(phase)) * (2.8 + 1.0 * p.seiteAbs) * p.move;
    final ziel = Offset(
      hueftX * (1.04 + 0.45 * p.hocke) + schwung * 7.2 * p.vorX + (p.profil ? 0 : seite * 0.5) - (seite == p.fernSeite ? 3.0 * p.hocke * p.vorX : 0),
      -0.9 * p.hm + tief + schwung * 3.4 * p.vorY - heben,
    );
    final knie = _knie(huefte, ziel, p.oberschenkel, p.unterschenkel, p);
    final fern = p.profil && seite == p.fernSeite;
    var stoff = g.kleid || g.kurzeHose ? mix(a.haut, const Color(0xFF33242C), g.kurzeHose || g.robe ? 0.12 : 0.5) : _stoff(g.hose);
    if (fern) stoff = shade(stoff, -0.22);
    final w = (g.kleid ? 3.7 : g.weiteHose ? 5.9 : g.engeHose ? 3.9 : 4.9) * p.wm;
    final knoechel = ziel.translate(0, -2.2);
    _schuh(c, p, ziel, fern, seite);
    _schlauch(c, huefte, knie, knoechel, w * 1.12, w, w * (g.weiteHose ? 1.02 : g.kleid ? 0.74 : 0.86), stoff);
    if (g.kurzeHose) {
      // Hosenbein bis übers Knie, unten Socken.
      final hose = _stoff(fern ? shade(g.hose, -0.22) : g.hose);
      final ende = Offset.lerp(huefte, knie, 0.86)!;
      _schlauch(c, huefte, Offset.lerp(huefte, ende, 0.5)!, ende, w * 1.3, w * 1.3, w * 1.36, hose);
      final socke = Offset.lerp(knoechel, knie, 0.3)!;
      _schlauch(c, socke, Offset.lerp(socke, knoechel, 0.5)!, knoechel, w * 0.95, w * 0.92, w * 0.9, const Color(0xFFE6DFCF));
    } else if (g.kniehose) {
      _strumpf(c, knie, knoechel, w, fern);
    } else if (!g.kleid) {
      // Bügelfalte und Falten in der Kniekehle.
      c.drawLine(Offset.lerp(huefte, knie, 0.75)!.translate(-w * 0.1, 0), knie.translate(w * 0.28, 0.6), _linie(withAlpha(shade(stoff, -0.45), 0.55), 0.55));
      c.drawLine(knoechel.translate(-w * 0.38, -1.4), knoechel.translate(w * 0.3, -0.8), _linie(withAlpha(shade(stoff, -0.45), 0.5), 0.5));
    }
    if (g.schuhwerk == Schuhwerk.stiefel) {
      final schaft = _stoff(fern ? shade(g.schuh, -0.2) : g.schuh);
      final oben = Offset.lerp(knoechel, knie, 0.42)!;
      _schlauch(c, oben, Offset.lerp(oben, knoechel, 0.5)!, knoechel.translate(0, 0.6), w * 1.0, w * 0.96, w * 0.92, schaft);
    }
  }

  /// Weißer Strumpf unter der Kniehose, mit stattlicher Wade und Schleife am Knie.
  void _strumpf(Canvas c, Offset knie, Offset knoechel, double w, bool fern) {
    final oben = Offset.lerp(knie, knoechel, 0.1)!;
    _schlauch(c, oben, Offset.lerp(oben, knoechel, 0.4)!, knoechel, w * 0.9, w * 1.02, w * 0.72, fern ? const Color(0xFFD2CBC0) : const Color(0xFFF3EEE4));
    c.drawLine(oben.translate(-w * 0.44, 0), oben.translate(w * 0.44, 0), _linie(const Color(0xFFD9AE52), 0.9));
  }

  void _schuh(Canvas c, _Pose p, Offset fuss, bool fern, double seite) {
    final g = p.a.gewand;
    var f = _stoff(seite > 0 ? g.schuhZwei ?? g.schuh : g.schuh);
    if (fern) f = shade(f, -0.2);
    final laenge = (g.schuhwerk == Schuhwerk.pumps ? 5.2 : 6.0) * p.seiteAbs;
    final hacke = fuss.dx - p.vorX.sign * 1.4 * p.seiteAbs, spitze = fuss.dx + p.vorX * laenge;
    final l = math.min(hacke, spitze) - 2.1, r = math.max(hacke, spitze) + 2.1;
    final unten = fuss.dy + 1.0 + math.max(0.0, p.vorY) * 1.0;
    final vorn = p.vorX >= 0;
    final form = Path()
      ..moveTo(l, unten - 0.5)
      ..quadraticBezierTo(l - 0.2, unten - (vorn ? 3.6 : 2.4), l + 1.2, unten - (vorn ? 4.2 : 2.7))
      ..lineTo(r - 1.2, unten - (vorn ? 2.7 : 4.2))
      ..quadraticBezierTo(r + 0.2, unten - (vorn ? 2.4 : 3.6), r, unten - 0.5)
      ..quadraticBezierTo(r - 0.4, unten + 0.1, r - 1, unten)
      ..lineTo(l + 1, unten)
      ..quadraticBezierTo(l + 0.4, unten + 0.1, l, unten - 0.5)
      ..close();
    _umriss(c, form, f, 1.4);
    _koerperflaeche(c, form, f, Rect.fromLTRB(l, unten - 4, r, unten));
    // Sohle hell beim Turnschuh, sonst dunkel; dazu ein Glanzlicht.
    final sohle = g.schuhwerk == Schuhwerk.turnschuh ? const Color(0xFFF4F1EA) : shade(f, -0.5);
    c.drawLine(Offset(l + 0.8, unten - 0.3), Offset(r - 0.8, unten - 0.3), _linie(sohle, 0.9));
    final glanz = vorn ? r - 2.0 : l + 2.0;
    c.drawLine(Offset(glanz - 0.7, unten - 2.0), Offset(glanz + 0.5, unten - 1.9), _linie(const Color(0x66FFFFFF), 0.6));
  }

  /// Knie über zwei Glieder (Kreisschnitt); das Knie zeigt nach vorn.
  Offset _knie(Offset h, Offset f, double lo, double lu, _Pose p) {
    var d = f - h;
    var dist = d.distance;
    final maxL = lo + lu - 0.05;
    if (dist > maxL) {
      d = d / dist * maxL;
      dist = maxL;
    }
    if (dist < 0.5) return h.translate(0, lo);
    final aa = (lo * lo - lu * lu + dist * dist) / (2 * dist);
    final hh = math.sqrt(math.max(0.0, lo * lo - aa * aa));
    final mitte = h + d / dist * aa;
    var senk = Offset(-d.dy / dist, d.dx / dist);
    final vor = p.profil ? p.vorX : (p.vorX.abs() < 0.2 ? 0.2 : p.vorX);
    if (senk.dx * vor < 0) senk = -senk;
    // Frontal beugt sich das Knie kaum zur Seite.
    return mitte + senk * hh * (0.35 + 0.65 * p.seiteAbs);
  }

  // --- Arme ------------------------------------------------------------------

  void _arm(Canvas c, _Pose p, double seite, {required bool hinten}) {
    final a = p.a, g = a.gewand;
    final schulter = Offset(seite * p.schulterBreite * (p.profil ? 0.2 : 0.84), p.schulterY + 3.2);
    final phase = p.walk + (seite > 0 ? math.pi : 0);
    var oben = math.sin(phase) * 0.46 * p.move + 0.04;
    var ellbogen = 0.26 + 0.36 * p.move;
    var handOffen = false;
    // Gesten: die Hand auf der Seite des Ziels.
    final gestenSeite = p.profil ? p.nahSeite : (p.seite >= 0 ? 1.0 : -1.0);
    if ((p.befragen || p.suchen) && seite == gestenSeite && !hinten) {
      final wackeln = 0.08 * math.sin(p.handlungsZeit * 3);
      oben = (p.suchen ? 1.15 : 0.95) + wackeln;
      ellbogen = p.suchen ? 0.55 : 0.85 + 0.15 * math.sin(p.handlungsZeit * 2.3);
      handOffen = p.befragen;
    }
    if (p.taetigkeit == Taetigkeit.reden && p.grad > 0.5) handOffen = true;
    final lo = p.oberarm, lu = p.unterarm;
    var ell = schulter + _armRichtung(p, oben, seite) * lo;
    var hand = ell + _armRichtung(p, oben + ellbogen, seite, unten: true) * lu;
    var unterarmRichtung = _armRichtung(p, oben + ellbogen, seite, unten: true);
    // Tätigkeiten im Stand: die Hand fährt zu einem Ziel vor dem Körper, der
    // Ellbogen folgt (zwei Glieder, Ellbogen nach außen bzw. hinten).
    // Den Schirm hält die freie Hand vor der Brust, auch im Gehen.
    final haelt = p.schirm && seite == -gestenSeite;
    final ziel = haelt ? _schirmhand(p, seite) : (p.grad > 0.001 ? _taetigkeitsHand(p, seite, gestenSeite) : null) ?? (p.sitzt ? _schosshand(p, hinten) : null);
    if (ziel != null) {
      hand = Offset.lerp(p.sitzt ? _schosshand(p, hinten) : hand, ziel, haelt ? 1 : p.grad)!;
      ell = _ellbogen(schulter, hand, lo, lu, p, seite);
      // Zum Mund gehoben zeigt der Oberarm nach vorn: Der Ellbogen bleibt unten.
      if (p.taetigkeit == Taetigkeit.tasse && seite == gestenSeite) {
        ell = Offset.lerp(ell, schulter + Offset(p.profil ? p.vorX * 3.4 : seite * 2.0, 5.2), p.schluck * p.grad)!;
      }
      final d = hand - ell;
      unterarmRichtung = d.distance < 1e-6 ? unterarmRichtung : d / d.distance;
    }
    // Weste, Schürze und Latzhose lassen den Ärmel des Unterteils sehen.
    var stoff = _stoff((g.offeneWeste ? null : g.offeneJacke) ?? (g.aermelUnten ? g.unter : g.farbe));
    stoff = shade(stoff, hinten ? -0.26 : -0.05);
    final haut = hinten ? shade(a.haut, -0.24) : shade(a.haut, -0.04);
    final dick = (g.gesteppt && !g.aermelUnten || g.schnitt == Schnitt.kapuzenpulli || g.unterteil == Unterteil.kapuze && g.aermelUnten ? 5.7 : g.kleid ? 4.5 : 5.1) * p.wm;
    final handPunkt = hand + unterarmRichtung * 1.7;
    _hand(c, p, handPunkt, unterarmRichtung, g.handschuhe ? (hinten ? const Color(0xFFC9C4BA) : const Color(0xFFF1EDE4)) : haut, seite, handOffen);
    if (g.hochgekrempelt) {
      _schlauch(c, Offset.lerp(ell, hand, 0.1)!, Offset.lerp(ell, hand, 0.55)!, hand, dick * 0.72, dick * 0.68, dick * 0.56, haut);
      final ende = Offset.lerp(ell, hand, 0.24)!;
      _schlauch(c, schulter, ell, ende, dick, dick * 0.94, dick * 0.98, stoff);
      final q = Offset(-unterarmRichtung.dy, unterarmRichtung.dx) * (dick * 0.48);
      c.drawLine(ende - q, ende + q, _linie(shade(stoff, 0.12), 1.7));
    } else {
      _schlauch(c, schulter, ell, hand, dick, dick * 0.9, dick * 0.74, stoff);
      // Bündchen oder Manschette.
      final q = Offset(-unterarmRichtung.dy, unterarmRichtung.dx) * (dick * 0.36);
      final m = hand - unterarmRichtung * 0.3;
      final buendchen = switch (g.schnitt) {
        Schnitt.anzug || Schnitt.gehrock when !g.leder => a.hemd,
        Schnitt.uniform => const Color(0xFFD2A64A),
        _ => shade(stoff, -0.22),
      };
      c.drawLine(m - q, m + q, _linie(buendchen, 1.3));
      if (g.gesteppt && !g.aermelUnten) {
        for (final t in const [0.3, 0.75]) {
          final o = Offset.lerp(schulter, ell, t)!;
          c.drawLine(o.translate(-dick * 0.42, 0.4), o.translate(dick * 0.42, 0.4), _linie(withAlpha(shade(stoff, -0.5), 0.6), 0.6));
        }
      }
      if (g.kariert) {
        for (final t in const [0.25, 0.6, 0.95]) {
          final o = Offset.lerp(schulter, ell, t)!;
          c.drawLine(o.translate(-dick * 0.4, 0.3), o.translate(dick * 0.4, 0.3), _linie(const Color(0x66100C10), 1.1));
        }
      }
      if (g.gestreift && (g.aermelUnten || g.schnitt == Schnitt.hemd)) {
        for (final o in const [-0.28, 0.0, 0.28]) {
          final streif = _linie(const Color(0x993E5E8E), 0.7);
          c.drawLine(schulter.translate(dick * o, 0.6), ell.translate(dick * o * 0.9, 0), streif);
          c.drawLine(ell.translate(dick * o * 0.9, 0), hand.translate(dick * o * 0.7, -0.8), streif);
        }
      }
      if (g.leder) c.drawLine(schulter.translate(-dick * 0.2, 1), ell.translate(-dick * 0.2, -1), _linie(const Color(0x38FFFFFF), 0.8));
    }
    // Schulter: Der Ärmel geht ohne Naht in den Rumpf über.
    if (!p.profil && !g.aermelUnten && !g.kariert && !g.gesteppt && g.offeneJacke == null) {
      final o = Offset(seite * p.schulterBreite * 0.66, p.schulterY + 4.0);
      c.drawCircle(o, dick * 0.5, Paint()..shader = Gradient.radial(o, dick * 0.5, [withAlpha(stoff, 0.9), withAlpha(stoff, 0.8), withAlpha(stoff, 0)], const [0, 0.5, 1]));
    }
    // Falten in der Armbeuge.
    c.drawLine(ell.translate(-dick * 0.3, 0.5), ell.translate(dick * 0.2, -0.4), _linie(withAlpha(shade(stoff, -0.5), 0.5), 0.55));
    _zierArm(c, p, seite, ell, hand, dick);
    if ((p.suchen || p.taetigkeit == Taetigkeit.jubel && p.grad > 0.4) && seite == gestenSeite && !hinten) _lupe(c, handPunkt, p);
    final gibt = p.taetigkeit == Taetigkeit.geben && p.grad > 0.4;
    // Von der Seite verdeckt der Mantel die ferne Hand: Was jemand bei sich hat, trägt dann die nahe, solange sie frei ist.
    final nah = gibt || p.profil && p.traegt != null && !p.suchen && !p.befragen && (p.grad < 0.15 || _taetigkeitsHand(p, gestenSeite, gestenSeite) == null);
    if (p.traegt ?? g.last case final last? when seite == (nah ? gestenSeite : -gestenSeite) && (ziel == null || gibt || p.grad < 0.15 || p.traegt != null && _taetigkeitsHand(p, seite, gestenSeite) == null)) _last(c, p, last, handPunkt);
    if (ziel != null && !haelt && p.grad > 0.4) _requisit(c, p, seite, gestenSeite, handPunkt, hand - unterarmRichtung * 1.4);
  }

  void _hand(Canvas c, _Pose p, Offset o, Offset richtung, Color haut, double seite, bool offen) {
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(math.atan2(richtung.dy, richtung.dx) - math.pi / 2);
    final form = Path()
      ..moveTo(-1.5, -1.9)
      ..quadraticBezierTo(-2.0, 0.6, -1.2, offen ? 2.9 : 2.0)
      ..quadraticBezierTo(0, offen ? 3.6 : 2.7, 1.2, offen ? 2.9 : 2.0)
      ..quadraticBezierTo(2.0, 0.6, 1.5, -1.9)
      ..close();
    final daumen = Path()..addOval(Rect.fromCenter(center: Offset(-seite * (offen ? 2.1 : 1.6), 0.1), width: 1.3, height: 2.6));
    _umriss(c, form, haut, 1.2);
    _umriss(c, daumen, haut, 1.0);
    final fuellen = Paint()..color = haut;
    c.drawPath(daumen, fuellen);
    c.drawPath(form, fuellen);
    c.drawLine(const Offset(0.1, 0.9), Offset(0.1, offen ? 2.9 : 2.1), _linie(withAlpha(shade(haut, -0.4), 0.6), 0.4));
    c.restore();
  }

  /// Handziel einer Tätigkeit (Rumpfkoordinaten) oder `null` für diesen Arm.
  Offset? _taetigkeitsHand(_Pose p, double seite, double gestenSeite) {
    final brust = p.schulterY + 11.0;
    final vor = p.vorX * 5.0;
    final halte = -gestenSeite;
    switch (p.taetigkeit) {
      case Taetigkeit.keine || Taetigkeit.umsehen || Taetigkeit.zuhoeren || Taetigkeit.schlafen || Taetigkeit.lauschen || Taetigkeit.schwimmen:
        return null;
      case Taetigkeit.putzen:
        // Eine Hand hält das gute Stück, die andere reibt mit dem Tuch im Kreis.
        if (seite == halte) return Offset(seite * 2.2 + vor, brust + 2.4);
        return Offset(seite * 0.2 + vor * 1.25 + math.sin(p.tz * 6) * 1.7, brust + 0.8 + math.cos(p.tz * 6) * 1.1);
      case Taetigkeit.wischen:
        // Weit vor dem Körper hin und her, die andere Hand bleibt, wo sie ist.
        if (seite != gestenSeite) return null;
        final hin = math.sin(p.tz * 3.4);
        return Offset(p.profil ? p.vorX * (9.6 + hin * 2.6) : seite * (4.6 + hin * 4.2) + p.vorX * 4, brust + 4.6 + math.cos(p.tz * 6.8) * 0.5 + math.max(0.0, p.vorY) * 1.6);
      case Taetigkeit.fegen:
        final stiel = _besen(p);
        return Offset.lerp(stiel.$1, stiel.$2, seite == gestenSeite ? 0.13 : 0.42);
      case Taetigkeit.schaufeln || Taetigkeit.kohlen:
        final stiel = _schaufel(p);
        return Offset.lerp(stiel.$1, stiel.$2, seite == gestenSeite ? 0.06 : 0.5);
      case Taetigkeit.ruehren:
        // Eine Hand am Topf, die andere führt den Löffel im Kreis.
        if (seite == halte) return Offset(p.profil ? p.vorX * 5.6 : p.vorX * 4.6 + seite * 4.4, brust + 5.0);
        return Offset(p.vorX * (p.profil ? 8.6 : 4.8) + math.sin(p.tz * 4) * 1.7, brust - 2.4 + math.cos(p.tz * 4) * 0.7);
      case Taetigkeit.falten:
        // Die Kanten kommen zusammen, das Tuch wird halb so groß, und noch einmal von vorn.
        return Offset(p.profil ? p.vorX * (8.0 + (seite == gestenSeite ? 0.8 : 0)) : seite * (1.0 + 4.6 * _tuchbreite(p)) + p.vorX * 4, brust + 1.4 - (p.profil && seite == gestenSeite ? 1.6 : 0));
      case Taetigkeit.schaelen:
        if (seite == halte) return Offset(seite * 2.0 + vor * 1.2, brust + 3.4);
        return Offset(seite * 0.8 + vor * 1.35 + math.sin(p.tz * 3.2) * 0.6, brust + 2.2 + math.sin(p.tz * 3.2) * 1.5);
      case Taetigkeit.schneiden:
        // Eine Hand hält fest, die andere geht auf und ab und rückt dabei weiter.
        if (seite == halte) return Offset(p.profil ? p.vorX * 10.4 : p.vorX * 5 + seite * 3.2, brust + 5.2);
        return Offset(p.profil ? p.vorX * (6.6 + (p.tz * 0.5 % 1) * 1.8) : p.vorX * 5 + seite * (3.6 - (p.tz * 0.5 % 1) * 2.4), brust + 4.6 - math.sin(p.tz * 7).abs() * 2.2);
      case Taetigkeit.sortieren:
        // Vom Stapel nehmen, ansehen, einmal links und einmal rechts ablegen.
        if (seite == halte) return Offset(seite * 2.6 + vor * 1.1, brust + 2.6);
        return Offset(p.profil ? p.vorX * (5.2 + _ablage(p).$1 * 5.6) : seite * (0.6 + _ablage(p).$1 * (_ablage(p).$2 ? 6.4 : 3.0)) + vor * 1.2, brust + 1.6 + _ablage(p).$1 * 3.4);
      case Taetigkeit.zaehlen:
        // Der Finger tippt in die Luft, eins, zwei, drei, vier, und fängt wieder vorn an.
        if (seite != gestenSeite) return null;
        final tipp = math.sin((p.tz * 1.4 % 1) * math.pi) * 1.5, nr = (p.tz * 1.4).floor() % 5;
        return Offset(p.profil ? p.vorX * (9.4 + nr * 0.6) : seite * (6.4 - nr * 2.0) + p.vorX * 6, brust - 2.6 + tipp + math.max(0.0, p.vorY) * 1.6);
      case Taetigkeit.essen:
        if (seite == halte) return p.profil ? Offset(p.vorX * 9.0, brust + 3.6) : Offset(seite * 2.6 + vor, brust + 2.8);
        return Offset.lerp(Offset(seite * 1.0 + vor * 1.1, brust + 0.8), Offset(seite * 1.4 + p.vorX * 3.6, p.kopfY + 6.8), p.schluck);
      case Taetigkeit.malen:
        // Kleine Striche in Augenhöhe, dazwischen ein Griff zur Farbe.
        if (seite == halte) return Offset(seite * 3.4 + vor, brust + 3.4);
        final holt = p.tz % 6.0 > 5.0 ? math.sin((p.tz % 6.0 - 5.0) * math.pi) : 0.0;
        return Offset.lerp(Offset(p.profil ? p.vorX * (10.4 + math.sin(p.tz * 5.2) * 0.7) : seite * (4.6 + math.sin(p.tz * 2.6) * 1.6) + p.vorX * 5, p.schulterY + 2.4 + math.cos(p.tz * 5.2) * 1.8),
            Offset(vor * 1.1, brust + 2.0), holt);
      case Taetigkeit.kurbeln:
        // Beide Hände am Griff, rund und rund.
        return Offset(p.profil ? p.vorX * (8.0 + (seite == gestenSeite ? 0.8 : 0)) : seite * 1.6 + p.vorX * 6, brust + 2.4) + Offset(math.cos(p.tz * 4.4) * 2.6, math.sin(p.tz * 4.4) * 3.0);
      case Taetigkeit.klopfen:
        // Zweimal kurz, dann hinhören.
        if (seite != gestenSeite) return null;
        final t = p.tz % 2.6, schlag = t < 0.7 ? math.sin(t / 0.35 * math.pi).abs() : 0.0;
        return Offset(p.profil ? p.vorX * (8.2 + schlag * 3.0) : seite * 5.6 + p.vorX * (5 + schlag * 2.6), p.schulterY + 3.6 + math.max(0.0, p.vorY) * schlag * 1.8);
      case Taetigkeit.buegeln:
        if (seite == halte) return Offset(p.profil ? p.vorX * 5.4 : p.vorX * 4 + seite * 5.4, brust + 5.8);
        final hin = math.sin(p.tz * 1.8);
        return Offset(p.profil ? p.vorX * (8.8 + hin * 2.4) : seite * (1.6 + hin * 3.4) + p.vorX * 5, brust + 4.2);
      case Taetigkeit.greifen:
        // Ein Griff nach vorn und ein kurzer Ruck zurück.
        if (seite != gestenSeite) return null;
        final zug = p.tz < 0.22 ? 0.0 : math.sin(math.min(1.0, (p.tz - 0.22) / 0.4) * math.pi);
        return Offset(p.profil ? p.vorX * (11.5 - zug * 4) : seite * 3.0 + p.vorX * (8 - zug * 3), brust + 2.0 + math.max(0.0, p.vorY) * 2.4 * (1 - zug));
      case Taetigkeit.ruetteln:
        // Mit beiden Händen anpacken und schütteln.
        final hin = math.sin(p.tz * 26) * 1.7;
        return Offset(p.profil ? p.vorX * (10.0 + hin + (seite == gestenSeite ? 0.8 : 0)) : seite * 3.8 + p.vorX * 6 + hin * 0.8, brust + (seite == gestenSeite ? 1.4 : -1.6) + math.max(0.0, p.vorY) * 1.8 + math.cos(p.tz * 26) * 0.4);
      case Taetigkeit.musizieren:
        // Die Hände wandern über die Tasten, eine nach der anderen schlägt an.
        final schlag = math.max(0.0, math.sin(p.tz * 13 + (seite == gestenSeite ? 0 : math.pi))) * 2.0;
        final weg = math.sin(p.tz * 4.2 + seite) * 1.5;
        return Offset(p.profil ? p.vorX * (9.4 + (seite == gestenSeite ? 1.0 : 0) + weg * 0.3) : seite * 4.2 + p.vorX * 4 + weg, brust + 4.6 - schlag + math.max(0.0, p.vorY) * 1.4);
      case Taetigkeit.stricken:
        return Offset(seite * (p.profil ? 0.7 : 2.7) + vor * 1.15, brust + 4.4 + math.sin(p.tz * 7 + seite * 1.4) * 0.6);
      case Taetigkeit.lesen:
        if (p.profil) return Offset(p.vorX * (6.4 + (seite == gestenSeite ? 0.8 : 0)), brust + (seite == gestenSeite ? 2.4 : 1.0));
        return Offset(seite * 4.0 + p.vorX * 3, brust + 2.2);
      case Taetigkeit.einschenken:
        // Aus großer Höhe, ohne einen Tropfen daneben.
        if (seite == halte) return Offset(p.profil ? p.vorX * 8.2 : p.vorX * 5 + seite * 1.6, brust + 6.6);
        return Offset(p.profil ? p.vorX * 5.4 : seite * 5.0 + p.vorX * 3, brust - 3.6 - 1.8 * _guss(p));
      case Taetigkeit.telefon:
        return seite == gestenSeite ? Offset(p.profil ? -p.vorX * 0.4 : seite * 7.0 + p.vorX * 1.2, p.kopfY + 5.4) : null;
      case Taetigkeit.reden:
        // Die Hand malt die Worte mit; lebhafte Leute nehmen beide Hände.
        final lebhaft = p.a.variante % 3 == 0;
        if (seite == halte && !lebhaft) return null;
        final t = p.tz * (seite == halte ? 2.3 : 2.7) + (seite == halte ? 1.1 : 0);
        final auf = 0.5 + 0.5 * math.sin(t);
        final weit = 0.5 + 0.5 * math.sin(t * 0.63 + 0.8);
        return p.profil
            ? Offset(p.vorX * (6.5 + weit * 3.5) + (seite == halte ? 1.2 : 0), brust + 4.0 - auf * 5.5)
            : Offset(seite * (3.2 + weit * 7.0) + vor * 1.2, brust + 4.0 - auf * 5.5);
      case Taetigkeit.lachen:
        // Eine Hand geht an den Bauch.
        return seite == gestenSeite ? Offset(seite * 0.6 + vor * 0.8, brust + 5.0) : null;
      case Taetigkeit.jubel:
        // Die Lupe hoch neben den Hut, die andere Hand in die Hüfte.
        if (seite == gestenSeite) return Offset(p.profil ? p.vorX * 9.5 : seite * 12.5, p.kopfY + 1.5 + math.sin(p.tz * 7) * 1.2);
        return p.profil ? Offset(-p.vorX * 1.5, p.hueftY - 1.5) : Offset(seite * p.schulterBreite * 0.95, p.hueftY - 2.5);
      case Taetigkeit.hurra:
        // Beide Arme hoch, die Hände winken neben dem Kopf.
        final winken = math.sin(p.tz * 9 + seite * 1.3);
        return Offset(p.profil ? p.vorX * (6 + seite * 2) : seite * (p.schulterBreite + 5.5 + winken * 1.4), p.kopfY - 5.5 + winken.abs() * 1.2);
      case Taetigkeit.uhr:
        // Handgelenk vor die Brust, der Blick geht hinunter.
        return seite == halte ? Offset(seite * 1.6 + vor, brust) : null;
      case Taetigkeit.notiz:
        if (seite == halte) return Offset(seite * 2.4 + vor, brust + 1.2);
        final kritzeln = Offset(math.sin(p.tz * 9) * 0.6, math.sin(p.tz * 13) * 0.35);
        return Offset(seite * 0.4 + vor * 1.1, brust + 0.6) + kritzeln;
      case Taetigkeit.tasse:
        if (seite == halte) return Offset(seite * 2.6 + vor, brust + 2.6);
        final s = p.schluck;
        return Offset.lerp(Offset(seite * 1.4 + vor, brust + 1.6), Offset(seite * 0.6 + p.vorX * 3.4, p.kopfY + 6.4), s);
      case Taetigkeit.zeitung:
        // Beide Hände halten das Blatt an den Rändern.
        return p.profil ? Offset(p.vorX * (8.5 + (seite == gestenSeite ? 0.6 : 0)), p.schulterY + (seite == gestenSeite ? 9.5 : 6.5)) : Offset(seite * 7.2 + p.vorX * 3, p.schulterY + 7.0);
      case Taetigkeit.geben:
        return seite == gestenSeite ? Offset(p.profil ? p.vorX * 12.0 : seite * 5.0 + p.vorX * 7, brust - 1.5 + math.max(0.0, p.vorY) * 2) : null;
      case Taetigkeit.winken:
        if (seite != gestenSeite) return null;
        return Offset(p.profil ? p.vorX * 7.0 : seite * (p.schulterBreite + 4.5), p.kopfY - 3.0) + Offset(math.sin(p.tz * 8) * 2.4, math.cos(p.tz * 8).abs() * 0.8);
      case Taetigkeit.tanz:
        // Tanzhaltung: eine Hand oben in der des anderen, eine an dessen Schulter.
        return Offset(p.profil ? p.vorX * (9.5 - (seite == gestenSeite ? 0 : 1.5)) : seite * 6.0 + p.vorX * 5, p.schulterY + (seite == gestenSeite ? 2.2 : 5.6));
      case Taetigkeit.foto:
        return Offset(p.profil ? p.vorX * 8.0 : seite * 3.6 + p.vorX * 3.5, p.kopfY + 3.4);
      case Taetigkeit.seil:
        // Beide Hände vor dem Bauch, dazwischen läuft das Seil durch.
        return Offset(p.profil ? p.vorX * (seite == gestenSeite ? 10.0 : 6.0) : seite * 6.2 + p.vorX * 3, brust + 4.0);
      case Taetigkeit.kette:
        // Die Arme weit zur Seite, für die Hände der Nachbarn.
        return Offset(p.profil ? p.vorX * (seite == gestenSeite ? 12.0 : -9.0) : seite * (p.schulterBreite + 6.5), brust + 5.0);
      case Taetigkeit.verschraenkt:
        // Unterarme kreuzen vor der Brust; im Profil liegen beide Hände vorn.
        return p.profil
            ? Offset(vor * 0.7, brust - 1.0 + (seite == halte ? 0.8 : 0))
            : Offset(-seite * p.schulterBreite * 0.52, brust - 1.4 + (seite > 0 ? 0.9 : 0));
    }
  }

  /// Der Besen, vom Ende des Stiels bis zu den Borsten auf dem Boden.
  (Offset, Offset) _besen(_Pose p) {
    final hin = math.sin(p.tz * 2.4);
    return (Offset(p.vorX * 3.6 - hin * 1.4, p.schulterY + 4.5), Offset(p.vorX * 11 + hin * 5.5, -0.6 + math.max(0.0, p.vorY) * 3.2));
  }

  /// Die Schaufel, vom Griff bis zum Blatt: hineinstechen, anheben, zur Seite werfen.
  (Offset, Offset, double) _schaufel(_Pose p) {
    final t = p.tz % 2.2 / 2.2;
    final heben = t < 0.3 ? 0.0 : t < 0.55 ? _weich((t - 0.3) / 0.25) : t < 0.72 ? 1.0 : 1 - _weich((t - 0.72) / 0.28);
    final stich = t < 0.3 ? math.sin(t / 0.3 * math.pi) : 0.0, wurf = t < 0.55 || t > 0.9 ? 0.0 : math.sin((t - 0.55) / 0.35 * math.pi);
    return (
      Offset(p.vorX * (2.6 + stich * 1.6) - wurf * 1.2, p.schulterY + 8.6 + heben * 1.6),
      Offset(p.vorX * (11.5 + stich * 2.4) + wurf * (p.profil ? p.vorX * 3.4 : 6.0), -0.4 + math.max(0.0, p.vorY) * 3.4 - heben * 9.0 - wurf * 2.2),
      t < 0.28 || t > 0.66 ? 0.0 : 1.0,
    );
  }

  static double _weich(double t) => t * t * (3 - 2 * t);

  /// Wie breit das Tuch gerade noch ist (1 = ganz offen).
  double _tuchbreite(_Pose p) {
    final t = p.tz % 3.6 / 3.6;
    return t < 0.25 ? 1.0 : t < 0.5 ? 1 - _weich((t - 0.25) / 0.25) * 0.55 : t < 0.65 ? 0.45 : t < 0.85 ? 0.45 - _weich((t - 0.65) / 0.2) * 0.2 : 0.25 + _weich((t - 0.85) / 0.15) * 0.75;
  }

  /// Wie weit die Hand schon bei der Ablage ist, und ob es die ferne ist.
  (double, bool) _ablage(_Pose p) {
    final t = p.tz % 1.8 / 1.8;
    return (t < 0.4 ? 0.0 : t < 0.65 ? _weich((t - 0.4) / 0.25) : t < 0.75 ? 1.0 : 1 - _weich((t - 0.75) / 0.25), (p.tz / 1.8).floor().isEven);
  }

  /// Wie hoch die Kanne gerade steht: Alle fünf Sekunden wird ein Glas voll.
  double _guss(_Pose p) {
    final t = p.tz % 5.0;
    return (math.min(t, 3.0 - t) / 0.7).clamp(0.0, 1.0);
  }

  /// Im Sitzen ruht jede Hand auf ihrem Oberschenkel.
  Offset _schosshand(_Pose p, bool hinten) => Offset(p.vorX * (hinten ? 7.6 : 6.4), p.hueftY - (hinten ? 2.6 : 1.4) + p.vorY * 5);

  Offset _schirmhand(_Pose p, double seite) => Offset(p.profil ? p.vorX * 5.0 : seite * 4.2 + p.vorX * 2, p.schulterY + 8.5);

  /// Ellbogen über zwei Glieder: nach außen (frontal) bzw. nach hinten (Profil).
  Offset _ellbogen(Offset s, Offset h, double lo, double lu, _Pose p, double seite) {
    var d = h - s;
    var dist = d.distance;
    final maxL = lo + lu - 0.05;
    if (dist > maxL) {
      d = d / dist * maxL;
      dist = maxL;
    }
    if (dist < 0.5) return s.translate(0, lo);
    final aa = (lo * lo - lu * lu + dist * dist) / (2 * dist);
    final hh = math.sqrt(math.max(0.0, lo * lo - aa * aa));
    final mitte = s + d / dist * aa;
    var senk = Offset(-d.dy / dist, d.dx / dist);
    final aussen = p.profil ? -p.vorX : seite;
    if (senk.dx * aussen < 0) senk = -senk;
    return mitte + senk * hh;
  }

  /// Schwingt in Gehrichtung; frontal stehen die Oberarme leicht ab und die
  /// Unterarme fallen wieder zum Körper.
  Offset _armRichtung(_Pose p, double w, double seite, {bool unten = false}) {
    final aussen = p.profil ? 0.0 : seite * (unten ? 0.02 : 0.2) * (0.4 + 0.6 * p.frontAbs);
    return Offset(math.sin(w) * p.vorX + aussen, math.cos(w) + math.sin(w) * p.vorY * 0.4 - (w > 0.8 ? math.sin(w) * 0.25 : 0));
  }

  /// Kleine Dinge in der Hand: Taschenuhr, Notizbuch und Bleistift, Tasse, Tuch, Strickzeug.
  void _requisit(Canvas c, _Pose p, double seite, double gestenSeite, Offset hand, Offset gelenk) {
    final halte = -gestenSeite;
    final kontur = _linie(withAlpha(FigurRig._tinte, 0.7), 0.6);
    // Was beide Hände halten, kommt mit dem Arm, der zuletzt gezeichnet wird.
    final zuletzt = seite == (p.profil ? p.nahSeite : 1.0);
    switch (p.taetigkeit) {
      case Taetigkeit.zeitung when zuletzt:
        _zeitung(c, p, kontur);
      case Taetigkeit.foto when zuletzt && p.front > -0.2:
        final m = Offset(p.vorX * (p.profil ? 7.6 : 4.0), p.kopfY + 1.8);
        final r = Rect.fromCenter(center: m, width: p.profil ? 4.4 : 7.6, height: 5.0);
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.9)), Paint()..color = const Color(0xFF2B2A30));
        c.drawRect(Rect.fromLTRB(r.left, r.top, r.right, r.top + 1.3), Paint()..color = const Color(0xFFB9B4AA));
        final glas = p.profil ? r.centerRight.translate(p.vorX < 0 ? -r.width - 0.6 : 0.6, 0.4) : m.translate(0, 0.5);
        c.drawCircle(glas, 1.7, Paint()..color = const Color(0xFF14131A));
        c.drawCircle(glas, 1.0, Paint()..color = const Color(0xFF6F93B5));
        c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(0.9)), kontur);
      case Taetigkeit.uhr when seite == halte:
        c.drawCircle(gelenk, 1.35, Paint()..color = const Color(0xFFD9B45A));
        c.drawCircle(gelenk, 0.8, Paint()..color = const Color(0xFFF4EEE0));
        c.drawCircle(gelenk, 1.35, kontur);
      case Taetigkeit.notiz when seite == halte:
        final r = Rect.fromCenter(center: hand.translate(-seite * 1.2, -1.8), width: 5.4, height: 4.0);
        c.drawRect(r.inflate(0.5), Paint()..color = const Color(0xFF5A3524));
        c.drawRect(r, Paint()..color = const Color(0xFFF2EBDD));
        for (final y in const [1.0, 2.0, 3.0]) {
          c.drawLine(r.topLeft.translate(0.6, y), r.topRight.translate(y == 3 ? -2.0 : -0.6, y), _linie(const Color(0x88233F7A), 0.35));
        }
        c.drawRect(r.inflate(0.5), kontur);
      case Taetigkeit.notiz:
        c.drawLine(hand, hand.translate(-seite * 1.8, -2.8), _linie(const Color(0xFFD8AA3C), 1.0));
      case Taetigkeit.tasse when seite == halte:
        final r = Rect.fromCenter(center: hand.translate(0, -0.6), width: 5.8, height: 2.0);
        c.drawOval(r, Paint()..color = const Color(0xFFEDE8DE));
        c.drawOval(r, kontur);
      case Taetigkeit.tasse:
        final t = Rect.fromCenter(center: hand.translate(0, -1.9), width: 3.4, height: 3.0);
        final form = RRect.fromRectAndCorners(t, bottomLeft: const Radius.circular(1.3), bottomRight: const Radius.circular(1.3));
        c.drawArc(Rect.fromCenter(center: t.centerRight.translate(0.4, 0), width: 1.8, height: 1.8), -1.4, 2.8, false, kontur);
        c.drawRRect(form, Paint()..color = const Color(0xFFF4F0E8));
        c.drawLine(t.topLeft.translate(0.4, 0.5), t.topRight.translate(-0.4, 0.5), _linie(const Color(0xFF7A4A2A), 0.7));
        c.drawRRect(form, kontur);
      case Taetigkeit.wischen when seite == gestenSeite:
        _tuch(c, hand, p, kontur);
      case Taetigkeit.putzen when zuletzt:
        // Silbern, rund und längst sauber. Von hinten verdeckt es der Rücken.
        if (p.front < -0.25 && !p.profil) break;
        final r = Rect.fromCenter(center: Offset(p.vorX * (p.profil ? 7.8 : 5.0) - gestenSeite * (p.profil ? 0 : 1.6), p.schulterY + 11.4), width: 6.4, height: 5.4);
        c.drawOval(r, Paint()..shader = Gradient.radial(r.center.translate(-1, -1), 4.4, const [Color(0xFFFFFFFF), Color(0xFFC9CED6), Color(0xFF7E8692)], const [0, 0.4, 1]));
        c.drawOval(r, kontur);
        _tuch(c, r.center.translate(math.sin(p.tz * 6) * 1.5 + gestenSeite * 0.8, 0.4 + math.cos(p.tz * 6)), p, kontur);
        final glanz = math.pow(math.max(0.0, math.sin(p.tz * 1.7)), 6).toDouble();
        if (glanz > 0.05) {
          final o = r.topLeft.translate(1.2, 0.8), stern = _linie(withAlpha(const Color(0xFFFFFFFF), glanz), 0.6);
          c.drawLine(o.translate(-2.2 * glanz, 0), o.translate(2.2 * glanz, 0), stern);
          c.drawLine(o.translate(0, -2.2 * glanz), o.translate(0, 2.2 * glanz), stern);
        }
      case Taetigkeit.fegen when zuletzt:
        final (a, b) = _besen(p);
        c.drawLine(a, b, _linie(FigurRig._tinte, 2.0));
        c.drawLine(a, b, _linie(const Color(0xFFB98A52), 1.3));
        final w = math.atan2(b.dy - a.dy, b.dx - a.dx) - math.pi / 2;
        c.save();
        c.translate(b.dx, b.dy);
        c.rotate(w);
        final borsten = Path()
          ..moveTo(-2.2, -5.4)
          ..lineTo(2.2, -5.4)
          ..lineTo(3.8, 0.4)
          ..lineTo(-3.8, 0.4)
          ..close();
        c.drawPath(borsten, Paint()..color = const Color(0xFFD9B66A));
        for (final x in const [-1.6, 0.0, 1.6]) {
          c.drawLine(Offset(x * 0.7, -4.6), Offset(x * 1.4, 0), _linie(const Color(0x885A3A1C), 0.5));
        }
        c.drawPath(borsten, kontur);
        c.drawLine(const Offset(-2.4, -4.6), const Offset(2.4, -4.6), _linie(const Color(0xFF9C3A34), 1.0));
        c.restore();
      case Taetigkeit.schaufeln || Taetigkeit.kohlen when zuletzt:
        final (a, b, last) = _schaufel(p);
        c.drawLine(a, b, _linie(FigurRig._tinte, 2.0));
        c.drawLine(a, b, _linie(const Color(0xFFB98A52), 1.3));
        c.save();
        c.translate(b.dx, b.dy);
        c.rotate(math.atan2(b.dy - a.dy, b.dx - a.dx) - math.pi / 2);
        c.drawLine(const Offset(-1.6, 0), const Offset(1.6, 0), _linie(FigurRig._tinte, 1.4));
        final blatt = Path()
          ..moveTo(-3.0, -3.6)
          ..lineTo(3.0, -3.6)
          ..lineTo(3.0, 1.4)
          ..quadraticBezierTo(0, 4.2, -3.0, 1.4)
          ..close();
        c.drawPath(blatt, Paint()..shader = Gradient.linear(const Offset(-3, 0), const Offset(3, 0), const [Color(0xFF6E7682), Color(0xFFC3CAD2), Color(0xFF858D98)], const [0, 0.4, 1]));
        c.drawPath(blatt, kontur);
        c.restore();
        if (last > 0) {
          final kohle = p.taetigkeit == Taetigkeit.kohlen;
          final m = b.translate(0, -1.4);
          for (final (x, y, r) in const [(-1.9, 0.4, 1.7), (1.8, 0.5, 1.6), (0.0, -0.8, 2.1)]) {
            c.drawCircle(m.translate(x, y), r, Paint()..color = kohle ? const Color(0xFF1C1A20) : const Color(0xFFF1F5FA));
            c.drawCircle(m.translate(x - 0.5, y - 0.5), r * 0.35, Paint()..color = kohle ? const Color(0xFF55525E) : const Color(0xFFFFFFFF));
          }
        }
      case Taetigkeit.ruehren when zuletzt:
        if (p.front < -0.25 && !p.profil) break;
        final m = Offset(p.vorX * (p.profil ? 8.4 : 4.8), p.schulterY + 15.4);
        final loeffel = Offset(m.dx + math.sin(p.tz * 4) * 1.7, p.schulterY + 7.4 + math.cos(p.tz * 4) * 0.7);
        final rand = Rect.fromCenter(center: m.translate(0, -2.6), width: 10.4, height: 3.4);
        final topf = Path()
          ..moveTo(rand.left, rand.center.dy)
          ..lineTo(rand.left + 0.6, m.dy + 2.0)
          ..quadraticBezierTo(m.dx, m.dy + 4.2, rand.right - 0.6, m.dy + 2.0)
          ..lineTo(rand.right, rand.center.dy)
          ..close();
        final farbe = const [Color(0xFF9C3A34), Color(0xFF3E5E7E), Color(0xFF6E767E), Color(0xFF4F6E52)][p.a.variante % 4];
        for (final v in const [-1.0, 1.0]) {
          c.drawLine(m.translate(v * 5.0, -1.0), m.translate(v * 6.6, -1.2), _linie(shade(farbe, -0.4), 1.5));
        }
        c.drawPath(topf, Paint()..shader = Gradient.linear(rand.centerLeft, rand.centerRight, [shade(farbe, -0.15), shade(farbe, 0.3), shade(farbe, -0.3)], const [0, 0.35, 1]));
        c.drawPath(topf, kontur);
        c.drawOval(rand, Paint()..color = shade(farbe, 0.2));
        c.drawOval(rand.deflate(0.7), Paint()..color = const Color(0xFFC98E4A));
        c.drawArc(rand.deflate(1.2), p.tz * 4 % (2 * math.pi), 2.2, false, _linie(const Color(0x99FFE2B0), 0.5));
        c.drawOval(rand, kontur);
        final unten = m.translate(math.sin(p.tz * 4) * 2.6, -2.4 + math.cos(p.tz * 4) * 0.7);
        c.drawLine(loeffel.translate(0, -2.4), unten, _linie(FigurRig._tinte, 1.7));
        c.drawLine(loeffel.translate(0, -2.4), unten, _linie(const Color(0xFFC79A5E), 1.1));
        for (final v in const [-1.0, 1.0]) {
          final t = (p.tz * 0.5 + (v > 0 ? 0.5 : 0)) % 1;
          c.drawCircle(m.translate(v * 2.0 + math.sin(p.tz * 1.6 + v) * 0.8, -4.4 - t * 6), 1.0 + t * 1.2, Paint()..color = withAlpha(const Color(0xFFFFFFFF), 0.26 * math.sin(t * math.pi)));
        }
      case Taetigkeit.falten when zuletzt:
        if (p.front < -0.25 && !p.profil) break;
        final b = p.profil ? 1.4 + 2.2 * _tuchbreite(p) : 1.2 + 4.4 * _tuchbreite(p), h = 5.0 + 4.6 * _tuchbreite(p);
        final o = Offset(p.vorX * (p.profil ? 8.6 : 4.0), p.schulterY + 11.8);
        final stoff = const [Color(0xFFF2EEE4), Color(0xFFE9D7A8), Color(0xFFCFE0E6), Color(0xFFEBC9C4)][p.a.variante % 4];
        final welle = math.sin(p.tz * 2.2) * 0.5;
        final form = Path()
          ..moveTo(o.dx - b, o.dy)
          ..quadraticBezierTo(o.dx, o.dy + 0.8, o.dx + b, o.dy)
          ..lineTo(o.dx + b * 0.96 + welle, o.dy + h)
          ..quadraticBezierTo(o.dx + welle, o.dy + h + 0.9, o.dx - b * 0.96 + welle, o.dy + h)
          ..close();
        c.drawPath(form, Paint()..color = stoff);
        c.drawLine(o.translate(-b * 0.9 + welle, h - 1.4), o.translate(b * 0.9 + welle, h - 1.4), _linie(withAlpha(shade(stoff, -0.45), 0.7), 0.6));
        c.drawLine(o.translate(0, 1.0), o.translate(welle, h - 0.4), _linie(withAlpha(shade(stoff, -0.45), 0.5), 0.5));
        c.drawPath(form, kontur);
      case Taetigkeit.schaelen when zuletzt:
        if (p.front < -0.25 && !p.profil) break;
        final m = Offset(p.vorX * (p.profil ? 6.6 : 5.6) - gestenSeite * (p.profil ? 0 : 1.2), p.schulterY + 13.6);
        final r = Rect.fromCenter(center: m, width: 4.6, height: 3.8);
        c.drawOval(r, Paint()..color = const Color(0xFFE8D08C));
        c.drawArc(r, 0.2, 2.6, true, Paint()..color = const Color(0xFFA9794A));
        c.drawOval(r, kontur);
        // Die Schale wird mit jedem Zug länger, dann fällt sie.
        final lang = p.tz % 4.0 / 4.0 * 7.0;
        final schale = Path()..moveTo(m.dx + 1.0, m.dy + 1.4);
        for (var i = 1; i <= 6; i++) {
          schale.lineTo(m.dx + 1.0 + (i.isEven ? 0.9 : -0.9), m.dy + 1.4 + lang * i / 6);
        }
        c.drawPath(schale, _linie(const Color(0xFFA9794A), 1.0));
        final messer = Offset(m.dx + gestenSeite * 1.2, m.dy - 0.6 + math.sin(p.tz * 3.2) * 1.3);
        c.drawLine(messer, messer.translate(gestenSeite * 3.0, -1.6), _linie(const Color(0xFFDDE3EA), 1.0));
      case Taetigkeit.schneiden when zuletzt:
        if (p.front < -0.25 && !p.profil) break;
        final o = Offset(p.vorX * (p.profil ? 9.4 : 5.0), p.schulterY + 17.6);
        final brett = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: p.profil ? 9.0 : 11.6, height: 2.2), const Radius.circular(0.8));
        c.drawRRect(brett, Paint()..color = const Color(0xFFC79A5E));
        c.drawRRect(brett, kontur);
        final laib = RRect.fromRectAndCorners(Rect.fromCenter(center: o.translate(p.profil ? 0 : -gestenSeite * 1.4, -2.8), width: 7.0, height: 3.8), topLeft: const Radius.circular(1.6), topRight: const Radius.circular(1.6));
        c.drawRRect(laib, Paint()..color = const Color(0xFF9A5E34));
        c.drawLine(laib.outerRect.topLeft.translate(1.2, 0.7), laib.outerRect.topRight.translate(-1.2, 0.7), _linie(const Color(0xFFE9C58C), 0.7));
        c.drawRRect(laib, kontur);
        final griff = seite == gestenSeite ? hand : Offset(p.profil ? p.vorX * (6.6 + (p.tz * 0.5 % 1) * 1.8) : p.vorX * 5 + gestenSeite * (3.6 - (p.tz * 0.5 % 1) * 2.4), p.schulterY + 15.6 - math.sin(p.tz * 7).abs() * 2.2);
        final hin = p.profil ? p.vorX.sign : -gestenSeite;
        c.drawLine(griff, griff.translate(hin * 5.4, 1.4), _linie(FigurRig._tinte, 1.7));
        c.drawLine(griff.translate(hin * 0.8, 0.2), griff.translate(hin * 5.2, 1.3), _linie(const Color(0xFFE2E7EC), 1.1));
      case Taetigkeit.sortieren when seite == halte:
        final r = Rect.fromCenter(center: hand.translate(-seite * 1.0, -1.6), width: 5.2, height: 3.6);
        for (var i = 3; i >= 0; i--) {
          final k = r.translate(i * 0.35 * seite, i * 0.55);
          c.drawRect(k, Paint()..color = i.isEven ? const Color(0xFFF2EBDD) : const Color(0xFFE2D5BC));
          c.drawRect(k, _linie(const Color(0x88402E22), 0.35));
        }
        c.drawRect(r, kontur);
      case Taetigkeit.sortieren:
        final (weg, fern) = _ablage(p);
        if (weg >= 1 || p.tz % 1.8 / 1.8 > 0.7) break;
        final k = Rect.fromCenter(center: hand.translate(-seite * 0.8, -1.4), width: 4.8, height: 3.4);
        c.drawRect(k, Paint()..color = fern ? const Color(0xFFF7F2E6) : const Color(0xFFE7D7B4));
        c.drawLine(k.topLeft.translate(0.7, 1.3), k.topRight.translate(-1.6, 1.3), _linie(const Color(0x88233F7A), 0.4));
        c.drawRect(k, kontur);
      case Taetigkeit.zaehlen when seite == gestenSeite:
        // Der Zeigefinger.
        final d = (hand - gelenk) / math.max(0.1, (hand - gelenk).distance);
        c.drawLine(hand + d * 1.4, hand + d * 4.0, _linie(FigurRig._tinte, 1.7));
        c.drawLine(hand + d * 1.2, hand + d * 3.8, _linie(p.a.haut, 1.1));
      case Taetigkeit.essen when seite == halte:
        final r = Rect.fromCenter(center: hand.translate(-seite * 0.6, -0.9), width: 8.0, height: 2.8);
        c.drawOval(r, Paint()..color = const Color(0xFFF4F0E8));
        c.drawOval(r.deflate(1.0), _linie(const Color(0xFFC9BFAE), 0.4));
        final kuchen = Path()
          ..moveTo(r.center.dx - 2.2, r.center.dy - 0.2)
          ..lineTo(r.center.dx + 1.8, r.center.dy - 0.6)
          ..lineTo(r.center.dx + 1.8, r.center.dy - 2.8)
          ..lineTo(r.center.dx - 2.2, r.center.dy - 2.2)
          ..close();
        c.drawPath(kuchen, Paint()..color = const Color(0xFFD9A35A));
        c.drawLine(Offset(r.center.dx - 2.2, r.center.dy - 2.2), Offset(r.center.dx + 1.8, r.center.dy - 2.8), _linie(const Color(0xFF7A3F5A), 0.9));
        c.drawPath(kuchen, _linie(withAlpha(FigurRig._tinte, 0.6), 0.4));
        c.drawOval(r, kontur);
      case Taetigkeit.essen:
        final spitze = Offset(hand.dx - seite * 2.6, hand.dy - 1.6 + (1 - p.schluck) * 1.4);
        c.drawLine(hand, spitze, _linie(const Color(0xFFC9CFD6), 0.9));
        if (p.tz % 5.0 < 0.9) c.drawCircle(spitze, 0.9, Paint()..color = const Color(0xFFD9A35A));
      case Taetigkeit.malen when seite == halte:
        final r = Rect.fromCenter(center: hand.translate(-seite * 1.0, -1.0), width: 7.0, height: 4.2);
        c.drawOval(r, Paint()..color = const Color(0xFFC79A5E));
        for (final (i, f) in const [Color(0xFFC2504A), Color(0xFFE3B341), Color(0xFF4F7FA8), Color(0xFF5E8F62)].indexed) {
          c.drawCircle(r.center.translate(-2.1 + i * 1.4, i.isEven ? -0.6 : 0.5), 0.65, Paint()..color = f);
        }
        c.drawOval(r, kontur);
      case Taetigkeit.malen:
        final hin = p.profil ? p.vorX.sign : (p.vorX.abs() > 0.3 ? p.vorX.sign : -seite);
        final spitze = hand.translate(hin * 3.4, -2.8);
        c.drawLine(hand.translate(-hin * 1.4, 1.2), spitze, _linie(FigurRig._tinte, 1.3));
        c.drawLine(hand.translate(-hin * 1.4, 1.2), spitze, _linie(const Color(0xFFB98A52), 0.8));
        c.drawLine(spitze, spitze.translate(hin * 0.9, -0.8), _linie(const Color(0xFFC2504A), 1.3));
      case Taetigkeit.buegeln when seite == gestenSeite:
        final sohle = Path()
          ..moveTo(hand.dx - 3.4, hand.dy + 3.2)
          ..lineTo(hand.dx + 3.8, hand.dy + 3.2)
          ..quadraticBezierTo(hand.dx + 2.4, hand.dy + 0.6, hand.dx - 1.0, hand.dy + 0.6)
          ..lineTo(hand.dx - 3.4, hand.dy + 1.2)
          ..close();
        c.drawPath(sohle, Paint()..color = const Color(0xFF4A5560));
        c.drawLine(hand.translate(-3.2, 3.0), hand.translate(3.4, 3.0), _linie(const Color(0xFFD5DBE1), 0.8));
        c.drawPath(sohle, kontur);
        final t = p.tz * 0.6 % 1;
        c.drawCircle(hand.translate(-2.6, 1.0 - t * 5), 0.9 + t * 1.3, Paint()..color = withAlpha(const Color(0xFFFFFFFF), 0.3 * math.sin(t * math.pi)));
      case Taetigkeit.stricken when zuletzt:
        _strickzeug(c, p, kontur);
      case Taetigkeit.lesen when zuletzt:
        _buch(c, p, kontur);
      case Taetigkeit.einschenken when seite == halte:
        final glas = Rect.fromCenter(center: hand.translate(0, -2.2), width: 2.8, height: 3.6);
        c.drawRect(Rect.fromLTRB(glas.left, glas.top + 1.0 + 1.6 * (1 - (p.tz % 5.0 / 3.0).clamp(0.0, 1.0)), glas.right, glas.bottom), Paint()..color = const Color(0xFFB8702C));
        c.drawRect(glas, Paint()..color = const Color(0x44EAF4F6));
        c.drawRect(glas, kontur);
      case Taetigkeit.einschenken when seite == gestenSeite:
        final hin = p.profil ? p.vorX.sign : -seite;
        final tuelle = hand.translate(hin * 4.6, -1.4);
        if (_guss(p) > 0.75) c.drawLine(tuelle, Offset(p.profil ? p.vorX * 8.2 + p.vorX.sign * 1.4 : p.vorX * 5 - seite * 1.6, p.schulterY + 15.6), _linie(const Color(0xFFB8702C), 0.8));
        final kanne = Rect.fromCenter(center: hand.translate(hin * 1.4, -1.4), width: 4.6, height: 4.4);
        c.drawLine(kanne.center.translate(hin * 1.6, 0.8), tuelle, _linie(const Color(0xFF9AA2AC), 1.4));
        c.drawOval(kanne, Paint()..shader = Gradient.radial(kanne.center.translate(-1, -1.2), 3.6, const [Color(0xFFF4F6F8), Color(0xFFB4BBC5), Color(0xFF747C88)], const [0, 0.45, 1]));
        c.drawOval(kanne, kontur);
        c.drawCircle(kanne.topCenter.translate(0, -0.4), 0.8, Paint()..color = const Color(0xFF3A3034));
      case Taetigkeit.telefon when seite == gestenSeite:
        // Der Hörer liegt vom Ohr bis zum Mund, die Schnur hängt herunter.
        final ohr = p.profil ? Offset(-p.vorX * 0.6, p.kopfY + 0.6) : Offset(seite * 6.6 + p.vorX * 1.2, p.kopfY + 0.4);
        final mund = ohr.translate(p.profil ? p.vorX * 5.2 : -seite * 2.4, 6.2);
        c.drawLine(ohr, mund, _linie(const Color(0xFF17151A), 2.0));
        c.drawCircle(ohr, 1.7, Paint()..color = const Color(0xFF17151A));
        c.drawCircle(mund, 1.6, Paint()..color = const Color(0xFF17151A));
        c.drawLine(ohr.translate(0.2, 0.6), mund.translate(0.2, -0.6), _linie(const Color(0x66FFFFFF), 0.5));
        final schnur = Path()..moveTo(mund.dx, mund.dy + 1);
        for (var i = 1; i <= 7; i++) {
          schnur.lineTo(mund.dx + (i.isEven ? 0.9 : -0.9), mund.dy + 1 + i * 1.7);
        }
        c.drawPath(schnur, _linie(const Color(0xFF17151A), 0.6));
      default:
        break;
    }
  }

  void _tuch(Canvas c, Offset hand, _Pose p, Paint kontur) {
    final w = math.sin(p.tz * 6) * 0.5;
    final form = Path()
      ..moveTo(hand.dx - 2.4, hand.dy - 1.2)
      ..quadraticBezierTo(hand.dx, hand.dy - 2.2, hand.dx + 2.3, hand.dy - 0.9)
      ..lineTo(hand.dx + 2.0 + w, hand.dy + 2.6)
      ..quadraticBezierTo(hand.dx + 0.4 + w, hand.dy + 1.5, hand.dx - 0.6 + w, hand.dy + 3.4)
      ..lineTo(hand.dx - 2.6 + w, hand.dy + 1.6)
      ..close();
    c.drawPath(form, Paint()..color = const Color(0xFFF2EEE4));
    c.drawLine(hand.translate(-0.4, -0.8), hand.translate(-0.6 + w, 2.4), _linie(const Color(0x557A7466), 0.5));
    c.drawPath(form, kontur);
  }

  /// Zwei Nadeln, die sich kreuzen, und ein Schal, der schon lang ist.
  void _strickzeug(Canvas c, _Pose p, Paint kontur) {
    final wolle = const [Color(0xFFC2504A), Color(0xFF4F7FA8), Color(0xFFD09A3C), Color(0xFF5E8F62), Color(0xFF9A6BA8)][p.a.variante % 5];
    final m = Offset(p.vorX * (p.profil ? 7.0 : 5.2), p.schulterY + 13.4);
    final b = p.profil ? 1.8 : 3.0;
    if (p.front < -0.25 && !p.profil) return;
    final schal = Path()
      ..moveTo(m.dx - b, m.dy)
      ..lineTo(m.dx + b, m.dy)
      ..quadraticBezierTo(m.dx + b + 0.5, m.dy + 5, m.dx + b - 0.2, m.dy + 10)
      ..lineTo(m.dx - b - 0.2, m.dy + 10)
      ..quadraticBezierTo(m.dx - b + 0.4, m.dy + 5, m.dx - b, m.dy)
      ..close();
    c.drawPath(schal, Paint()..color = wolle);
    for (var i = 0; i < 5; i++) {
      final y = m.dy + 1.4 + i * 1.8;
      c.drawLine(Offset(m.dx - b + 0.3, y), Offset(m.dx + b - 0.3, y), _linie(withAlpha(shade(wolle, i.isEven ? -0.4 : 0.4), 0.7), 0.6));
    }
    c.drawPath(schal, kontur);
    final auf = math.sin(p.tz * 7) * 1.1;
    for (final v in const [-1.0, 1.0]) {
      final a = Offset(m.dx + v * (b + 2.2), m.dy + 0.6 + auf * v * 0.5), e = Offset(m.dx - v * 1.6, m.dy - 3.6 - auf * v * 0.5);
      c.drawLine(a, e, _linie(FigurRig._tinte, 1.0));
      c.drawLine(a, e, _linie(const Color(0xFFE6E0D2), 0.55));
    }
  }

  /// Ein aufgeschlagenes Buch; von hinten verdeckt es der Rücken.
  void _buch(Canvas c, _Pose p, Paint kontur) {
    if (p.front < -0.25 && !p.profil) return;
    final deckel = const [Color(0xFF7A2E33), Color(0xFF2F4F66), Color(0xFF3F5B3C), Color(0xFF6B4A2A), Color(0xFF4C3F66)][p.a.variante % 5];
    final m = Offset(p.vorX * (p.profil ? 7.6 : 3.4), p.schulterY + 10.4);
    final b = 5.6 * (0.42 + 0.58 * p.frontAbs);
    const h = 6.4;
    for (final v in const [-1.0, 1.0]) {
      Path blatt(double rand) => Path()
        ..moveTo(m.dx, m.dy - h / 2 + 0.8 - rand)
        ..lineTo(m.dx + v * (b + rand), m.dy - h / 2 - 0.6 - rand)
        ..lineTo(m.dx + v * (b + rand), m.dy + h / 2 - 0.6 + rand)
        ..lineTo(m.dx, m.dy + h / 2 + 0.8 + rand)
        ..close();
      c.drawPath(blatt(0.6), Paint()..color = deckel);
      c.drawPath(blatt(0.6), kontur);
      final seite = v < 0 ? const Color(0xFFF1EADA) : const Color(0xFFE2DAC7);
      c.drawPath(blatt(-0.1), Paint()..color = seite);
      for (var i = 0; i < 4; i++) {
        final y = m.dy - h / 2 + 1.6 + i * 1.2;
        c.drawLine(Offset(m.dx + v * b * 0.18, y + 0.4), Offset(m.dx + v * b * 0.84, y - 0.2), _linie(const Color(0x775A5348), 0.4));
      }
    }
    // Ab und zu blättert die Hand um.
    final t = p.tz % 7.0 / 0.8;
    if (t < 1) {
      final x = math.cos(t * math.pi) * b, auf = math.sin(t * math.pi) * 2.2;
      final blatt = Path()
        ..moveTo(m.dx, m.dy - h / 2 + 0.8)
        ..lineTo(m.dx + x, m.dy - h / 2 - 0.4 - auf)
        ..lineTo(m.dx + x, m.dy + h / 2 - 0.4 - auf)
        ..lineTo(m.dx, m.dy + h / 2 + 0.8)
        ..close();
      c.drawPath(blatt, Paint()..color = const Color(0xFFF8F3E6));
      c.drawPath(blatt, kontur);
    }
  }

  /// Aufgeschlagene Zeitung vor der Brust; von hinten sieht man nur die Ränder.
  void _zeitung(Canvas c, _Pose p, Paint kontur) {
    const papier = Color(0xFFE9E2D0), druck = Color(0x885A5348);
    final m = Offset(p.vorX * (p.profil ? 9.4 : 3.2), p.schulterY + 3.4);
    if (p.front < -0.25 && !p.profil) {
      for (final v in const [-1.0, 1.0]) {
        final r = Rect.fromCenter(center: Offset(v * 8.6 + p.vorX * 2, p.schulterY + 3.6), width: 2.8, height: 11);
        c.drawRect(r, Paint()..color = shade(papier, -0.12));
        c.drawRect(r, kontur);
      }
      return;
    }
    // Zwei Hälften mit Knick, zum Betrachter hin leicht aufgeklappt.
    final b = 9.4 * (0.34 + 0.66 * p.frontAbs), h = 12.6;
    for (final v in const [-1.0, 1.0]) {
      final form = Path()
        ..moveTo(m.dx, m.dy - h / 2 + 0.9)
        ..lineTo(m.dx + v * b, m.dy - h / 2 - (p.profil ? v * p.vorX * 1.2 : 0.4))
        ..lineTo(m.dx + v * b, m.dy + h / 2 - (p.profil ? v * p.vorX * 1.2 : 0.4))
        ..lineTo(m.dx, m.dy + h / 2 + 0.9)
        ..close();
      c.drawPath(form, Paint()..color = v < 0 ? papier : shade(papier, -0.08));
      for (var i = 0; i < 7; i++) {
        final y = m.dy - h / 2 + 2.2 + i * 1.5;
        final dick = i == 0 ? 1.1 : 0.5;
        c.drawLine(Offset(m.dx + v * b * 0.14, y + 0.4), Offset(m.dx + v * b * (i == 6 ? 0.5 : 0.86), y), _linie(druck, dick));
      }
      c.drawPath(form, kontur);
    }
  }

  /// Aufgespannter Schirm über dem Kopf.
  void _schirm(Canvas c, _Pose p) {
    final gestenSeite = p.profil ? p.nahSeite : (p.seite >= 0 ? 1.0 : -1.0);
    final hand = _schirmhand(p, -gestenSeite);
    final farbe = const [Color(0xFF7C2F3A), Color(0xFF2F4B66), Color(0xFF3C5A46), Color(0xFF6A5638), Color(0xFF4C3F66)][p.a.variante % 5];
    final spitze = Offset(hand.dx * 0.55, p.kopfY - 15.5);
    c.drawLine(hand.translate(0, 2.2), spitze, _linie(const Color(0xFF1C171C), 1.3));
    const w = 17.0, h = 9.5;
    final rand = spitze.dy + h;
    final dach = Path()
      ..moveTo(spitze.dx - w, rand)
      ..quadraticBezierTo(spitze.dx - w * 0.82, spitze.dy + 0.6, spitze.dx, spitze.dy)
      ..quadraticBezierTo(spitze.dx + w * 0.82, spitze.dy + 0.6, spitze.dx + w, rand);
    for (var i = 3; i >= -4; i--) {
      final x = spitze.dx + i * w / 4;
      dach.quadraticBezierTo(x + w / 8, rand - 2.0, x, rand + (i == -4 ? 0 : 0.6));
    }
    dach.close();
    _umriss(c, dach, farbe, 1.4);
    c.drawPath(dach, Paint()..shader = Gradient.linear(Offset(spitze.dx - w, spitze.dy), Offset(spitze.dx + w, rand), [shade(farbe, 0.22), farbe, shade(farbe, -0.34)], const [0, 0.45, 1]));
    for (final k in const [-0.5, 0.0, 0.5]) {
      final naht = Path()
        ..moveTo(spitze.dx, spitze.dy)
        ..quadraticBezierTo(spitze.dx + w * k * 0.9, spitze.dy + 1.6, spitze.dx + w * k, rand - 0.4);
      c.drawPath(naht, _linie(withAlpha(shade(farbe, -0.5), 0.7), 0.6));
    }
    c.drawLine(spitze, spitze.translate(0, -2.2), _linie(const Color(0xFF1C171C), 1.2));
  }

  void _lupe(Canvas c, Offset hand, _Pose p) {
    final glas = hand.translate(p.vorX * 4 + (p.profil ? 0 : 2), -6.5);
    c.drawLine(hand, glas, _linie(FigurRig._tinte, 3.0));
    c.drawLine(hand, glas, _linie(const Color(0xFF8A5626), 2.0));
    c.drawCircle(glas, 4.8, Paint()..color = const Color(0x6672C4D8));
    c.drawCircle(glas, 4.8, _linie(FigurRig._tinte, 2.4));
    c.drawCircle(glas, 4.8, _linie(const Color(0xFFE6C27A), 1.5));
    c.drawArc(Rect.fromCircle(center: glas, radius: 2.9), 3.7, 1.3, false, _linie(const Color(0xDDFFFFFF), 0.9));
  }

  // --- Rumpf -----------------------------------------------------------------

  /// Rumpfumriss von den Schultern bis zum Saum [saum] mit halber Weite [weite].
  Path _rumpfForm(_Pose p, double saum, double weite, double schwung, {bool ghost = false}) {
    final sB = p.schulterBreite, sY = p.schulterY, tY = p.tailleY, t = p.taillenBreite, atem = p.atmen;
    final f = Path()..moveTo(-2.9, sY - 1.9 - atem * 0.6);
    void seite(double v, bool hinab) {
      if (hinab) {
        f
          ..quadraticBezierTo(v * sB * 0.62, sY - 1.3 - atem * 0.6, v * (sB - 0.4), sY + 1.6 - atem * 0.4)
          ..quadraticBezierTo(v * (sB + 0.5), sY + 3.6, v * (sB + 0.1), sY + 7)
          ..quadraticBezierTo(v * t, tY - 4.5, v * t, tY);
      } else {
        f
          ..quadraticBezierTo(v * t, tY - 4.5, v * (sB + 0.1), sY + 7)
          ..quadraticBezierTo(v * (sB + 0.5), sY + 3.6, v * (sB - 0.4), sY + 1.6 - atem * 0.4)
          ..quadraticBezierTo(v * sB * 0.62, sY - 1.3 - atem * 0.6, v * 2.9, sY - 1.9 - atem * 0.6);
      }
    }

    seite(-1, true);
    if (ghost) {
      f
        ..quadraticBezierTo(-weite * 0.7, saum, -1.5, -3)
        ..lineTo(1.5, -3)
        ..quadraticBezierTo(weite * 0.7, saum, t, tY);
    } else {
      f
        ..quadraticBezierTo(-math.max(t, weite) - 0.2, (tY + saum) / 2, -weite + schwung, saum)
        ..quadraticBezierTo(schwung * 0.6, saum + (p.a.gewand.kleid ? 2.6 : 1.5), weite + schwung, saum)
        ..quadraticBezierTo(math.max(t, weite) + 0.2, (tY + saum) / 2, t, tY);
    }
    seite(1, false);
    return f..close();
  }

  void _rumpf(Canvas c, _Pose p, {required bool ghost}) {
    final a = p.a, g = a.gewand;
    final sB = p.schulterBreite, sY = p.schulterY, tY = p.tailleY;
    final saum = -g.saum * p.hm;
    // Lange Schöße schwingen nach (laufen der Bewegung hinterher).
    final lang = g.saum < 15 ? 1.0 : 0.3;
    final nach = -math.sin(p.walk * 2 + 0.6) * 1.4 * p.move * lang;
    final schwung = (-p.vorX * 1.8 * p.move * lang) + nach * p.vorX;
    final weite = p.saumWeite;
    final form = _rumpfForm(p, saum, weite, schwung, ghost: ghost);
    final grund = _stoff(g.schnitt == Schnitt.latzhose || g.schnitt == Schnitt.schuerze ? g.unter : g.farbe);
    final flaeche = Rect.fromLTRB(-sB - p.seite * 2, sY - 2, sB - p.seite * 2, saum);

    // Hosenbund unter kurzen Oberteilen.
    if (!g.kleid && !ghost && g.saum > 15) {
      final h = p.hueftBreite * 0.5 * (0.5 + 0.5 * p.frontAbs) + 2.2 * p.wm;
      final becken = Path()
        ..moveTo(-h * 0.92, tY + 2)
        ..lineTo(h * 0.92, tY + 2)
        ..quadraticBezierTo(h, p.hueftY + 1, h * 0.96, p.hueftY + 4.4)
        ..quadraticBezierTo(0, p.hueftY + 6.2, -h * 0.96, p.hueftY + 4.4)
        ..quadraticBezierTo(-h, p.hueftY + 1, -h * 0.92, tY + 2)
        ..close();
      final hose = _stoff(g.hose);
      _umriss(c, becken, hose, 1.4);
      _koerperflaeche(c, becken, hose, Rect.fromLTRB(-h, tY, h, p.hueftY + 6));
    }
    if (_mitKapuze(g) && p.front > -0.15) _kapuzeVorn(c, p, g);
    _umriss(c, form, grund);
    _koerperflaeche(c, form, grund, flaeche);

    c.save();
    c.clipPath(form);
    _muster(c, p, g, grund, saum, weite);
    final mitte = p.seite * sB * 0.44;
    if (p.front > -0.15) {
      _vorderseite(c, p, g, grund, mitte, saum, weite, schwung);
    } else {
      _rueckseite(c, p, g, grund, mitte, saum, weite, schwung);
    }
    // Randlicht oben links, Schatten auf der abgewandten Seite.
    c.drawPath(form.shift(const Offset(1.1, 0.9)), _linie(withAlpha(shade(grund, 0.6), 0.34), 1.0));
    c.drawPath(form.shift(const Offset(-1.4, -0.4)), _linie(withAlpha(shade(grund, -0.7), 0.28), 1.6));
    c.restore();

    if (!ghost) _zierRumpf(c, p, form, mitte, saum, nach);
    _hals(c, p, g, mitte);
    if (a.schal && !ghost) _schal(c, p, a, mitte, nach);
    if (!ghost) _zierHals(c, p, mitte, nach);
  }

  /// Webart: Karos, Steppnähte, Strickrippen, Lederglanz, Pailletten.
  void _muster(Canvas c, _Pose p, Gewand g, Color f, double saum, double weite) {
    final sY = p.schulterY, b = math.max(p.schulterBreite, weite) + 2;
    final v = p.seite * 1.5;
    if (g.kariert) {
      final dunkel = _linie(const Color(0x6E0E0A0E), 1.5), fein = _linie(const Color(0x30FFFFFF), 0.4);
      for (var x = -b; x <= b; x += 4.2) {
        c.drawLine(Offset(x + v, sY - 3), Offset(x + v, saum + 3), dunkel);
        c.drawLine(Offset(x + v + 2.1, sY - 3), Offset(x + v + 2.1, saum + 3), fein);
      }
      for (var y = sY + 1; y <= saum + 3; y += 4.2) {
        c.drawLine(Offset(-b, y), Offset(b, y), dunkel);
        c.drawLine(Offset(-b, y + 2.1), Offset(b, y + 2.1), fein);
      }
    }
    if (g.gestreift && (g.aermelUnten || g.schnitt == Schnitt.hemd)) {
      for (var x = -b; x <= b; x += 1.9) {
        c.drawLine(Offset(x + v, sY - 3), Offset(x + v, saum + 3), _linie(const Color(0x883E5E8E), 0.65));
      }
    }
    if (g.gemustert) {
      final muster = Paint()..color = withAlpha(shade(f, 0.62), 0.85);
      for (var i = 0; i < 26; i++) {
        final o = Offset((i * 5.3 + (i ~/ 4) * 2.1) % (b * 2) - b + v, sY + 1 + (i ~/ 4) * 3.4);
        c.drawArc(Rect.fromCenter(center: o, width: 2.2, height: 2.0), math.pi, math.pi, true, muster);
      }
    }
    if (g.gesteppt) {
      final naht = _linie(withAlpha(shade(f, -0.55), 0.75), 0.7), licht = _linie(withAlpha(shade(f, 0.5), 0.35), 0.8);
      for (var y = sY + 4.0; y < saum; y += 4.4) {
        Path bogen(double dy) => Path()
          ..moveTo(-b, y + dy)
          ..quadraticBezierTo(v * 2, y + 1.6 + dy, b, y + dy);
        c.drawPath(bogen(0), naht);
        c.drawPath(bogen(1.0), licht);
      }
    }
    if (g.strick && !g.gesteppt || g.schnitt == Schnitt.pulli) {
      final rippe = _linie(withAlpha(shade(f, -0.5), 0.22), 0.5);
      for (var x = -b; x <= b; x += 1.9) {
        c.drawLine(Offset(x + v, sY), Offset(x + v * 1.4, saum + 2), rippe);
      }
    }
    if (g.leder) {
      final glanz = _linie(const Color(0x2EFFFFFF), 1.6);
      c.drawLine(Offset(-p.schulterBreite * 0.7, sY + 5), Offset(-p.schulterBreite * 0.5, saum - 5), glanz);
      c.drawLine(Offset(p.schulterBreite * 0.35, sY + 8), Offset(p.schulterBreite * 0.5, saum - 3), glanz..strokeWidth = 1.0);
    }
    if (g.glitzer) {
      for (var i = 0; i < 46; i++) {
        final x = ((i * 37) % 100 / 100 - 0.5) * 2 * weite, y = sY + 3 + (i * 61 % 100) / 100 * (saum - sY - 3);
        final fun = 0.5 + 0.5 * math.sin(p.ruhe * 2.1 + i * 1.7 + p.walk);
        c.drawCircle(Offset(x, y), 0.55, Paint()..color = withAlpha(const Color(0xFFFFF3FA), 0.15 + 0.7 * fun * fun));
      }
    }
  }

  /// Bündchen am Saum: Rippen in dunklerem Ton.
  void _bund(Canvas c, _Pose p, Color f, double saum, double weite) {
    c.drawRect(Rect.fromLTRB(-weite - 3, saum - 1.9, weite + 3, saum + 3), Paint()..color = shade(f, -0.2));
    final rippe = _linie(withAlpha(shade(f, -0.5), 0.5), 0.45);
    for (var x = -weite; x <= weite; x += 1.4) {
      c.drawLine(Offset(x, saum - 1.7), Offset(x, saum + 2), rippe);
    }
  }

  void _knoepfe(Canvas c, Color f, Iterable<Offset> orte, [double r = 0.75]) {
    for (final o in orte) {
      c.drawCircle(o.translate(0.15, 0.25), r, Paint()..color = const Color(0x55000000));
      c.drawCircle(o, r, Paint()..color = f);
      c.drawCircle(o.translate(-0.2, -0.2), r * 0.35, Paint()..color = const Color(0x99FFFFFF));
    }
  }

  void _vorderseite(Canvas c, _Pose p, Gewand g, Color f, double m, double saum, double weite, double schwung) {
    final a = p.a;
    final sY = p.schulterY, tY = p.tailleY;
    // Verkürzung quer zum Blick.
    final k = 0.5 + 0.5 * p.frontAbs;
    final dunkel = _rand(f);
    final naht = _linie(withAlpha(dunkel, 0.9), 0.75);
    final unter = _stoff(g.unter);
    final mSaum = m * 0.9 + schwung * 0.7;

    /// Ausschnitt mit Unterteil, Spitze in [tiefe] unter den Schultern.
    void ausschnitt(double tiefe, double halb, Color farbe) {
      final v = Path()
        ..moveTo(m - halb * k, sY - 3)
        ..lineTo(m + halb * k, sY - 3)
        ..lineTo(m, sY + tiefe)
        ..close();
      c.drawPath(v, Paint()..shader = Gradient.linear(Offset(m - halb, sY), Offset(m + halb, sY), [shade(farbe, 0.05), shade(farbe, -0.2)]));
      if (g.unterteil == Unterteil.rollkragen || g.unterteil == Unterteil.shirt) return;
      c.drawLine(Offset(m, sY + 1), Offset(m, sY + tiefe), _linie(withAlpha(shade(farbe, -0.5), 0.5), 0.45));
    }

    /// Revers beidseits des Ausschnitts, mit Einschnitt (Fasson).
    void revers(double tiefe, double halb, Color farbe, {bool rund = false}) {
      for (final s in const [-1.0, 1.0]) {
        final r = Path()..moveTo(m + s * (halb - 0.7) * k, sY - 2.6);
        if (rund) {
          r.quadraticBezierTo(m + s * (halb + 3.4) * k, sY + 4, m, sY + tiefe + 1);
        } else {
          r
            ..lineTo(m + s * (halb + 2.3) * k, sY + 2.2)
            ..lineTo(m + s * (halb + 0.9) * k, sY + 3.4)
            ..lineTo(m + s * (halb + 2.0) * k, sY + 4.8)
            ..lineTo(m, sY + tiefe + 1);
        }
        r.close();
        c.drawPath(r, Paint()..color = shade(farbe, s < 0 ? 0.12 : -0.06));
        c.drawPath(r, naht);
      }
    }

    void binder(double tiefe) {
      if (!g.fliege && a.variante % 4 != 1 && !a.weiblich && g.unterteil == Unterteil.hemd) {
        final b = Path()
          ..moveTo(m - 0.9, sY + 0.4)
          ..lineTo(m + 0.9, sY + 0.4)
          ..lineTo(m + 0.55, sY + 1.8)
          ..lineTo(m + 1.35 * k, sY + tiefe - 1.2)
          ..lineTo(m, sY + tiefe + 0.8)
          ..lineTo(m - 1.35 * k, sY + tiefe - 1.2)
          ..lineTo(m - 0.55, sY + 1.8)
          ..close();
        c.drawPath(b, Paint()..color = a.krawatte);
        c.drawLine(Offset(m - 0.8, sY + tiefe * 0.55), Offset(m + 0.7, sY + tiefe * 0.42), _linie(withAlpha(shade(a.krawatte, 0.5), 0.5), 0.5));
      }
    }

    void taschen(double y, {bool schraeg = false}) {
      for (final s in const [-1.0, 1.0]) {
        final x = m * 0.6 + s * weite * 0.58;
        c.drawLine(Offset(x - 1.9 * k, y + (schraeg ? 0.8 * s : 0)), Offset(x + 1.9 * k, y - (schraeg ? 0.8 * s : 0)), _linie(dunkel, 0.9));
      }
    }

    void guertel(double y, {Color? farbe, double b = 2.0}) {
      final gf = farbe ?? shade(f, -0.24);
      c.drawRect(Rect.fromLTRB(-20, y - b / 2, 20, y + b / 2), Paint()..color = gf);
      c.drawLine(Offset(-20, y - b / 2), Offset(20, y - b / 2), _linie(withAlpha(dunkel, 0.7), 0.5));
      c.drawLine(Offset(-20, y + b / 2), Offset(20, y + b / 2), _linie(withAlpha(dunkel, 0.7), 0.5));
      c.drawRect(Rect.fromCenter(center: Offset(m, y), width: 2.6 * k, height: b + 0.8), _linie(const Color(0xFFD2A64A), 0.8));
    }

    switch (g.schnitt) {
      case Schnitt.anzug:
        final tiefe = 9.5;
        ausschnitt(tiefe, 3.2, unter);
        if (g.weste != null) {
          final w = Path()..addPolygon([Offset(m - 3.0 * k, sY + 3), Offset(m, sY + 8), Offset(m + 3.0 * k, sY + 3), Offset(m + 1.4 * k, sY + 12), Offset(m - 1.4 * k, sY + 12)], true);
          c.drawPath(w, Paint()..color = _stoff(g.weste!));
        }
        binder(tiefe);
        revers(tiefe, 3.2, f);
        c.drawLine(Offset(m, sY + tiefe + 1), Offset(mSaum, saum + 2), naht);
        _knoepfe(c, shade(f, -0.5), [Offset(m + 1.1, sY + tiefe + 2.2), Offset(m + 1.1, sY + tiefe + 5.4)]);
        taschen(p.hueftY - 0.2);
        if (a.variante % 5 == 2) {
          c.drawPath(
            Path()..addPolygon([Offset(m - 6.0 * k, sY + 6.6), Offset(m - 4.4 * k, sY + 4.8), Offset(m - 3.2 * k, sY + 6.8)], true),
            Paint()..color = a.akzent,
          );
        }
      case Schnitt.mantel:
        ausschnitt(8.5, 3.3, unter);
        binder(8.5);
        // Schlitz unten: Das Futter schaut hervor.
        c.drawPath(
          Path()..addPolygon([Offset(m, tY + 5), Offset(mSaum - 2.0, saum + 3), Offset(mSaum + 2.2, saum + 3)], true),
          Paint()..color = shade(f, -0.5),
        );
        revers(8.5, 3.6, f);
        c.drawLine(Offset(m, sY + 9.5), Offset(m, tY + 5), naht);
        if (g.guertel) {
          // Trenchcoat: zweireihig, Gürtel, Schulterklappen.
          _knoepfe(c, shade(f, -0.45), [for (final y in const [11.0]) ...[Offset(m - 2.9 * k, sY + y), Offset(m + 2.9 * k, sY + y)], for (final y in const [4.0, 8.0]) ...[Offset(m - 2.9 * k, tY + y), Offset(m + 2.9 * k, tY + y)]]);
          guertel(tY);
          for (final s in const [-1.0, 1.0]) {
            c.drawLine(Offset(s * p.schulterBreite * 0.62, sY - 0.2), Offset(s * p.schulterBreite * 0.92, sY + 2.0), _linie(shade(f, -0.2), 1.3));
          }
        } else {
          _knoepfe(c, shade(f, -0.5), [for (final y in const [11.0, 14.5, 18.0, 21.5]) Offset(m + 1.2, sY + y)]);
        }
        taschen(tY + 6.0, schraeg: true);
      case Schnitt.gehrock:
        // Vorn abgeschnitten: Die Hose schaut unter den Schößen hervor.
        c.drawPath(
          Path()
            ..moveTo(m, tY + 1)
            ..quadraticBezierTo(m - 4.6 * k, tY + 7, mSaum - 5.0 * k, saum + 3)
            ..lineTo(mSaum + 5.0 * k, saum + 3)
            ..quadraticBezierTo(m + 4.6 * k, tY + 7, m, tY + 1)
            ..close(),
          Paint()..color = shade(_stoff(g.hose), -0.12),
        );
        ausschnitt(6.0, 3.1, unter);
        final weste = _stoff(g.weste ?? shade(g.farbe, -0.35));
        final w = Path()
          ..addPolygon([Offset(m - 3.6 * k, sY + 2.4), Offset(m, sY + 6.6), Offset(m + 3.6 * k, sY + 2.4), Offset(m + 2.8 * k, tY + 0.5), Offset(m, tY + 3), Offset(m - 2.8 * k, tY + 0.5)], true);
        c.drawPath(w, Paint()..color = weste);
        c.drawPath(w, naht);
        _knoepfe(c, const Color(0xFFD2A64A), [for (final y in const [8.2, 10.6, 13.0]) Offset(m, sY + y)], 0.5);
        binder(6);
        revers(12.0, 3.4, shade(f, 0.05));
      case Schnitt.kleid:
        _kleidVorn(c, p, g, f, m, saum, weite, schwung, k, unter, guertel);
      case Schnitt.pulli:
        _bund(c, p, f, saum, weite);
        final kragen = Rect.fromCenter(center: Offset(m, sY - 1.2), width: 8.4 * k, height: 6.4);
        c.drawOval(kragen, Paint()..color = g.unterteil == Unterteil.hemd ? a.haut : unter);
        c.drawOval(kragen, _linie(shade(f, -0.24), 1.5));
        c.drawOval(kragen.inflate(0.8), _linie(withAlpha(dunkel, 0.6), 0.5));
      case Schnitt.kapuzenpulli:
        _bund(c, p, f, saum, weite);
        // Kängurutasche.
        final t = Path()
          ..moveTo(m - 3.4 * k, tY + 0.2)
          ..lineTo(m + 3.4 * k, tY + 0.2)
          ..lineTo(m + 5.4 * k, saum - 2.2)
          ..lineTo(m - 5.4 * k, saum - 2.2)
          ..close();
        c.drawPath(t, Paint()..color = withAlpha(shade(f, -0.4), 0.22));
        c.drawPath(t, naht);
        _kordeln(c, m, sY, k, g.kordel ?? shade(f, 0.55));
      case Schnitt.strickjacke:
        final oben = _stoff(g.unter);
        // Offen getragen: Das Oberteil darunter ist zu sehen.
        final spalt = Path()
          ..moveTo(m - 3.4 * k, sY - 3)
          ..lineTo(m + 3.4 * k, sY - 3)
          ..quadraticBezierTo(m + 2.6 * k, tY - 4, mSaum + 3.4 * k, saum - 1.4)
          ..lineTo(mSaum - 3.4 * k, saum - 1.4)
          ..quadraticBezierTo(m - 2.6 * k, tY - 4, m - 3.4 * k, sY - 3)
          ..close();
        c.drawRect(Rect.fromLTRB(m - 6, tY + 4.5, m + 6, saum + 3), Paint()..color = _stoff(g.hose));
        _bund(c, p, f, saum, weite);
        c.drawPath(spalt, Paint()..shader = Gradient.linear(Offset(m - 4, sY), Offset(m + 4, sY), [shade(oben, 0.02), shade(oben, -0.22)]));
        if (g.saum < 20) c.drawRect(Rect.fromLTRB(m - 3.0 * k, tY + 6, m + 3.0 * k, saum + 3), Paint()..color = _stoff(g.hose));
        c.drawPath(spalt, _linie(shade(f, -0.22), 1.8));
        c.drawPath(spalt, _linie(withAlpha(dunkel, 0.7), 0.5));
        _knoepfe(c, shade(f, -0.5), [for (final y in const [9.0, 12.6, 16.2]) Offset(m + 3.2 * k, sY + y)], 0.6);
      case Schnitt.jacke || Schnitt.weste:
        final offen = g.unterteil != Unterteil.hemd || g.schnitt == Schnitt.weste || g.leder;
        if (offen) {
          final tiefe = g.leder ? 12.0 : 8.0;
          ausschnitt(tiefe, 3.4, unter);
          if (g.leder) {
            revers(tiefe, 3.6, shade(f, 0.05));
          } else {
            for (final s in const [-1.0, 1.0]) {
              c.drawPath(
                Path()..addPolygon([Offset(m + s * 3.0 * k, sY - 3), Offset(m + s * 5.6 * k, sY + 0.4), Offset(m, sY + tiefe)], true),
                Paint()..color = shade(f, s < 0 ? 0.14 : -0.1),
              );
              c.drawLine(Offset(m + s * 5.6 * k, sY + 0.4), Offset(m, sY + tiefe), naht);
            }
          }
          c.drawLine(Offset(m, sY + tiefe), Offset(mSaum, saum + 2), _linie(dunkel, 1.1));
        } else {
          final stehkragen = Path()..addPolygon([Offset(m - 4.4 * k, sY - 3), Offset(m + 4.4 * k, sY - 3), Offset(m + 3.6 * k, sY + 2.4), Offset(m, sY + 4.0), Offset(m - 3.6 * k, sY + 2.4)], true);
          c.drawPath(stehkragen, Paint()..color = shade(f, 0.12));
          c.drawPath(stehkragen, naht);
          c.drawLine(Offset(m, sY + 1), Offset(mSaum, saum + 2), _linie(dunkel, 1.1));
        }
        c.drawLine(Offset(m + 0.5, sY + 9), Offset(mSaum + 0.5, saum + 1), _linie(const Color(0x55FFFFFF), 0.4));
        taschen(p.hueftY - 1.4, schraeg: true);
        if (g.taschen) {
          for (final s in const [-1.0, 1.0]) {
            final r = Rect.fromCenter(center: Offset(m * 0.8 + s * 4.6 * k, sY + 9), width: 4.2 * k, height: 3.8);
            c.drawRect(r, Paint()..color = withAlpha(shade(f, 0.3), 0.22));
            c.drawRect(r, naht);
          }
        }
      case Schnitt.hemd:
        final kragen = Path()..addPolygon([Offset(m - 2.4 * k, sY - 3), Offset(m + 2.4 * k, sY - 3), Offset(m, sY + 3.4)], true);
        c.drawPath(kragen, Paint()..color = g.kariert ? const Color(0xFF26242C) : a.haut);
        _hemdkragen(c, m, sY, k, f);
        c.drawLine(Offset(m, sY + 3.2), Offset(mSaum, saum + 2), naht);
        _knoepfe(c, shade(f, 0.55), [for (final y in const [6.0, 9.6, 13.2, 16.8]) Offset(m + 0.9, sY + y)], 0.5);
        final tasche = Rect.fromLTWH(m + 2.4 * k, sY + 6.4, 4.0 * k, 4.0);
        c.drawRect(tasche, naht);
      case Schnitt.schuerze:
        _halsausschnittUnten(c, p, g, m, k);
        _schuerze(c, p, _stoff(g.farbe), m, saum, weite, k, schwung);
      case Schnitt.latzhose:
        _halsausschnittUnten(c, p, g, m, k);
        final h = _stoff(g.farbe);
        c.drawRect(Rect.fromLTRB(-20, tY - 1.5, 20, saum + 4), Paint()..color = h);
        final latz = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(m - 5.0 * k, sY + 6.4, m + 5.0 * k, tY + 2), const Radius.circular(1.2)));
        c.drawPath(latz, Paint()..color = shade(h, 0.08));
        c.drawPath(latz, _linie(_rand(h), 0.7));
        for (final s in const [-1.0, 1.0]) {
          c.drawLine(Offset(m + s * 3.9 * k, sY + 7.2), Offset(m * 0.6 + s * 5.4 * k, sY - 2), _linie(_rand(h), 2.6));
          c.drawLine(Offset(m + s * 3.9 * k, sY + 7.2), Offset(m * 0.6 + s * 5.4 * k, sY - 2), _linie(h, 1.8));
        }
        _knoepfe(c, const Color(0xFFD2A64A), [Offset(m - 3.9 * k, sY + 7.6), Offset(m + 3.9 * k, sY + 7.6)], 0.8);
        final tasche = Rect.fromCenter(center: Offset(m, sY + 11), width: 5.2 * k, height: 3.6);
        c.drawRect(tasche, _linie(_rand(h), 0.6));
      case Schnitt.uniform:
        final gold = const Color(0xFFD9AE52);
        final stehkragen = Path()..addPolygon([Offset(m - 4.2 * k, sY - 3), Offset(m + 4.2 * k, sY - 3), Offset(m + 3.2 * k, sY + 1.6), Offset(m - 3.2 * k, sY + 1.6)], true);
        c.drawPath(stehkragen, Paint()..color = shade(f, 0.1));
        c.drawPath(stehkragen, _linie(gold, 0.6));
        c.drawLine(Offset(m, sY + 1.6), Offset(mSaum, saum + 2), naht);
        _knoepfe(c, gold, [for (final y in const [4.2, 7.8, 11.4]) ...[Offset(m - 3.3 * k, sY + y), Offset(m + 3.3 * k, sY + y)]], 0.85);
        guertel(tY + 0.6, farbe: const Color(0xFF2A1D16));
        for (final s in const [-1.0, 1.0]) {
          c.drawLine(Offset(s * p.schulterBreite * 0.56, sY - 0.5), Offset(s * p.schulterBreite * 0.94, sY + 1.9), _linie(gold, 1.5));
        }
        taschen(p.hueftY + 0.6);
    }
  }

  void _halsausschnittUnten(Canvas c, _Pose p, Gewand g, double m, double k) {
    final u = _stoff(g.unter), sY = p.schulterY;
    if (g.unterteil == Unterteil.hemd) {
      final v = Path()..addPolygon([Offset(m - 2.2 * k, sY - 3), Offset(m + 2.2 * k, sY - 3), Offset(m, sY + 2.8)], true);
      c.drawPath(v, Paint()..color = p.a.haut);
      _hemdkragen(c, m, sY, k, u);
    } else {
      final kragen = Rect.fromCenter(center: Offset(m, sY - 1.4), width: 8.2 * k, height: 6.0);
      c.drawOval(kragen, Paint()..color = p.a.haut);
      c.drawOval(kragen, _linie(shade(u, -0.26), 1.3));
    }
  }

  void _hemdkragen(Canvas c, double m, double sY, double k, Color f) {
    for (final s in const [-1.0, 1.0]) {
      final w = Path()..addPolygon([Offset(m + s * 2.6 * k, sY - 3), Offset(m + s * 4.4 * k, sY + 1.6), Offset(m + s * 1.6 * k, sY + 3.0), Offset(m, sY + 1.0)], true);
      c.drawPath(w, Paint()..color = shade(f, s < 0 ? 0.16 : 0.02));
      c.drawPath(w, _linie(withAlpha(_rand(f), 0.8), 0.55));
    }
  }

  void _kordeln(Canvas c, double m, double sY, double k, Color f) {
    for (final s in const [-1.0, 1.0]) {
      final u = Offset(m + s * 1.9 * k, sY + (s < 0 ? 8.4 : 7.6));
      c.drawLine(Offset(m + s * 2.1 * k, sY + 2), u, _linie(f, 0.85));
      c.drawCircle(u, 0.7, Paint()..color = shade(f, -0.25));
    }
  }

  void _schuerze(Canvas c, _Pose p, Color f, double m, double saum, double weite, double k, double schwung) {
    final sY = p.schulterY, tY = p.tailleY;
    final rand = _linie(_rand(f), 0.75);
    final rock = Path()
      ..moveTo(m - p.taillenBreite * 0.86 * k, tY - 0.6)
      ..lineTo(m + p.taillenBreite * 0.86 * k, tY - 0.6)
      ..lineTo(m + weite * 0.8 * k + schwung, saum + 0.6)
      ..quadraticBezierTo(m + schwung, saum + 2.0, m - weite * 0.8 * k + schwung, saum + 0.6)
      ..close();
    final latz = Path()..addPolygon([Offset(m - 4.0 * k, sY + 4.6), Offset(m + 4.0 * k, sY + 4.6), Offset(m + 5.4 * k, tY), Offset(m - 5.4 * k, tY)], true);
    for (final s in const [-1.0, 1.0]) {
      c.drawLine(Offset(m + s * 3.6 * k, sY + 5), Offset(m * 0.7 + s * 4.0 * k, sY - 2), _linie(shade(f, -0.14), 1.3));
    }
    final licht = Paint()..shader = Gradient.linear(Offset(-weite, sY), Offset(weite, saum), [shade(f, 0.14), f, shade(f, -0.22)], const [0, 0.45, 1]);
    c.drawPath(rock, licht);
    c.drawPath(rock, rand);
    c.drawPath(latz, licht);
    c.drawPath(latz, rand);
    c.drawLine(Offset(-20, tY), Offset(20, tY), _linie(shade(f, -0.22), 1.5));
    final tasche = Rect.fromCenter(center: Offset(m + schwung * 0.4, tY + 6.4), width: 7.0 * k, height: 4.0);
    c.drawRect(tasche, _linie(withAlpha(_rand(f), 0.75), 0.6));
  }

  void _kleidVorn(Canvas c, _Pose p, Gewand g, Color f, double m, double saum, double weite, double schwung, double k, Color unter,
      void Function(double y, {Color? farbe, double b}) guertel) {
    final a = p.a;
    final sY = p.schulterY, tY = p.tailleY;
    _rockfalten(c, p, f, m, saum, weite, schwung);
    // Ausschnitt, dazu die Kette.
    final hals = Path()
      ..moveTo(m - 4.0 * k, sY - 3)
      ..quadraticBezierTo(m - 2.6 * k, sY + 3.2, m, sY + 5.2)
      ..quadraticBezierTo(m + 2.6 * k, sY + 3.2, m + 4.0 * k, sY - 3)
      ..close();
    if (a.hut == 'kopftuch') {
      c.drawPath(hals, Paint()..color = shade(f, -0.25));
    } else {
      c.drawPath(hals, Paint()..shader = Gradient.linear(Offset(m, sY - 2), Offset(m, sY + 5), [shade(a.haut, -0.24), a.haut]));
      c.drawPath(hals, _linie(shade(f, -0.3), 0.9));
      if (a.weiblich && a.variante % 3 != 0 && !g.zier.contains(Zier.weisserKragen)) {
        for (var i = -3; i <= 3; i++) {
          final t = i / 3.0;
          c.drawCircle(Offset(m + t * 2.7 * k, sY + 3.0 - t * t * 2.6), 0.58, Paint()..color = const Color(0xFFF6F0E6));
        }
      }
    }
    // Brustabnäher.
    for (final s in const [-1.0, 1.0]) {
      c.drawPath(
        Path()
          ..moveTo(m + s * 5.4 * k, sY + 6.4)
          ..quadraticBezierTo(m + s * 3.6 * k, sY + 9.6, m + s * 3.2 * k, tY - 1),
        _linie(withAlpha(shade(f, -0.5), 0.45), 0.6),
      );
    }
    if (g.offeneJacke case final jacke?) {
      final j = _stoff(jacke);
      for (final s in const [-1.0, 1.0]) {
        final b = Path()
          ..moveTo(m + s * 3.4 * k, sY - 3)
          ..lineTo(s * 20, sY - 3)
          ..lineTo(s * 20, saum - 2)
          ..lineTo(m + s * 5.6 * k + schwung, saum - 2)
          ..quadraticBezierTo(m + s * 3.0 * k, tY - 2, m + s * 3.4 * k, sY - 3)
          ..close();
        c.drawPath(b, Paint()..color = shade(j, s < 0 ? 0.06 : -0.12));
        c.drawPath(b, _linie(_rand(j), 0.8));
      }
    }
    if (g.guertel) guertel(tY, farbe: shade(f, -0.36), b: 1.8);
    if (g.schuerze case final s?) _schuerze(c, p, _stoff(s), m, saum - 4.5, weite * 0.92, k, schwung);
  }

  /// Rockfalten: abwechselnd dunkle Täler und helle Rücken.
  void _rockfalten(Canvas c, _Pose p, Color f, double m, double saum, double weite, double schwung) {
    final tY = p.tailleY, t = p.taillenBreite;
    for (var i = -3; i <= 3; i++) {
      final u = i / 3.4;
      final oben = Offset(m * 0.4 + u * t * 0.8, tY + 0.8), unten = Offset(u * weite + schwung + m * 0.2, saum + 2.4);
      final falte = Path()
        ..moveTo(oben.dx, oben.dy)
        ..quadraticBezierTo(oben.dx + u * 1.6, (oben.dy + unten.dy) / 2, unten.dx - 1.0, unten.dy)
        ..lineTo(unten.dx + 1.3, unten.dy)
        ..close();
      c.drawPath(falte, Paint()..color = withAlpha(shade(f, -0.55), 0.42));
      c.drawLine(oben.translate(-0.6, 3), unten.translate(-1.9, 0), _linie(withAlpha(shade(f, 0.5), 0.2), 0.8));
    }
  }

  void _rueckseite(Canvas c, _Pose p, Gewand g, Color f, double m, double saum, double weite, double schwung) {
    final sY = p.schulterY, tY = p.tailleY;
    final dunkel = _rand(f);
    final naht = _linie(withAlpha(dunkel, 0.85), 0.75);
    switch (g.schnitt) {
      case Schnitt.kleid:
        _rockfalten(c, p, f, m, saum, weite, schwung);
        if (g.offeneJacke case final j?) {
          c.drawRect(Rect.fromLTRB(-20, sY - 3, 20, saum - 2), Paint()..color = _stoff(j));
          c.drawLine(Offset(-20, saum - 2), Offset(20, saum - 2), naht);
        } else {
          c.drawLine(Offset(m, sY - 1), Offset(m, tY), naht);
          c.drawLine(Offset(-20, tY), Offset(20, tY), _linie(shade(f, -0.36), 1.8));
        }
        if (g.schuerze case final s?) _schleife(c, Offset(m, tY), _stoff(s));
      case Schnitt.schuerze:
        c.drawLine(Offset(-20, tY), Offset(20, tY), _linie(_stoff(g.farbe), 1.7));
        for (final s in const [-1.0, 1.0]) {
          c.drawLine(Offset(m + s * 5.5, tY), Offset(m - s * 3.4, sY - 2), _linie(_stoff(g.farbe), 1.5));
        }
        // Rock der Schürze an den Seiten.
        for (final s in const [-1.0, 1.0]) {
          c.drawRect(Rect.fromLTRB(math.min(s * 5.5, s * 20), tY, math.max(s * 5.5, s * 20), saum + 3), Paint()..color = shade(_stoff(g.farbe), -0.12));
        }
        c.drawRect(Rect.fromLTRB(-5.5, p.hueftY + 3, 5.5, saum + 3), Paint()..color = shade(_stoff(g.hose), -0.1));
        _schleife(c, Offset(m, tY), _stoff(g.farbe));
      case Schnitt.latzhose:
        final h = _stoff(g.farbe);
        c.drawRect(Rect.fromLTRB(-20, tY - 2.5, 20, saum + 4), Paint()..color = h);
        for (final s in const [-1.0, 1.0]) {
          c.drawLine(Offset(m + s * 4.6, sY - 2), Offset(m - s * 1.6, tY - 2), _linie(_rand(h), 2.6));
          c.drawLine(Offset(m + s * 4.6, sY - 2), Offset(m - s * 1.6, tY - 2), _linie(h, 1.8));
        }
      case Schnitt.pulli || Schnitt.kapuzenpulli:
        _bund(c, p, f, saum, weite);
        c.drawLine(Offset(-4.2, sY - 1.4), Offset(4.2, sY - 1.4), _linie(shade(f, -0.25), 1.6));
      case Schnitt.mantel || Schnitt.gehrock:
        c.drawLine(Offset(m, sY + 1), Offset(m, tY + 2), naht);
        c.drawPath(
          Path()..addPolygon([Offset(m, tY + 6), Offset(m + schwung - 1.6, saum + 3), Offset(m + schwung + 1.6, saum + 3)], true),
          Paint()..color = shade(f, -0.52),
        );
        c.drawLine(Offset(m, tY + 6), Offset(m + schwung, saum + 2), naht);
        if (g.guertel) {
          c.drawRect(Rect.fromLTRB(-20, tY - 1, 20, tY + 1), Paint()..color = shade(f, -0.24));
          c.drawLine(Offset(-20, tY - 1), Offset(20, tY - 1), _linie(withAlpha(dunkel, 0.7), 0.5));
          c.drawLine(Offset(-20, tY + 1), Offset(20, tY + 1), _linie(withAlpha(dunkel, 0.7), 0.5));
        } else {
          _knoepfe(c, shade(f, -0.5), [Offset(m - 2.4, tY + 1), Offset(m + 2.4, tY + 1)], 0.6);
        }
        // Sattel über den Schultern.
        c.drawPath(
          Path()
            ..moveTo(-20, sY + 5)
            ..quadraticBezierTo(m, sY + 8.4, 20, sY + 5),
          _linie(withAlpha(dunkel, 0.55), 0.7),
        );
      case Schnitt.uniform:
        c.drawLine(Offset(m, sY + 1), Offset(m, saum + 1), naht);
        c.drawRect(Rect.fromLTRB(-20, tY - 0.4, 20, tY + 1.6), Paint()..color = const Color(0xFF2A1D16));
      default:
        c.drawLine(Offset(m, sY + 1.5), Offset(m + schwung * 0.6, saum + 1), naht);
        c.drawPath(
          Path()
            ..moveTo(-20, sY + 4.6)
            ..quadraticBezierTo(m, sY + 7.4, 20, sY + 4.6),
          _linie(withAlpha(dunkel, 0.45), 0.6),
        );
    }
    // Falten unter den Armen.
    for (final s in const [-1.0, 1.0]) {
      c.drawLine(Offset(s * p.schulterBreite * 0.8, sY + 9), Offset(s * p.schulterBreite * 0.4, sY + 12), _linie(withAlpha(dunkel, 0.35), 0.7));
    }
  }

  void _schleife(Canvas c, Offset o, Color f) {
    final p = Paint()..color = shade(f, 0.05);
    for (final s in const [-1.0, 1.0]) {
      final band = Path()
        ..moveTo(o.dx, o.dy)
        ..quadraticBezierTo(o.dx + s * 2.2, o.dy + 3, o.dx + s * 1.6, o.dy + 7)
        ..lineTo(o.dx + s * 0.4, o.dy + 6.4)
        ..close();
      c.drawPath(band, p);
      final auge = Path()..addOval(Rect.fromCenter(center: o.translate(s * 2.3, -0.4), width: 4.0, height: 2.6));
      c.drawPath(auge, p);
      c.drawPath(auge, _linie(_rand(f), 0.6));
    }
    c.drawCircle(o, 1.0, Paint()..color = shade(f, -0.15));
  }

  bool _mitKapuze(Gewand g) => g.schnitt == Schnitt.kapuzenpulli || g.unterteil == Unterteil.kapuze && g.aermelUnten;

  Color _kapuzenFarbe(Gewand g) => _stoff(g.schnitt == Schnitt.kapuzenpulli ? g.farbe : g.unter);

  /// Kapuze im Nacken, von vorn hinter dem Hals sichtbar.
  void _kapuzeVorn(Canvas c, _Pose p, Gewand g) {
    final f = _kapuzenFarbe(g);
    final o = Offset(-p.seite * 2.6, p.schulterY - 1.6);
    final form = Path()..addOval(Rect.fromCenter(center: o, width: 15.5 * (0.7 + 0.3 * p.frontAbs), height: 8.6));
    _umriss(c, form, f, 1.5);
    c.drawPath(form, Paint()..color = shade(f, -0.18));
  }

  /// Hals mit Kragen, Rollkragen, Kapuze oder Kopfhörern darüber.
  void _hals(Canvas c, _Pose p, Gewand g, double m) {
    final a = p.a;
    final sY = p.schulterY;
    final x = p.seite * 1.6;
    final vorn = p.front > -0.15;
    final haut = shade(a.haut, vorn ? -0.18 : -0.24);
    final hals = Path()
      ..moveTo(x - 2.3, sY - 7)
      ..lineTo(x + 2.3, sY - 7)
      ..quadraticBezierTo(x + 2.2, sY - 2.2, x + 3.0, sY - 0.8)
      ..quadraticBezierTo(x, sY + 1.6, x - 3.0, sY - 0.8)
      ..quadraticBezierTo(x - 2.2, sY - 2.2, x - 2.3, sY - 7)
      ..close();
    c.drawPath(hals, Paint()..shader = Gradient.linear(Offset(x, sY - 5), Offset(x, sY + 1), [shade(haut, -0.3), haut]));
    if (_mitKapuze(g)) {
      final f = _kapuzenFarbe(g);
      if (vorn) {
        // Kapuzenrand legt sich um den Hals.
        final rand = Path()
          ..moveTo(m - 5.4, sY - 3.4)
          ..quadraticBezierTo(m - 5.6, sY + 1.4, m, sY + 3.4)
          ..quadraticBezierTo(m + 5.6, sY + 1.4, m + 5.4, sY - 3.4)
          ..quadraticBezierTo(m + 3.4, sY + 0.2, m, sY + 0.6)
          ..quadraticBezierTo(m - 3.4, sY + 0.2, m - 5.4, sY - 3.4)
          ..close();
        _umriss(c, rand, f, 1.0);
        c.drawPath(rand, Paint()..shader = Gradient.linear(Offset(m - 5, sY), Offset(m + 5, sY), [shade(f, 0.2), shade(f, -0.16)]));
        if (g.schnitt != Schnitt.kapuzenpulli) _kordeln(c, m, sY, 0.9, g.kordel ?? shade(f, 0.5));
      } else {
        final sack = Path()
          ..moveTo(m - 6.4, sY - 2.6)
          ..quadraticBezierTo(m - 6.6, sY + 6, m, sY + 9.6)
          ..quadraticBezierTo(m + 6.6, sY + 6, m + 6.4, sY - 2.6)
          ..quadraticBezierTo(m, sY + 0.6, m - 6.4, sY - 2.6)
          ..close();
        _umriss(c, sack, f, 1.3);
        c.drawPath(sack, Paint()..shader = Gradient.linear(Offset(m - 6, sY), Offset(m + 6, sY + 8), [shade(f, 0.16), shade(f, -0.26)]));
        c.drawPath(
          Path()
            ..moveTo(m - 4.6, sY - 0.6)
            ..quadraticBezierTo(m, sY + 3.4, m + 4.6, sY - 0.6),
          _linie(withAlpha(_rand(f), 0.7), 0.8),
        );
      }
    } else if (g.unterteil == Unterteil.rollkragen) {
      final f = _stoff(g.unter);
      final r = RRect.fromRectAndRadius(Rect.fromLTRB(x - 3.2, sY - 4.6, x + 3.2, sY + 0.6), const Radius.circular(1.6));
      c.drawRRect(r, _linie(_rand(f), 1.1));
      c.drawRRect(r, Paint()..shader = Gradient.linear(Offset(x - 3, sY), Offset(x + 3, sY), [shade(f, 0.08), shade(f, -0.24)]));
      c.drawLine(Offset(x - 2.8, sY - 2.2), Offset(x + 2.8, sY - 2.2), _linie(withAlpha(shade(f, -0.5), 0.45), 0.5));
    } else if (vorn && g.unterteil == Unterteil.hemd && const {Schnitt.anzug, Schnitt.mantel, Schnitt.gehrock, Schnitt.strickjacke, Schnitt.jacke}.contains(g.schnitt)) {
      if (!(g.schnitt == Schnitt.jacke && !g.leder)) _hemdkragen(c, m, sY - 0.4, 0.78 * (0.5 + 0.5 * p.frontAbs), _stoff(g.unter));
    } else if (!vorn) {
      final f = _stoff(g.aermelUnten ? g.unter : g.offeneJacke ?? g.farbe);
      final kragen = Path()
        ..moveTo(m - 4.2, sY - 2.4)
        ..quadraticBezierTo(m, sY - 0.8, m + 4.2, sY - 2.4)
        ..lineTo(m + 4.6, sY + 0.6)
        ..quadraticBezierTo(m, sY + 2.6, m - 4.6, sY + 0.6)
        ..close();
      _umriss(c, kragen, f, 1.0);
      c.drawPath(kragen, Paint()..color = shade(f, 0.1));
    }
    if (g.kopfhoerer) {
      c.drawArc(Rect.fromCenter(center: Offset(x, sY - 1.2), width: 11, height: 6.0), 0.1, math.pi - 0.2, false, _linie(const Color(0xFFE9E6E0), 1.4));
      for (final s in const [-1.0, 1.0]) {
        final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x + s * 5.0, sY - 0.6), width: 2.6, height: 4.2), const Radius.circular(1.2));
        c.drawRRect(r, _linie(FigurRig._tinte, 0.9));
        c.drawRRect(r, Paint()..color = const Color(0xFFF1EEE8));
      }
    }
  }

  void _schal(Canvas c, _Pose p, FigurAussehen a, double m, double nach) {
    final sY = p.schulterY;
    final f = _stoff(a.gewand.schal ?? a.akzent);
    if (p.front > -0.15 && a.gewand.halstuch) {
      // Halstuch: vorn ein kleines Dreieck mit Knoten.
      final spitze = Path()..addPolygon([Offset(m - 4.6, sY + 0.4), Offset(m + 4.6, sY + 0.4), Offset(m + 0.4, sY + 7.0)], true);
      _umriss(c, spitze, f, 1.0);
      c.drawPath(spitze, Paint()..color = shade(f, -0.08));
    } else if (p.front > -0.15) {
      final ende = Path()..addPolygon([Offset(m + 0.6, sY + 1), Offset(m + 3.8, sY + 0.6), Offset(m + 4.2 + nach * 0.5, sY + 12), Offset(m + 1.0 + nach * 0.5, sY + 12.4)], true);
      _umriss(c, ende, f, 1.0);
      c.drawPath(ende, Paint()..color = shade(f, -0.14));
      for (var i = 0; i < 4; i++) {
        c.drawLine(Offset(m + 1.3 + i * 0.9 + nach * 0.5, sY + 12), Offset(m + 1.2 + i * 0.95 + nach * 0.7, sY + 13.8), _linie(shade(f, 0.1), 0.5));
      }
    }
    final wickel = Path()
      ..moveTo(-5.0 + m * 0.5, sY - 3.4)
      ..quadraticBezierTo(m * 0.6, sY - 1.2, 5.0 + m * 0.5, sY - 3.4)
      ..quadraticBezierTo(6.0 + m * 0.5, sY + 0.2, 4.4 + m * 0.5, sY + 1.8)
      ..quadraticBezierTo(m * 0.6, sY + 4.4, -4.4 + m * 0.5, sY + 1.8)
      ..quadraticBezierTo(-6.0 + m * 0.5, sY + 0.2, -5.0 + m * 0.5, sY - 3.4)
      ..close();
    _umriss(c, wickel, f, 1.1);
    c.drawPath(wickel, Paint()..shader = Gradient.linear(Offset(-5, sY), Offset(5, sY + 2), [shade(f, 0.2), shade(f, -0.16)]));
    c.drawPath(
      Path()
        ..moveTo(-4.6 + m * 0.5, sY - 0.6)
        ..quadraticBezierTo(m * 0.6, sY + 2.0, 4.8 + m * 0.5, sY - 0.9),
      _linie(withAlpha(shade(f, -0.5), 0.5), 0.6),
    );
  }
}
