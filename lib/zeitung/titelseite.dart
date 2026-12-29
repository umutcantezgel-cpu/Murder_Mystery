part of 'zeitung_seite.dart';

/// Die Titelseite: Kopf mit zwei Laternen, Aufmacher, Rätsel, Meldungen, Kleinanzeigen zum Ausschneiden und Gutscheine
/// für alles, was es sonst noch täglich gibt.
class _Titelseite extends StatelessWidget {
  const _Titelseite({super.key, required this.ausgabe, required this.gestern, required this.krimi, required this.stand, required this.aelteste, required this.onKreuzwort, required this.onBild, required this.onTag, required this.onMappe, required this.onKrimi, required this.offeneFaelle, required this.onSammelband, required this.romane, required this.onRoman, required this.onZu});
  final Ausgabe ausgabe;
  final Loesungswort? gestern;
  final Wochenkrimi krimi;
  final List<Roman> romane;
  final ValueChanged<Roman> onRoman;
  final Zeitungsstand stand;
  final DateTime aelteste;
  final VoidCallback onKreuzwort, onBild, onMappe, onKrimi, onSammelband, onZu;
  final int offeneFaelle;
  final ValueChanged<DateTime> onTag;

  @override
  Widget build(BuildContext context) {
    final breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final l = L.of(context), a = ausgabe, t = Nachtkalender.schreibe(a.tag);
    final aufmacher = AlsBild(rand: 4, child: _Meldung(artikel: a.aufmacher, breit: breit, gross: true)), zweite = AlsBild(rand: 4, child: _Meldung(artikel: a.zweite, breit: breit));
    final raetsel = _Raetselecke(ausgabe: a, stand: stand, breit: breit, onKreuzwort: onKreuzwort, onBild: onBild);
    final kurz = _Kasten(
      titel: l.zeitung_kurz,
      breit: breit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final k in a.kurz)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(padding: const EdgeInsets.only(top: 9, right: 9), child: Transform.rotate(angle: math.pi / 4, child: const SizedBox.square(dimension: 7, child: ColoredBox(color: MDruck.tinte)))),
                  Expanded(child: Text(k, style: _lesetext(breit))),
                ],
              ),
            ),
        ],
      ),
    );
    final detektei = _Kasten(titel: l.zeitung_detektei, breit: breit, gerahmt: true, child: Text(a.detektei, style: _lesetext(breit)));
    final rat = _Kasten(
      titel: l.zeitung_rat,
      breit: breit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.rat.frage, style: _lesetext(breit).copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 7),
          Text(a.rat.antwort, style: _lesetext(breit)),
        ],
      ),
    );
    final krimikasten = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Krimikasten(krimi: krimi, teil: a.tag.weekday, stand: stand.krimi(krimi.kennung), breit: breit, onTap: onKrimi),
        const SizedBox(height: 10),
        _Randknopf(key: const ValueKey('zeitung-sammelband'), text: l.zeitung_sammel_link(offeneFaelle), icon: Icons.auto_stories_rounded, breit: breit, onTap: onSammelband),
      ],
    );
    // Vorn steht der erste, von dem noch kein Schluss gefunden ist. Die anderen warten darunter.
    final vorn = romane.firstWhere((r) => stand.roman(r.nr).schluesse.isEmpty, orElse: () => romane.last);
    final romankasten = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Romankasten(roman: vorn, lauf: stand.roman(vorn.nr), breit: breit, onTap: () => onRoman(vorn)),
        for (final r in romane)
          if (r != vorn) ...[const SizedBox(height: 10), _Romanzeile(roman: r, lauf: stand.roman(r.nr), breit: breit, onTap: () => onRoman(r))],
      ],
    );
    final wetter = AlsBild(rand: 4, child: _Wetter(text: a.wetter, monat: a.tag.month, breit: breit));
    final gutscheine = _Gutscheine(breit: breit);
    final aufloesung = gestern == null ? null : _Aufloesung(wort: gestern!, breit: breit);
    final kopf = AlsBild(rand: 6, child: _Kopf(ausgabe: a, breit: breit, heute: t == Nachtkalender.schreibe(Nachtkalender.heute)));
    final anzeigen = _Anzeigen(ausgabe: a, stand: stand, breit: breit, onMappe: onMappe);

    const luecke = SizedBox(height: 22);
    final Widget inhalt;
    if (breit) {
      const spalt = SizedBox(width: _Spaltenlinien.luft);
      inhalt = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          kopf,
          const SizedBox(height: 18),
          CustomPaint(
            painter: const _Spaltenlinien([38, 34, 28]),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 38, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [aufmacher, luecke, krimikasten, luecke, zweite])),
                spalt,
                Expanded(flex: 34, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [raetsel, luecke, gutscheine, luecke, rat])),
                spalt,
                Expanded(flex: 28, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [wetter, luecke, detektei, luecke, kurz, const SizedBox(height: 12), romankasten])),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Druckstrich(doppelt: true),
          const SizedBox(height: 14),
          anzeigen,
          if (aufloesung != null) ...[luecke, aufloesung],
        ],
      );
    } else {
      inhalt = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          kopf,
          const SizedBox(height: 14),
          aufmacher,
          luecke,
          raetsel,
          luecke,
          krimikasten,
          luecke,
          romankasten,
          luecke,
          wetter,
          luecke,
          zweite,
          luecke,
          gutscheine,
          luecke,
          detektei,
          luecke,
          kurz,
          const SizedBox(height: 12),
          rat,
          luecke,
          const Druckstrich(doppelt: true),
          const SizedBox(height: 8),
          anzeigen,
          if (aufloesung != null) ...[luecke, aufloesung],
        ],
      );
    }
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: MHintergrund(
        child: Stack(
          children: [
            RollFlaeche(
              padding: EdgeInsets.fromLTRB(breit ? 36 : 8, rand.top + (breit ? 24 : 64), breit ? 36 : 8, rand.bottom + 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Schatten und Papier sind weich, da genügt im Browser ein halb so feines Bild.
                          const Positioned.fill(child: AlsBild(rand: 34, feinheit: 0.5, child: CustomPaint(painter: _Blatt()))),
                          CustomPaint(
                            painter: const _Zacken(),
                            child: Padding(padding: breit ? const EdgeInsets.fromLTRB(44, 30, 44, 44) : const EdgeInsets.fromLTRB(16, 18, 16, 28), child: inhalt),
                          ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      _Stapel(tag: a.tag, aelteste: aelteste, stand: stand, breit: breit, onTag: onTag),
                      if (Zeitungsbote.gibtEs) _Klopfen(stand: stand),
                    ],
                  ),
                ),
              ),
            ),
            ZuEcke(onZu: onZu),
          ],
        ),
      ),
    );
  }
}

TextStyle _lesetext(bool breit) => MDruckSchrift.text.copyWith(fontSize: breit ? 18 : 17, height: 1.42);

/// Schlagzeilen: enger gesetzt als alles andere im Spiel.
TextStyle _schlagzeile(double groesse) => MDruckSchrift.text.copyWith(fontSize: groesse, height: 1.12, fontWeight: FontWeight.w700, letterSpacing: -0.2);

/// Das Blatt mit weichem Schatten.
class _Blatt extends CustomPainter {
  const _Blatt();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTRB(0, _Zacken.tief, size.width, size.height - _Zacken.tief);
    canvas
      ..drawRect(r.shift(const Offset(3, 6)), Paint()..color = const Color(0x90000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9))
      ..save()
      ..clipRect(r);
    const Blattmaler(knick: false).paint(canvas, size);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Blatt alt) => false;
}

/// Der gezackte Rand oben und unten, wie frisch aus der Druckerei.
class _Zacken extends CustomPainter {
  const _Zacken();
  static const tief = 2.4;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path();
    void kante(double y, double spitze) {
      p.moveTo(0, y);
      for (var x = 0.0; x < size.width; x += 6) {
        p
          ..lineTo(math.min(x + 3, size.width), spitze)
          ..lineTo(math.min(x + 6, size.width), y);
      }
      p.close();
    }

    kante(tief + 0.5, 0);
    kante(size.height - tief - 0.5, size.height);
    // Der Ton des Papiers am Rand (`Blattmaler`).
    canvas.drawPath(p, Paint()..color = Color.alphaBlend(const Color(0x225A3A10), zeitungspapier));
  }

  @override
  bool shouldRepaint(_Zacken alt) => false;
}

/// Die feinen Linien zwischen den Spalten, so lang wie die längste.
class _Spaltenlinien extends CustomPainter {
  const _Spaltenlinien(this.anteile);
  final List<int> anteile;
  static const luft = 45.0;

  @override
  void paint(Canvas canvas, Size size) {
    final frei = size.width - luft * (anteile.length - 1), ganz = anteile.fold(0, (n, a) => n + a);
    var x = 0.0;
    for (final a in anteile.take(anteile.length - 1)) {
      x += frei * a / ganz;
      canvas.drawLine(Offset(x + luft / 2, 0), Offset(x + luft / 2, size.height), Paint()..color = const Color(0x992A211B));
      x += luft;
    }
  }

  @override
  bool shouldRepaint(_Spaltenlinien alt) => false;
}

/// Der Kopf der Zeitung: Name zwischen zwei Laternen, darunter Nummer, Datum und Preis.
class _Kopf extends StatelessWidget {
  const _Kopf({required this.ausgabe, required this.breit, required this.heute});
  final Ausgabe ausgabe;
  final bool breit, heute;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), klein = MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 14.5, fontWeight: FontWeight.w600, color: MDruck.tinteLeiseKlar);
    final laterne = SizedBox(width: breit ? 62 : 32, height: breit ? 112 : 62, child: CustomPaint(painter: Laternenmaler(an: heute)));
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            laterne,
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: breit ? 20 : 6),
                child: Column(
                  children: [
                    Semantics(
                      header: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l.zeitung_titel, style: TextStyle(fontFamily: MSchriftFamilie.aktentitel('schlosskeller'), fontSize: breit ? 104 : 54, height: 1.1, color: MDruck.tinte)),
                      ),
                    ),
                    Text(l.zeitung_motto, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: breit ? 20 : 15.5, height: 1.25, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
            ),
            laterne,
          ],
        ),
        SizedBox(height: breit ? 12 : 8),
        const Druckstrich(doppelt: true, luft: 0),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: breit
              ? Row(
                  children: [
                    Expanded(child: Text(l.zeitung_nummer(ausgabe.nummer), style: klein)),
                    Text(DateFormat.MMMMEEEEd(sprache.value).format(ausgabe.tag), style: klein),
                    Expanded(child: Text(l.zeitung_preis, textAlign: TextAlign.end, style: klein)),
                  ],
                )
              : Row(
                  children: [
                    Text(l.zeitung_nummer(ausgabe.nummer), style: klein),
                    Expanded(child: Text(DateFormat.MMMMEEEEd(sprache.value).format(ausgabe.tag), textAlign: TextAlign.end, style: klein)),
                  ],
                ),
        ),
        const Druckstrich(luft: 0),
      ],
    );
  }
}

/// Eine Gaslaterne im Holzschnitt. Heute brennt sie, in alten Ausgaben ist sie aus.
class Laternenmaler extends CustomPainter {
  const Laternenmaler({this.an = true, this.farbe = MDruck.tinte});
  final bool an;
  final Color farbe;

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(size.width / 44, size.height / 80);
    canvas
      ..save()
      ..translate((size.width - 44 * k) / 2, size.height - 80 * k)
      ..scale(k);
    final t = Paint()..color = farbe, linie = Paint()..color = farbe..style = PaintingStyle.stroke..strokeWidth = 1.5..strokeCap = StrokeCap.round;
    if (an) {
      for (var i = 0; i < 12; i++) {
        final w = -math.pi + i * math.pi / 11, r = i.isEven ? 21.5 : 18.5;
        canvas.drawLine(Offset(22 + math.cos(w) * 15.5, 25 + math.sin(w) * 17), Offset(22 + math.cos(w) * r, 25 + math.sin(w) * (r + 2)), linie);
      }
    }
    // Das Glas läuft nach unten zu.
    final glas = Path()..moveTo(12.5, 17)..lineTo(31.5, 17)..lineTo(28, 37)..lineTo(16, 37)..close();
    canvas
      ..drawPath(glas, Paint()..color = an ? const Color(0xFFF5C94F) : const Color(0x22000000))
      ..drawPath(glas, linie)
      ..drawLine(const Offset(22, 17), const Offset(22, 37), linie..strokeWidth = 0.9)
      ..drawPath(Path()..moveTo(10, 17.5)..lineTo(16.5, 9.5)..lineTo(27.5, 9.5)..lineTo(34, 17.5)..close(), t)
      ..drawRect(const Rect.fromLTWH(19.5, 6.5, 5, 3.5), t)
      ..drawCircle(const Offset(22, 5), 2, t)
      ..drawRect(const Rect.fromLTWH(14.5, 36.5, 15, 2.6), t)
      ..drawPath(Path()..moveTo(20.4, 39)..lineTo(23.6, 39)..lineTo(24.6, 72)..lineTo(19.4, 72)..close(), t)
      ..drawRect(const Rect.fromLTWH(15.5, 44, 13, 1.8), t)
      ..drawCircle(const Offset(15.5, 44.9), 1.7, t)
      ..drawCircle(const Offset(28.5, 44.9), 1.7, t)
      ..drawPath(Path()..moveTo(17.5, 72)..lineTo(26.5, 72)..lineTo(29.5, 80)..lineTo(14.5, 80)..close(), t);
    if (an) canvas.drawPath(Path()..moveTo(22, 22)..quadraticBezierTo(26.5, 28, 22, 33)..quadraticBezierTo(17.5, 28, 22, 22), Paint()..color = const Color(0xFFFFF6D0));
    canvas.restore();
  }

  @override
  bool shouldRepaint(Laternenmaler alt) => alt.an != an || alt.farbe != farbe;
}

/// Ein Fundstück als grobes Zeitungsfoto: grau, mit Rasterpunkten.
class _Zeitungsfoto extends StatelessWidget {
  const _Zeitungsfoto({required this.ding, required this.samen, required this.verhaeltnis});
  final String ding;
  final int samen;
  final double verhaeltnis;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: verhaeltnis,
    child: DecoratedBox(
      decoration: BoxDecoration(border: Border.all(color: MDruck.tinte, width: 1.4)),
      child: Padding(padding: const EdgeInsets.all(3), child: ClipRect(child: CustomPaint(size: Size.infinite, painter: Fotomaler(ding, samen)))),
    ),
  );
}

class Fotomaler extends CustomPainter {
  const Fotomaler(this.ding, this.samen);
  final String ding;
  final int samen;

  static const _grau = ColorFilter.matrix([
    0.36, 0.5, 0.14, 0, 6, //
    0.34, 0.48, 0.14, 0, 4,
    0.3, 0.44, 0.13, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size, mitte = r.center, f = fundstuecke[ding] ?? fundstuecke['knopf']!;
    canvas.saveLayer(r, Paint()..colorFilter = _grau);
    canvas.drawRect(r, Paint()..shader = ui.Gradient.radial(Offset(size.width * 0.38, size.height * 0.3), size.longestSide * 0.85, const [Color(0xFFF4EFE4), Color(0xFFB9B2A4), Color(0xFF6A645A)], const [0, 0.55, 1]));
    // Eine Tischkante, damit das Ding irgendwo liegt.
    canvas.drawRect(Rect.fromLTRB(0, size.height * 0.8, size.width, size.height), Paint()..color = const Color(0x33000000));
    final k = math.min(size.width * 0.62 / f.breite, size.height * 0.68 / f.hoehe);
    canvas
      ..drawOval(Rect.fromCenter(center: mitte.translate(size.width * 0.03, f.hoehe * k * 0.12), width: f.breite * k * 1.08, height: f.hoehe * k * 1.05), Paint()..color = const Color(0x55000000)..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * 0.05))
      ..save()
      ..translate(mitte.dx, mitte.dy)
      ..rotate(samen.isEven ? -0.1 : 0.08)
      ..scale(k);
    maleFundstueck(canvas, ding, samen);
    canvas
      ..restore()
      ..restore();
    maleRaster(canvas, r, farbe: const Color(0x3A1A1208), dicke: 1.5);
  }

  @override
  bool shouldRepaint(Fotomaler alt) => alt.ding != ding || alt.samen != samen;
}

/// Eine Meldung mit Schlagzeile und Foto. Der Aufmacher nimmt die ganze Spalte.
class _Meldung extends StatelessWidget {
  const _Meldung({required this.artikel, required this.breit, this.gross = false});
  final Artikel artikel;
  final bool breit, gross;

  @override
  Widget build(BuildContext context) {
    final samen = artikel.titel.length, foto = artikel.ding;
    final titel = Semantics(header: true, child: Text(artikel.titel, style: _schlagzeile(gross ? (breit ? 42 : 30) : (breit ? 27 : 22))));
    if (gross) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titel,
          const SizedBox(height: 12),
          if (foto != null) ...[_Zeitungsfoto(ding: foto, samen: samen, verhaeltnis: 1.9), const SizedBox(height: 12)],
          _Initiale(text: artikel.text, breit: breit),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        titel,
        const SizedBox(height: 9),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(artikel.text, style: _lesetext(breit))),
            if (foto != null) ...[const SizedBox(width: 14), SizedBox(width: breit ? 150 : 108, child: _Zeitungsfoto(ding: foto, samen: samen, verhaeltnis: 0.86))],
          ],
        ),
      ],
    );
  }
}

/// Der erste Buchstabe steht groß neben zwei Zeilen.
class _Initiale extends StatelessWidget {
  const _Initiale({required this.text, required this.breit});
  final String text;
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final stil = _lesetext(breit).copyWith(fontSize: breit ? 20 : 18), skala = MediaQuery.textScalerOf(context);
    final gross = _schlagzeile(stil.fontSize! * 2.9).copyWith(height: 1);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final richtung = Directionality.of(context), anfang = text.characters.first, rest = text.substring(anfang.length);
          if (!RegExp(r'\p{L}', unicode: true).hasMatch(anfang)) return Text(text, style: stil);
          final a = TextPainter(text: TextSpan(text: anfang, style: gross), textDirection: richtung, textScaler: skala)..layout();
          final platz = box.maxWidth - a.width - 8;
          final p = TextPainter(text: TextSpan(text: rest, style: stil), textDirection: richtung, textScaler: skala, maxLines: 2)..layout(maxWidth: platz);
          final hoehe = p.preferredLineHeight * 2;
          final ende = p.didExceedMaxLines ? p.getPositionForOffset(Offset(platz, p.preferredLineHeight * 1.5)).offset : rest.length;
          // Am letzten Leerzeichen trennen, sonst reißt es das Wort auseinander.
          final schnitt = ende >= rest.length ? rest.length : rest.lastIndexOf(' ', ende);
          a.dispose();
          p.dispose();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: hoehe,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: hoehe, child: FittedBox(child: Text(anfang, textScaler: TextScaler.noScaling, style: gross))),
                    const SizedBox(width: 7),
                    Expanded(child: Text(rest.substring(0, schnitt), maxLines: 2, style: stil)),
                  ],
                ),
              ),
              if (schnitt < rest.length) Text(rest.substring(schnitt).trimLeft(), style: stil),
            ],
          );
        },
      ),
    );
  }
}

/// Ein Teil der Seite mit Überschrift, auf Wunsch im Rahmen.
class _Kasten extends StatelessWidget {
  const _Kasten({required this.titel, required this.child, required this.breit, this.gerahmt = false, this.ruht = true});
  final String titel;
  final Widget child;
  final bool breit, gerahmt;

  /// Nichts darin lässt sich antippen: Im Browser wird daraus ein Bild.
  final bool ruht;

  @override
  Widget build(BuildContext context) {
    final inhalt = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(titel, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 24 : 21, height: 1.15))),
        const Druckstrich(luft: 6),
        const SizedBox(height: 3),
        child,
      ],
    );
    if (!gerahmt) return ruht ? AlsBild(rand: 4, child: inhalt) : inhalt;
    return AlsBild(
      child: DecoratedBox(
        decoration: BoxDecoration(color: const Color(0x0F000000), border: Border.all(color: MDruck.tinte, width: 1.6)),
        child: Padding(padding: const EdgeInsets.all(3), child: DecoratedBox(decoration: BoxDecoration(border: Border.all(color: MDruck.tinte, width: 0.7)), child: Padding(padding: const EdgeInsets.fromLTRB(13, 10, 13, 13), child: inhalt))),
      ),
    );
  }
}

/// Das Wetter mit einem kleinen Holzschnitt der Jahreszeit.
class _Wetter extends StatelessWidget {
  const _Wetter({required this.text, required this.monat, required this.breit});
  final String text;
  final int monat;
  final bool breit;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(switch (monat) { 12 || 1 || 2 => Icons.ac_unit_rounded, 3 || 4 || 5 => Icons.filter_vintage_rounded, 6 || 7 || 8 => Icons.wb_sunny_rounded, _ => Icons.umbrella_rounded }, size: breit ? 46 : 40, color: MDruck.tinte),
      const SizedBox(width: 14),
      Expanded(
        child: Text.rich(
          TextSpan(children: [TextSpan(text: '${L.of(context).zeitung_wetter}  ', style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 21 : 19, height: 1.2)), TextSpan(text: text)]),
          style: _lesetext(breit),
        ),
      ),
    ],
  );
}

/// Die beiden Rätsel des Tages. Was gelöst ist, trägt seinen Stempel.
class _Raetselecke extends StatelessWidget {
  const _Raetselecke({required this.ausgabe, required this.stand, required this.breit, required this.onKreuzwort, required this.onBild});
  final Ausgabe ausgabe;
  final Zeitungsstand stand;
  final bool breit;
  final VoidCallback onKreuzwort, onBild;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = Nachtkalender.schreibe(ausgabe.tag), k = ausgabe.kreuzwort;
    final kw = stand.kreuzwort(t), bild = stand.bild(t), entwurf = stand.entwurf(t, sprache.value).$1;
    final angefangen = entwurf.isNotEmpty && kw == 0;
    Widget feld(String titel, String unter, Widget vorschau, int guete, VoidCallback tu, String key) => Semantics(
      button: true,
      label: '$titel. $unter',
      excludeSemantics: true,
      child: MTipp(
        key: ValueKey(key),
        onTap: tu,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titel, style: _schlagzeile(breit ? 25 : 21)),
            const SizedBox(height: 3),
            Text(unter, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 15.5, height: 1.25, color: MDruck.tinteLeiseKlar)),
            const SizedBox(height: 8),
            Stack(
              alignment: Alignment.center,
              children: [
                vorschau,
                if (guete > 0)
                  Transform.rotate(
                    angle: -0.1,
                    child: ColoredBox(
                      color: const Color(0xEAF7F1E3),
                      child: Padding(padding: const EdgeInsets.all(5), child: MStempel(text: stempelWort(l, guete), farbe: stempelTinte(guete), groesse: breit ? 25 : 21, winkel: 0)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    final gitter = feld(
      l.zeitung_kw_titel,
      kw > 0 ? l.kab_zeit(uhrzeit(stand.sekundenKreuzwort(t))) : (angefangen ? l.zeitung_kw_weiter : l.zeitung_kw_text(k.eintraege.length)),
      AspectRatio(aspectRatio: breit ? 1.35 : 1.7, child: AlsBild(child: CustomPaint(painter: _Gittervorschau(k, entwurf, geloest: kw > 0)))),
      kw,
      onKreuzwort,
      'zeitung-kreuzwort',
    );
    final bilder = feld(
      l.zeitung_bild_titel,
      bild > 0 ? l.kab_zeit(uhrzeit(stand.sekundenBild(t))) : l.zeitung_bild_text(ausgabe.bild.unterschiede.length),
      Row(
        children: [
          for (final echt in [true, false]) ...[
            if (!echt) const SizedBox(width: 8),
            Expanded(
              child: AspectRatio(
                aspectRatio: Faelschung.flaeche.width / Faelschung.flaeche.height,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(border: Border.all(color: MDruck.tinte, width: 1.4)),
                  child: Nachgereicht(nach: echt ? 3 : 5, child: AlsBild(child: CustomPaint(size: Size.infinite, painter: BildMaler(ausgabe.bild, echt: echt)))),
                ),
              ),
            ),
          ],
        ],
      ),
      bild,
      onBild,
      'zeitung-bild',
    );
    return DecoratedBox(
      decoration: BoxDecoration(color: const Color(0x66FFFFFF), border: Border.all(color: MDruck.tinte, width: 2.4)),
      child: Padding(
        padding: EdgeInsets.all(breit ? 16 : 13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [gitter, const SizedBox(height: 14), const Druckstrich(luft: 0), const SizedBox(height: 12), bilder]),
      ),
    );
  }
}

/// Der Roman: sein Foto, wie weit er ist und was als Nächstes ansteht.
class _Romankasten extends StatelessWidget {
  const _Romankasten({required this.roman, required this.lauf, required this.breit, required this.onTap});
  final Roman roman;
  final Romanlauf lauf;
  final bool breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), teil = roman.neuester(lauf), schluss = roman.schluss(lauf);
    final wieWeit = _wieWeit(l, roman, lauf);
    final text = schluss == null ? l.zeitung_roman_briefe : roman.schlussname(schluss);
    return Semantics(
      button: true,
      label: '${l.zeitung_roman}: ${roman.titel}, $wieWeit. $text',
      excludeSemantics: true,
      child: MTipp(
        key: const ValueKey('zeitung-roman'),
        onTap: onTap,
        child: AlsBild(
          rand: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0x44FFFFFF), border: Border.all(color: MDruck.tinte, width: 2.4)),
            child: Padding(
              padding: EdgeInsets.all(breit ? 16 : 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.zeitung_roman, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 24 : 21, height: 1.15)),
                  const Druckstrich(luft: 6),
                  const SizedBox(height: 6),
                  AspectRatio(aspectRatio: 2.2, child: Nachgereicht(nach: 9, child: CustomPaint(size: Size.infinite, painter: romanfoto(roman, teil, lauf, reihen: 2)))),
                  const SizedBox(height: 10),
                  Text(roman.titel, style: _schlagzeile(breit ? 29 : 25)),
                  Text('${l.zeitung_roman_von(roman.von)}  ·  $wieWeit', style: MDruckSchrift.leise.copyWith(fontSize: breit ? 16.5 : 15, height: 1.3, fontWeight: FontWeight.w600, color: MDruck.tinteLeiseKlar)),
                  const SizedBox(height: 7),
                  Text(text, style: _lesetext(breit)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _wieWeit(L l, Roman roman, Romanlauf lauf) =>
    roman.schluss(lauf) == null ? l.zeitung_roman_teil(roman.neuester(lauf) + 1, roman.teile) : l.zeitung_roman_schluesse(lauf.schluesse.length, roman.schluesse.length);

/// Der andere Roman: nur Titel und Stand, unter dem großen Kasten.
class _Romanzeile extends StatelessWidget {
  const _Romanzeile({required this.roman, required this.lauf, required this.breit, required this.onTap});
  final Roman roman;
  final Romanlauf lauf;
  final bool breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), wieWeit = _wieWeit(l, roman, lauf);
    return Semantics(
      button: true,
      label: '${l.zeitung_roman_auch} ${roman.titel}, $wieWeit',
      excludeSemantics: true,
      child: MTipp(
        key: ValueKey('zeitung-roman-${roman.nr}'),
        onTap: onTap,
        child: AlsBild(
          child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0x44FFFFFF), border: Border.all(color: MDruck.tinte, width: 1.2)),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: breit ? 16 : 13, vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.zeitung_roman_auch, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 16.5 : 15, height: 1.3, fontWeight: FontWeight.w600, color: MDruck.tinteLeiseKlar)),
                  Text(roman.titel, style: _schlagzeile(breit ? 22 : 20)),
                  Text(wieWeit, style: _lesetext(breit)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Wochenkrimi auf der Titelseite: Titel, der Anfang der Spur von heute und die fünf Gesichter mit dem, was schon
/// angestrichen ist.
class _Krimikasten extends StatelessWidget {
  const _Krimikasten({required this.krimi, required this.teil, required this.stand, required this.breit, required this.onTap});
  final Wochenkrimi krimi;
  final int teil;
  final Krimistand stand;
  final bool breit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = stand;
    final anriss = s.gelesen ? (s.richtig ? l.zeitung_krimi_richtig : l.zeitung_krimi_falsch) : (teil == Wochenkrimi.sonntag ? l.zeitung_krimi_ende_heute : krimi.anriss(teil));
    return Semantics(
      button: true,
      label: '${l.zeitung_krimi}, ${l.zeitung_krimi_teil(teil)}. ${krimi.titel}. $anriss',
      excludeSemantics: true,
      child: MTipp(
        key: const ValueKey('zeitung-krimi'),
        onTap: onTap,
        child: AlsBild(
          rand: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0x44FFFFFF), border: Border.all(color: MDruck.tinte, width: 2.4)),
            child: Padding(
              padding: EdgeInsets.all(breit ? 16 : 13),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: Text(l.zeitung_krimi, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 24 : 21, height: 1.15))),
                      Text(l.zeitung_krimi_teil(teil), style: MDruckSchrift.leise.copyWith(fontSize: breit ? 16.5 : 15, fontWeight: FontWeight.w600, color: MDruck.tinteLeiseKlar)),
                    ],
                  ),
                  const Druckstrich(luft: 6),
                  const SizedBox(height: 4),
                  Text(krimi.titel, style: _schlagzeile(breit ? 29 : 25)),
                  const SizedBox(height: 6),
                  Text(anriss, style: _lesetext(breit)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (final (i, v) in krimi.verdaechtige.indexed) ...[
                        if (i > 0) SizedBox(width: breit ? 11 : 9),
                        Expanded(
                          child: AspectRatio(
                            aspectRatio: 1 / Personenfoto.hoehe,
                            child: LayoutBuilder(builder: (context, g) => MarkiertesFoto(look: v.look, breite: g.maxWidth, gestrichen: s.gestrichen.contains(i), tipp: s.tipp == i, alsBild: false)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Das Kreuzworträtsel verkleinert, mit dem, was schon dasteht.
class _Gittervorschau extends CustomPainter {
  const _Gittervorschau(this.k, this.buchstaben, {required this.geloest});
  final Kreuzwort k;
  final String buchstaben;
  final bool geloest;

  @override
  void paint(Canvas canvas, Size size) {
    final e = math.min(size.width / k.breite, size.height / k.hoehe);
    canvas.translate((size.width - e * k.breite) / 2, (size.height - e * k.hoehe) / 2);
    final weiss = Paint()..color = const Color(0xFFFDFAF2), gelb = Paint()..color = textmarker, rand = Paint()..color = MDruck.tinte..style = PaintingStyle.stroke..strokeWidth = 1.1;
    for (var i = 0; i < k.loesung.length; i++) {
      final richtig = k.loesung[i];
      if (richtig == null) continue;
      final r = Rect.fromLTWH(i % k.breite * e, i ~/ k.breite * e, e, e);
      canvas
        ..drawRect(r, k.schlussfelder.contains(i) ? gelb : weiss)
        ..drawRect(r, rand);
      final da = geloest ? richtig : (i < buchstaben.length ? buchstaben[i] : ' ');
      if (da.trim().isEmpty || da == '.') continue;
      final t = TextPainter(text: TextSpan(text: da, style: MDruckSchrift.hand.copyWith(fontSize: e * 0.85, height: 1)), textDirection: TextDirection.ltr)..layout();
      t
        ..paint(canvas, r.center - Offset(t.width / 2, t.height / 2))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(_Gittervorschau alt) => alt.k != k || alt.buchstaben != buchstaben || alt.geloest != geloest;
}

/// Gutscheine zum Einlösen: Fall, Nacht, Runde, Band, Zug, Schrank, Sender und Tisch des Tages, dazu der Kurzkrimi, sobald es ihn gibt.
class _Gutscheine extends StatelessWidget {
  const _Gutscheine({required this.breit});
  final bool breit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), m = context.watch<MetaStore>(), h = Nachtkalender.heute;
    final scheine = [
      (l.tagesfall_titel, l.zeitung_schein_fall, Icons.gavel_rounded, m.tagesfall(Tagesfall.kennung(h)) != null, '${Routes.tagesfall}?aus=zeitung'),
      (l.phaus_tag_titel, l.zeitung_schein_nacht, Icons.cottage_rounded, m.naechte.containsKey(Nachtkalender.kennung(h)), '${Routes.puppenhaus}?tag=heute&aus=zeitung'),
      (l.kab_tag_titel, l.zeitung_schein_runde, Icons.extension_rounded, m.kabinett.tagFertig(Nachtkalender.schreibe(h)), '${Routes.kabinett}?tag=heute&aus=zeitung'),
      (l.ohr_tag, l.zeitung_schein_band, Icons.hearing_rounded, m.baender.containsKey(Nachtkalender.kennung(h)), '${Routes.ohrenzeuge}?tag=heute&aus=zeitung'),
      (l.zeuge_tag, l.zeitung_schein_zug, Icons.train_rounded, m.augenzeuge.tag(Nachtkalender.schreibe(h)) != null, '${Routes.augenzeuge}?tag=heute&aus=zeitung'),
      (l.unruh_tag, l.zeitung_schein_schrank, Icons.key_rounded, m.unruh.sterne(Bauplan.des(Nachtkalender.schreibe(h)).kennung) > 0, '${Routes.unruh}?tag=heute&aus=zeitung'),
      (l.peil_tag, l.zeitung_schein_sender, Icons.settings_input_antenna_rounded, m.peilungen.containsKey(Nachtkalender.kennung(h)), '${Routes.peilwagen}?tag=heute&aus=zeitung'),
      (l.pass_tagestisch, l.zeitung_schein_tisch, Icons.directions_boat_rounded, (m.passagiere.tag(Nachtkalender.schreibe(h)) ?? 0) > 0, '${Routes.passagiere}?tag=heute&aus=zeitung'),
      if (m.sendungen.isNotEmpty) (l.send_kurz, l.zeitung_schein_kurz, Icons.mic_rounded, m.kurzkrimis.containsKey(Nachtkalender.kennung(h)), '${Routes.aufSendung}?tag=heute&aus=zeitung'),
    ];
    return _Kasten(
      titel: l.zeitung_scheine,
      breit: breit,
      ruht: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (titel, text, icon, da, ziel) in scheine)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Semantics(
                button: true,
                label: da ? '$titel. ${l.zeitung_schein_da}' : '$titel. $text',
                excludeSemantics: true,
                child: MTipp(
                  key: ValueKey('schein-$ziel'),
                  onTap: () => context.go(ziel),
                  child: AlsBild(
                    child: CustomPaint(
                      painter: const _Schnittlinie(),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
                        child: Row(
                          children: [
                            Icon(icon, size: 30, color: MDruck.tinte),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(titel, style: _schlagzeile(breit ? 20 : 18.5)),
                                  Text(da ? l.zeitung_schein_da : text, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 16.5 : 15.5, height: 1.25, color: MDruck.tinteLeiseKlar)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(da ? Icons.check_circle_rounded : Icons.arrow_forward_rounded, size: 27, color: da ? const Color(0xFF2F6B3C) : MDruck.tinte),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Der gestrichelte Rand zum Ausschneiden.
class _Schnittlinie extends CustomPainter {
  const _Schnittlinie({this.loch = false});

  /// Hier ist schon geschnitten: Man sieht auf das Dunkle darunter.
  final bool loch;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(1);
    if (loch) {
      canvas
        ..drawRect(r, Paint()..color = const Color(0xFF26333F))
        ..drawRect(r, Paint()..shader = ui.Gradient.linear(r.topLeft, r.topLeft + const Offset(4, 12), const [Color(0x99000000), Color(0x00000000)]));
      return;
    }
    final striche = <Offset>[];
    void kante(Offset a, Offset b) {
      final l = (b - a).distance, v = (b - a) / l;
      for (var s = 0.0; s < l; s += 9) {
        striche
          ..add(a + v * s)
          ..add(a + v * math.min(s + 5.5, l));
      }
    }

    kante(r.topLeft, r.topRight);
    kante(r.topRight, r.bottomRight);
    kante(r.bottomRight, r.bottomLeft);
    kante(r.bottomLeft, r.topLeft);
    canvas
      ..drawRect(r, Paint()..color = const Color(0x44FFFFFF))
      ..drawPoints(ui.PointMode.lines, striche, Paint()..color = MDruck.tinte..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(_Schnittlinie alt) => alt.loch != loch;
}

/// Kleinanzeigen. Wer eine antippt, schneidet sie aus; sie liegt dann in der Schnipselmappe, und hier bleibt ein Loch.
class _Anzeigen extends StatelessWidget {
  const _Anzeigen({required this.ausgabe, required this.stand, required this.breit, required this.onMappe});
  final Ausgabe ausgabe;
  final Zeitungsstand stand;
  final bool breit;
  final VoidCallback onMappe;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(l.zeitung_anzeigen, style: MDruckSchrift.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15))),
        const SizedBox(height: 2),
        Text(l.zeitung_anzeigen_text, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17 : 15.5, color: MDruck.tinteLeiseKlar)),
        const SizedBox(height: 12),
        _Mauer(
          spalten: breit ? 5 : 2,
          luft: breit ? 16 : 11,
          children: [
            for (final (i, a) in ausgabe.anzeigen.indexed)
              _Schnipselplatz(key: ValueKey('anzeige-${a.nr}'), anzeige: a, weg: stand.schnipsel.contains(a.nr), schief: ((i * 7 + a.nr) % 5 - 2) * 0.009, breit: breit, onSchnitt: () => stand.schneideAus(a.nr)),
          ],
        ),
        const SizedBox(height: 14),
        Align(
          alignment: Alignment.centerLeft,
          child: _Randknopf(key: const ValueKey('zeitung-mappe'), text: l.zeitung_mappe_stand(stand.schnipsel.length), icon: Icons.content_cut_rounded, breit: breit, onTap: stand.schnipsel.isEmpty ? null : onMappe),
        ),
      ],
    );
  }
}

/// Ein Knopf unter einem Kasten, der zu einer Sammlung führt.
class _Randknopf extends StatelessWidget {
  const _Randknopf({super.key, required this.text, required this.icon, required this.breit, required this.onTap});
  final String text;
  final IconData icon;
  final bool breit;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 21),
    label: Text(text),
    style: OutlinedButton.styleFrom(
      foregroundColor: MDruck.tinte,
      disabledForegroundColor: MDruck.tinteLeiseKlar,
      side: const BorderSide(color: MDruck.tinte, width: 1.4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4))),
      textStyle: MDruckSchrift.leise.copyWith(fontSize: breit ? 18 : 16.5, fontWeight: FontWeight.w600),
      minimumSize: const Size(0, 48),
    ),
  );
}

/// Verteilt Kinder verschiedener Höhe auf Spalten.
class _Mauer extends StatelessWidget {
  const _Mauer({required this.spalten, required this.luft, required this.children});
  final int spalten;
  final double luft;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var s = 0; s < spalten; s++) ...[
        if (s > 0) SizedBox(width: luft),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (var i = s; i < children.length; i += spalten) Padding(padding: EdgeInsets.only(bottom: luft), child: children[i])])),
      ],
    ],
  );
}

class _Schnipselplatz extends StatefulWidget {
  const _Schnipselplatz({super.key, required this.anzeige, required this.weg, required this.schief, required this.breit, required this.onSchnitt});
  final Anzeige anzeige;
  final bool weg, breit;
  final double schief;
  final VoidCallback onSchnitt;

  @override
  State<_Schnipselplatz> createState() => _SchnipselplatzState();
}

class _SchnipselplatzState extends State<_Schnipselplatz> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 620), value: widget.weg ? 1 : 0);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _schneide() {
    Klang.instanz.spiele('regung_schere');
    if (MBewegung.ruhig(context)) {
      _c.value = 1;
    } else {
      unawaited(_c.forward());
    }
    widget.onSchnitt();
  }

  @override
  Widget build(BuildContext context) {
    final text = Padding(padding: const EdgeInsets.fromLTRB(12, 11, 12, 12), child: Text(widget.anzeige.text, style: MDruckSchrift.maschine.copyWith(fontSize: widget.breit ? 16.5 : 15, height: 1.36)));
    return Semantics(
      button: !widget.weg,
      label: widget.weg ? L.of(context).zeitung_loch : '${widget.anzeige.text} ${L.of(context).zeitung_ausschneiden}',
      excludeSemantics: true,
      child: MTipp(
        onTap: widget.weg ? null : _schneide,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Der Platz bleibt so groß, wie die Anzeige war.
            Visibility(visible: false, maintainSize: true, maintainAnimation: true, maintainState: true, child: text),
            if (widget.weg) const Positioned.fill(child: CustomPaint(painter: _Schnittlinie(loch: true))),
            AnimatedBuilder(
              animation: _c,
              builder: (context, kind) {
                if (_c.value == 1) return const SizedBox.shrink();
                final t = Curves.easeInCubic.transform(_c.value);
                return Transform.translate(offset: Offset(26 * t, 210 * t), child: Transform.rotate(angle: widget.schief + t * 0.7, child: Transform.scale(scale: 1 - t * 0.75, child: kind)));
              },
              child: AlsBild(child: CustomPaint(painter: _Schnipselpapier(widget.weg), child: text)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Schnipselpapier extends CustomPainter {
  const _Schnipselpapier(this.lose);
  final bool lose;

  @override
  void paint(Canvas canvas, Size size) {
    if (lose) canvas.drawRect(Offset.zero & size, Paint()..color = zeitungspapier);
    const _Schnittlinie().paint(canvas, size);
  }

  @override
  bool shouldRepaint(_Schnipselpapier alt) => alt.lose != lose;
}

/// Die Auflösung von gestern steht auf dem Kopf, wie es sich gehört. Antippen dreht das Blatt.
class _Aufloesung extends StatefulWidget {
  const _Aufloesung({required this.wort, required this.breit});
  final Loesungswort wort;
  final bool breit;

  @override
  State<_Aufloesung> createState() => _AufloesungState();
}

class _AufloesungState extends State<_Aufloesung> {
  bool _gedreht = false;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), text = '${l.zeitung_gestern}: ${widget.wort.wort}. ${widget.wort.satz}';
    return Semantics(
      button: true,
      label: _gedreht ? text : l.zeitung_gestern_dreh,
      excludeSemantics: true,
      child: MTipp(
        key: const ValueKey('zeitung-gestern'),
        onTap: () {
          Klang.instanz.spiele('blatt', laut: 0.6);
          setState(() => _gedreht = !_gedreht);
        },
        child: Column(
          children: [
            const Druckstrich(luft: 0),
            const SizedBox(height: 10),
            AnimatedRotation(
              turns: _gedreht ? 0 : 0.5,
              duration: MBewegung.ruhig(context) ? Duration.zero : const Duration(milliseconds: 420),
              curve: Curves.easeInOutCubic,
              child: Text(text, textAlign: TextAlign.center, style: _lesetext(widget.breit).copyWith(fontSize: widget.breit ? 18 : 16, fontStyle: FontStyle.italic)),
            ),
            const SizedBox(height: 10),
            const Druckstrich(luft: 0),
          ],
        ),
      ),
    );
  }
}

/// Der Stapel der letzten Ausgaben unter dem Blatt.
class _Stapel extends StatelessWidget {
  const _Stapel({required this.tag, required this.aelteste, required this.stand, required this.breit, required this.onTag});
  final DateTime tag, aelteste;
  final Zeitungsstand stand;
  final bool breit;
  final ValueChanged<DateTime> onTag;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), h = Nachtkalender.heute;
    return Column(
      children: [
        Text(l.zeitung_stapel, style: s.ueberschrift.copyWith(fontSize: breit ? 26 : 21)),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 9,
          runSpacing: 9,
          children: [
            for (var i = 0; i <= Ausgabe.rueckblick; i++)
              if (DateTime(h.year, h.month, h.day - i) case final t when !t.isBefore(aelteste))
                () {
                  final k = Nachtkalender.schreibe(t), hier = t == tag, da = [stand.kreuzwort(k), stand.bild(k)].where((g) => g > 0).length;
                  final name = i == 0 ? l.zeitung_heute : DateFormat.EEEE(sprache.value).format(t);
                  return Semantics(
                    button: true,
                    selected: hier,
                    label: '$name, ${l.zeitung_stapel_stand(da)}',
                    excludeSemantics: true,
                    child: MTipp(
                      key: ValueKey('ausgabe-$i'),
                      onTap: hier ? null : () => onTag(t),
                      child: Container(
                        constraints: BoxConstraints(minWidth: breit ? 128 : 100),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        decoration: BoxDecoration(color: hier ? zeitungspapier : const Color(0xFFBDB6A5), borderRadius: BorderRadius.circular(2), border: Border.all(color: hier ? f.akzent : const Color(0x00000000), width: 2.4)),
                        child: Column(
                          children: [
                            Text(name, style: MDruckSchrift.leise.copyWith(fontSize: breit ? 17.5 : 15.5, fontWeight: FontWeight.w700, color: MDruck.tinte, height: 1.2)),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final (g, icon) in [(stand.kreuzwort(k), Icons.grid_on_rounded), (stand.bild(k), Icons.image_search_rounded)])
                                  Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Icon(g > 0 ? Icons.check_circle_rounded : icon, size: 20, color: g > 0 ? const Color(0xFF2A5E36) : MDruck.tinteLeiseKlar)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }(),
          ],
        ),
      ],
    );
  }
}

/// Auf Handy und Tablet: ob und wann die Zeitung mit ihrer Schlagzeile anklopft, dazu das Widget für Android.
class _Klopfen extends StatefulWidget {
  const _Klopfen({required this.stand});
  final Zeitungsstand stand;

  @override
  State<_Klopfen> createState() => _KlopfenState();
}

class _KlopfenState extends State<_Klopfen> {
  static const _stunden = [8, 12, 19];
  bool _verboten = false;

  Future<void> _waehle(int? stunde) async {
    final erlaubt = stunde == null || await Zeitungsbote.erlaubnis();
    if (!mounted) return;
    setState(() => _verboten = !erlaubt);
    if (!erlaubt) return;
    Klang.instanz.spiele('tippen');
    widget.stand.klopftUm = stunde;
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), f = MFarben.von(context), um = widget.stand.klopftUm;
    return Padding(
      padding: const EdgeInsets.only(top: 34),
      child: Column(
        children: [
          Text(l.zeitung_bote_titel, textAlign: TextAlign.center, style: s.ueberschrift.copyWith(fontSize: 21)),
          const SizedBox(height: 4),
          Text(l.zeitung_bote_text, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 16, height: 1.3)),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 9,
            runSpacing: 9,
            children: [
              for (final h in [null, ..._stunden])
                Semantics(
                  button: true,
                  selected: um == h,
                  child: MTipp(
                    key: ValueKey('klopfen-${h ?? 'nie'}'),
                    onTap: um == h ? null : () => unawaited(_waehle(h)),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: MMass.tippflaeche, minWidth: 76),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: um == h ? f.akzent : const Color(0x22FFFFFF), borderRadius: BorderRadius.circular(3)),
                      child: Center(widthFactor: 1, child: Text(h == null ? l.zeitung_bote_nie : l.zeitung_bote_um(h), style: s.text.copyWith(fontSize: 17, fontWeight: FontWeight.w600, height: 1.2, color: um == h ? f.akzentAuf : f.papier))),
                    ),
                  ),
                ),
            ],
          ),
          if (_verboten) Padding(padding: const EdgeInsets.only(top: 12), child: Text(l.zeitung_bote_verboten, textAlign: TextAlign.center, style: s.text.copyWith(fontSize: 16, height: 1.3, color: f.akzentHell))),
          if (Zeitungsbote.hatWidget)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: MKnopf(key: const ValueKey('zeitung-anheften'), text: l.zeitung_bote_widget, icon: Icons.widgets_rounded, art: MKnopfArt.zweit, onPressed: () => unawaited(Zeitungsbote.anheften())),
            ),
        ],
      ),
    );
  }
}

/// Die Schnipselmappe: alles, was man je ausgeschnitten hat, mit Klebestreifen auf Karton.
class _Mappe extends StatelessWidget {
  const _Mappe({required this.vorrat, required this.stand, required this.onZu});
  final Blattvorrat vorrat;
  final Zeitungsstand stand;
  final VoidCallback onZu;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), s = MSchrift.von(context), breit = MRahmen.doppelseite(context), rand = MediaQuery.paddingOf(context);
    final da = [for (final nr in stand.schnipsel.reversed) if (nr >= 0 && nr < vorrat.anzeigen.length) vorrat.anzeigen[nr]];
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: MHintergrund(
        child: Stack(
          children: [
            RollFlaeche(
              padding: EdgeInsets.fromLTRB(breit ? 48 : 14, rand.top + (breit ? 26 : 16), breit ? 48 : 14, rand.bottom + 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1280),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 60),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(header: true, child: Text(l.zeitung_mappe, style: s.titel.copyWith(fontSize: breit ? 54 : 34, height: 1.05))),
                            const SizedBox(height: 4),
                            Text(l.zeitung_mappe_text(da.length, vorrat.anzeigen.length), style: s.text.copyWith(fontSize: breit ? 20 : 17, height: 1.3)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Mauer(
                        spalten: breit ? 4 : 2,
                        luft: breit ? 24 : 14,
                        children: [
                          for (final a in da)
                            Transform.rotate(
                              angle: ((a.nr * 7) % 9 - 4) * 0.0075,
                              child: AlsBild(
                                rand: 12,
                                child: CustomPaint(
                                  painter: const _Klebeschnipsel(),
                                  child: Padding(padding: const EdgeInsets.fromLTRB(14, 20, 14, 15), child: Text(a.text, style: MDruckSchrift.maschine.copyWith(fontSize: breit ? 17.5 : 15, height: 1.38))),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ZuEcke(onZu: onZu),
          ],
        ),
      ),
    );
  }
}

class _Klebeschnipsel extends CustomPainter {
  const _Klebeschnipsel();

  @override
  void paint(Canvas canvas, Size size) {
    // Mit der Schere geht es nie ganz gerade.
    final p = Path()..moveTo(0, 2)..lineTo(size.width * 0.52, 0)..lineTo(size.width, 3)..lineTo(size.width - 2, size.height * 0.6)..lineTo(size.width, size.height)..lineTo(size.width * 0.4, size.height - 2)..lineTo(1, size.height)..close();
    canvas
      ..drawPath(p.shift(const Offset(2, 4)), Paint()..color = const Color(0x88000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4))
      ..drawPath(p, Paint()..color = zeitungspapier)
      ..save()
      ..translate(size.width / 2, 2)
      ..rotate(-0.04)
      ..drawRect(Rect.fromCenter(center: Offset.zero, width: math.min(74, size.width * 0.5), height: 19), Paint()..color = const Color(0xB3E9D9A6))
      ..restore();
  }

  @override
  bool shouldRepaint(_Klebeschnipsel alt) => false;
}
