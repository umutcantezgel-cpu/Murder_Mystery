import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../stil/stil.dart';
import '../ui/haptics.dart';
import 'aufgabe.dart';
import 'bild/stift.dart';
import 'bild/untergrund.dart';
import 'handgriff.dart';
import 'rahmen.dart';

/// Ein Zettel an der Wand. Er federt von [ort] nach [ziel] und hebt sich, wenn
/// man ihn anfasst.
class WandStueck {
  WandStueck(this.text, this.samen);

  final String text;
  final int samen;
  Size groesse = Size.zero, _textGroesse = Size.zero;
  double schrift = 15;
  (double, double, TextScaler)? _mass;
  Offset ort = Offset.zero, ziel = Offset.zero, _tempo = Offset.zero;
  double hoch = 0, hochZiel = 0;

  /// Sitzt schon richtig und lässt sich nicht mehr bewegen.
  bool fest = false;

  /// Von der Wand gefallen.
  bool weg = false;

  /// Hängt am Finger und folgt ihm ohne Verzug.
  bool amFinger = false;

  double get neigung => ((samen * 7919 % 13) - 6) * 0.0032;
  Rect get feld => ort & groesse;
  Rect get zielFeld => ziel & groesse;

  bool _schritt(double dt, bool sofort) {
    if (sofort) {
      ort = ziel;
      hoch = hochZiel;
      return amFinger;
    }
    if (amFinger) {
      ort = ziel;
      _tempo = Offset.zero;
      hoch += (hochZiel - hoch) * (1 - math.exp(-dt * 16));
      return true;
    }
    _tempo += ((ziel - ort) * 320 - _tempo * 27) * dt;
    ort += _tempo * dt;
    hoch += (hochZiel - hoch) * (1 - math.exp(-dt * 16));
    if ((ziel - ort).distance < 0.3 && _tempo.distance < 4 && (hochZiel - hoch).abs() < 0.01) {
      ort = ziel;
      hoch = hochZiel;
      _tempo = Offset.zero;
      return false;
    }
    return true;
  }
}

/// Ein gespannter Faden zwischen zwei Nadeln.
class WandFaden {
  const WandFaden(this.von, this.nach, this.farbe, {this.schwung = 0, this.lose = false});

  final Offset von, nach;
  final Color farbe;

  /// Wie weit er gerade ausschwingt, in Bildpunkten.
  final double schwung;

  /// Das Ende hängt noch am Finger.
  final bool lose;
}

/// Eine Nadel mit Glaskopf.
class WandNadel {
  const WandNadel(this.ort, this.farbe, {this.gold = false});

  final Offset ort;
  final Color farbe;
  final bool gold;
}

/// Garnfarben, die sich auch nebeneinander gut unterscheiden.
const garnfarben = [Color(0xFFC23B32), Color(0xFF2F6FA3), Color(0xFF3F8A57), Color(0xFFD86C94), Color(0xFF7B4FA8), Color(0xFF39A0A0), Color(0xFFE57A3C), Color(0xFFE8E0CE)];

/// Was die Aufgaben an der Pinnwand teilen (Reihe legen, Fäden spannen,
/// stempeln): die Wand mit der Aufgabe auf einem Blatt, Zettel, die sich ziehen
/// und antippen lassen, Tipps, Prüfen und das Ende.
abstract class PinnwandZustand<T extends StatefulWidget> extends AufgabeZustand<T> {
  final _inhalt = GlobalKey(), _rollen = ScrollController();
  Timer? _rollUhr, _nadelUhr;
  _Wandbild? _wand;
  Size _vermessen = Size.zero;
  TextScaler _scaler = TextScaler.noScaling;
  double _oben = 0, _frei = 0;

  bool breit = false, rollt = false, tastatur = false;

  /// Worauf die Tasten zeigen.
  int marke = 0;

  /// So viele Nadeln sind am Ende schon golden.
  int gold = 0;

  // Das füllt jede Aufgabe selbst aus.

  String? standText(L l) => null;
  List<WandStueck> get stuecke;

  /// Wie viele Nadeln am Ende golden werden.
  int get goldAnzahl => stuecke.length;

  /// Sätze unter der Aufgabe, die sich durchstreichen lassen.
  List<String> get hinweise => szene.worte('hinweise');
  String get grund => 'kork';

  /// So viel Abstand kommt zwischen zwei Zetteln noch dazu.
  double luft = 0;

  /// Welcher Teil des freien Platzes über den Zetteln bleibt.
  double get freiOben => 0.4;

  /// Setzt Größe und Ziel jedes Zettels ab [oben]. Gibt die Unterkante zurück.
  double ordne(Size flaeche, double oben);

  List<WandFaden> faeden() => const [];

  /// Fäden, die hinter den Zetteln laufen, damit sie keine Schrift verdecken.
  List<WandFaden> faedenHinten() => const [];
  List<WandNadel> nadeln() => const [];

  /// Zeichnet über Zettel, Fäden und Nadeln.
  void maleDarueber(Canvas c) {}
  double get polsterLinks => 16;
  double get polsterRechts => 14;

  /// Folgt der Zettel dem Finger (sonst nur ein Faden)?
  bool get zettelWandern => false;

  /// Zieht man hier quer, darf es auch auf einer rollenden Wand gleich losgehen.
  bool get querZiehen => false;

  /// Weitere Dinge an der Wand, über den Zetteln.
  List<Widget> zusatz(Size flaeche) => const [];

  bool darfZiehen(int i) => !stuecke[i].fest;
  void beginneZug(int i, Offset p) {}
  void zieheZug(int i, Offset p) {}
  void beendeZug(int i, Offset p) {}
  void tippeAn(int i);

  /// Pfeiltaste: neue Marke.
  void wandere(int dx, int dy);

  /// Noch etwas in Bewegung?
  bool schritt(double dt) => false;

  String beschreibe(int i, L l) => stuecke[i].text;
  void schiebe(int i, int um) {}

  // Der Rest ist für alle gleich.

  /// Wie weit der Inhalt nach unten rückte, damit er mittig hängt.
  double get frei => _frei;
  @override
  void dispose() {
    _nadelUhr?.cancel();
    _rollUhr?.cancel();
    _rollen.dispose();
    _wand?.dispose();
    super.dispose();
  }

  @override
  bool get beschaeftigt => _amZug != null;

  @override
  bool takt(double dt) {
    var lebt = false;
    for (final s in stuecke) {
      if (s._schritt(dt, ruhig)) lebt = true;
    }
    return schritt(dt) || lebt;
  }

  /// Wie weit ein loser Faden gerade schwingt.
  double schwung([int i = 0]) => ruhig ? 0 : math.sin(stoss * 13 + i) * 9 * math.exp(-stoss * 3.4);

  /// Größe eines Zettels für [breite], mit kleinerer Schrift, falls sonst ein Wort bräche.
  void messe(WandStueck s, double breite, double schrift) {
    if (s._mass == (breite, schrift, _scaler)) {
      s.groesse = s._textGroesse;
      return;
    }
    s._mass = (breite, schrift, _scaler);
    final innen = breite - polsterLinks - polsterRechts;
    s.schrift = schrift;
    double wort() {
      final p = TextPainter(text: TextSpan(text: s.text.split(RegExp(r'\s+')).join('\n'), style: zettelStil(s.schrift)), textDirection: TextDirection.ltr, textScaler: _scaler)..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    while (s.schrift > 10.5 && wort() > innen) {
      s.schrift -= 0.5;
    }
    final p = TextPainter(text: TextSpan(text: s.text, style: zettelStil(s.schrift)), textDirection: TextDirection.ltr, textScaler: _scaler)..layout(maxWidth: innen);
    s.groesse = s._textGroesse = Size(breite, math.max(46, p.height + 22));
    p.dispose();
  }

  static TextStyle zettelStil(double groesse) => MDruckSchrift.maschine.copyWith(fontSize: groesse, height: 1.24, color: const Color(0xFF2A211B), decoration: TextDecoration.none);

  /// Vom Bildschirm auf die Wand.
  Offset lokal(Offset global) => (_inhalt.currentContext!.findRenderObject()! as RenderBox).globalToLocal(global);

  /// Falsch geprüft: Alle Zettel zucken.
  @override
  void ruettle() {
    final z = math.Random(fehler * 31 + 7);
    for (final s in stuecke) {
      if (!s.fest && !ruhig) s._tempo += Offset(z.nextDouble() - 0.5, z.nextDouble() - 0.5) * 420;
    }
  }

  /// Gelöst: Eine Nadel nach der anderen wird golden.
  @override
  void feiere(VoidCallback danach) {
    void weiter() {
      if (!mounted) return;
      if (gold >= goldAnzahl) return danach();
      setState(() => gold++);
      Haptics.light();
      Klang.instanz.spiele('nadelstich');
      _nadelUhr = Timer(Duration(milliseconds: ruhig ? 10 : 130), weiter);
    }

    weiter();
  }

  bool _taste(KeyEvent e) {
    if (ende) return true;
    final k = e.logicalKey;
    if (handgriffPfeile.contains(k)) {
      if (e is KeyUpEvent) return true;
      setState(() => tastatur = true);
      wandere(k == LogicalKeyboardKey.arrowRight ? 1 : (k == LogicalKeyboardKey.arrowLeft ? -1 : 0), k == LogicalKeyboardKey.arrowDown ? 1 : (k == LogicalKeyboardKey.arrowUp ? -1 : 0));
      _zeigeMarke();
      lebe();
      return true;
    }
    if (handgriffDruck.contains(k)) {
      if (e is! KeyDownEvent) return true;
      if (!tastatur) {
        setState(() => tastatur = true);
      } else {
        tippeAn(marke);
      }
      return true;
    }
    return false;
  }

  void _zeigeMarke() {
    if (!rollt || !_rollen.hasClients || marke >= stuecke.length) return;
    final r = stuecke[marke].zielFeld, h = _rollen.position.viewportDimension;
    final z = (r.center.dy - h / 2).clamp(0.0, _rollen.position.maxScrollExtent);
    _rollen.animateTo(z, duration: const Duration(milliseconds: 180), curve: Curves.easeOut);
  }

  // Ein Zug zur Zeit, egal mit welchem Finger er begann.
  int? _amZug;
  Offset _finger = Offset.zero, _griffPunkt = Offset.zero;

  Drag? _starte(int i, Offset global) {
    if (ende || _amZug != null || !darfZiehen(i)) return null;
    _amZug = i;
    var letzte = global;
    tastatur = false;
    _finger = lokal(global);
    _griffPunkt = _finger - stuecke[i].ort;
    if (zettelWandern) {
      stuecke[i]
        ..amFinger = true
        ..hochZiel = 1;
    }
    beginneZug(i, _finger);
    lebe();
    // Am Rand rollt die Wand mit.
    _rollUhr?.cancel();
    if (rollt) {
      _rollUhr = Timer.periodic(const Duration(milliseconds: 16), (_) {
        if (!_rollen.hasClients) return;
        final h = MediaQuery.sizeOf(context).height, y = letzte.dy;
        final v = y < 150 ? (y - 150) / 12 : (y > h - 160 ? (y - h + 160) / 12 : 0.0);
        if (v == 0) return;
        _rollen.jumpTo((_rollen.offset + v).clamp(0.0, _rollen.position.maxScrollExtent));
        _folge(i, letzte);
        lebe();
      });
    }
    void los() {
      _rollUhr?.cancel();
      _amZug = null;
      if (!mounted) return;
      if (zettelWandern) {
        stuecke[i]
          ..amFinger = false
          ..hochZiel = 0;
      }
      beendeZug(i, lokal(letzte));
      merke();
      lebe();
    }

    return WandZug(
      global,
      ziehe: (g) {
        letzte = g;
        _folge(i, g);
        lebe();
      },
      los: los,
    );
  }

  void _folge(int i, Offset global) {
    _finger = lokal(global);
    // Der Zettel sitzt sofort am Finger, auch wenn zwei Meldungen in ein Bild fallen.
    if (zettelWandern) stuecke[i].ort = stuecke[i].ziel = _finger - _griffPunkt;
    zieheZug(i, _finger);
  }

  /// Fasst [kind] an: ziehen und antippen.
  Widget _griff(int i, Widget kind) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    gestures: {
      TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(TapGestureRecognizer.new, (r) {
        r.onTap = () {
          if (ende) return;
          tastatur = false;
          marke = i;
          tippeAn(i);
          lebe();
        };
      }),
      // Rollt die Wand, gehört ein Wisch dem Rollen; ziehen kann man quer oder nach kurzem Halten.
      if (rollt && querZiehen)
        HorizontalMultiDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<HorizontalMultiDragGestureRecognizer>(HorizontalMultiDragGestureRecognizer.new, (r) => r.onStart = (p) => _starte(i, p))
      else if (rollt)
        DelayedMultiDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<DelayedMultiDragGestureRecognizer>(() => DelayedMultiDragGestureRecognizer(delay: const Duration(milliseconds: 180)), (r) => r.onStart = (p) => _starte(i, p))
      else
        ImmediateMultiDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<ImmediateMultiDragGestureRecognizer>(ImmediateMultiDragGestureRecognizer.new, (r) => r.onStart = (p) => _starte(i, p)),
    },
    child: kind,
  );

  Widget _wandFlaeche() => LayoutBuilder(
    builder: (context, box) {
      final s = box.biggest, polster = MediaQuery.paddingOf(context), scaler = MediaQuery.textScalerOf(context);
      breit = s.width >= 900;
      final hatBlatt = szene.worte('text').isNotEmpty || hinweise.isNotEmpty;
      // Am PC steht die Aufgabe links, wenn Hinweise dabei sind, sonst oben.
      final daneben = breit && hinweise.isNotEmpty;
      final blattBreite = daneben ? math.min(360.0, s.width * 0.3) : math.min(s.width - 32, 700.0);
      final oben = polster.top + HandgriffRahmen.oben + math.max(0.0, scaler.scale(14) - 14) * 2.6, unten = polster.bottom + HandgriffRahmen.unten;
      if (_wand?.pixel != s) {
        _wand?.dispose();
        _wand = _Wandbild(s, grund, math.min(MediaQuery.devicePixelRatioOf(context), 2));
      }
      _scaler = scaler;
      final blattHoehe = hatBlatt ? AufgabenBlatt.hoehe(szene.worte('text'), hinweise, blattBreite, scaler, gross: breit) : 0.0;
      final flaeche = daneben ? Size(s.width - blattBreite - 24, s.height) : s;
      final ab = oben + (daneben || !hatBlatt ? 12 : blattHoehe + 20);
      final neu = _vermessen != flaeche || _oben != ab;
      _vermessen = flaeche;
      _oben = ab;
      luft = 0;
      var tief = ordne(flaeche, ab);
      final uebrig = s.height - unten - tief;
      if (uebrig > 30) {
        // Platz genug: Die Zettel rücken etwas auseinander.
        luft = math.min(breit ? 22 : 13, uebrig * 0.6 / math.max(1, stuecke.length));
        tief = ordne(flaeche, ab);
      }
      var hoehe = math.max(tief, daneben ? oben + blattHoehe : 0) + unten;
      rollt = hoehe > s.height + 1;
      _frei = 0;
      if (!rollt) {
        // Was übrig bleibt, kommt eher nach unten, wo es dunkler ist.
        final frei = (s.height - hoehe) * freiOben;
        for (final z in stuecke) {
          z.ziel += Offset(0, frei);
        }
        _frei = frei;
        _oben = ab;
        hoehe = s.height;
      }
      if (daneben) {
        for (final z in stuecke) {
          z.ziel += Offset(blattBreite + 24, 0);
        }
      }
      for (final z in stuecke) {
        if (z.weg) z.ziel = Offset(z.ort.dx, hoehe + 80);
      }
      if (_amZug case final i? when zettelWandern) stuecke[i].ziel = _finger - _griffPunkt;
      if (neu || stuecke.any((z) => z.ort == Offset.zero)) {
        for (final z in stuecke) {
          z
            ..ort = z.ziel
            .._tempo = Offset.zero;
        }
      }
      final l = L.of(context);
      final reihenfolge = [for (var i = 0; i < stuecke.length; i++) i]..sort((a, b) => stuecke[a].hoch.compareTo(stuecke[b].hoch));
      Widget zettel(int i) {
        final z = stuecke[i];
        return Positioned(
          key: ValueKey('zettel-$i'),
          left: z.ort.dx,
          top: z.ort.dy,
          width: z.groesse.width,
          height: z.groesse.height,
          child: Semantics(
            container: true,
            button: true,
            selected: marke == i && tastatur,
            label: beschreibe(i, l),
            onTap: () => tippeAn(i),
            onIncrease: () => schiebe(i, 1),
            onDecrease: () => schiebe(i, -1),
            excludeSemantics: true,
            child: _griff(
              i,
              MouseRegion(
                cursor: darfZiehen(i) ? SystemMouseCursors.grab : SystemMouseCursors.basic,
                child: WandZettel(z, links: polsterLinks, rechts: polsterRechts, gewaehlt: tastatur && marke == i),
              ),
            ),
          ),
        );
      }

      final inhalt = SizedBox(
        key: _inhalt,
        width: s.width,
        height: hoehe,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            if (hatBlatt)
              Positioned(
                left: daneben ? 24 : (s.width - blattBreite) / 2,
                top: oben,
                width: blattBreite,
                height: blattHoehe,
                child: AufgabenBlatt(szene.worte('text'), hinweise, gross: breit),
              ),
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _FadenMaler(this, hinten: true)))),
            for (final i in reihenfolge) zettel(i),
            Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _FadenMaler(this)))),
            ...zusatz(s),
          ],
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _WandMaler(_wand!)),
          if (rollt)
            // Unter Titel und Knöpfen blendet die Wand ihre Zettel aus.
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (r) => ui.Gradient.linear(
                r.topLeft,
                r.bottomLeft,
                const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                [(oben - 22) / r.height, oben / r.height, 1 - (unten - 8) / r.height, 1 - (unten - 40) / r.height],
              ),
              child: SingleChildScrollView(controller: _rollen, child: inhalt),
            )
          else
            inhalt,
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return HandgriffRahmen(
      titel: szene.text('titel'),
      auftrag: szene.text('auftrag', anleitung(l)),
      stand: standText(l),
      szene: _wandFlaeche(),
      onZurueck: onZurueck,
      onTipp: ende ? null : tipp,
      onTaste: _taste,
      tasten: HandgriffTaste.waehlen(l),
      meldung: meldung,
      fertig: bereit && !ende ? HandgriffFertig(l.handgriff_wand_pruefen, pruefe, schluessel: const Key('handgriff-pruefen')) : null,
    );
  }
}

/// Mischt immer gleich, damit ein Neustart dasselbe zeigt, und nie in die Lösung.
List<int> mischeFest(int n, String kennung) {
  final l = [for (var i = 0; i < n; i++) i]..shuffle(math.Random(kennung.codeUnits.fold(7, (a, b) => a! * 31 + b & 0xffff)));
  if (n > 1 && [for (var i = 0; i < n; i++) l[i] == i].every((x) => x)) l.add(l.removeAt(0));
  return l;
}

// --- Bilder ------------------------------------------------------------------

/// Ein Stück Papier mit Schreibmaschinentext.
class WandZettel extends StatelessWidget {
  const WandZettel(this.z, {super.key, this.links = 16, this.rechts = 14, this.gewaehlt = false});

  final WandStueck z;
  final double links, rechts;
  final bool gewaehlt;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: z.neigung * (1 - z.hoch) + z.hoch * (z.neigung >= 0 ? 0.022 : -0.022),
    child: Transform.scale(
      scale: 1 + z.hoch * 0.035,
      child: CustomPaint(
        painter: _ZettelMaler(z.samen, z.hoch, gewaehlt, z.fest),
        child: Padding(
          padding: EdgeInsets.only(left: links, right: rechts),
          child: Align(
            alignment: Alignment.centerLeft,
            child: RichText(text: TextSpan(text: z.text, style: PinnwandZustand.zettelStil(z.schrift)), textScaler: MediaQuery.textScalerOf(context)),
          ),
        ),
      ),
    ),
  );
}

class _ZettelMaler extends CustomPainter {
  const _ZettelMaler(this.samen, this.hoch, this.gewaehlt, this.fest);

  final int samen;
  final double hoch;
  final bool gewaehlt, fest;

  static const _papiere = [Color(0xFFF3EBD6), Color(0xFFF7F2E4), Color(0xFFE9DDBE), Color(0xFFEFF0E6), Color(0xFFF2E6CC)];

  @override
  void paint(Canvas c, Size g) {
    final z = MaterialZufall(samen * 131 + 5), f = _papiere[samen % 5], r = Offset.zero & g;
    // Zwei Kanten sind gerissen, die anderen geschnitten.
    final p = Path()..moveTo(0, 0);
    final riss = samen % 3;
    p.lineTo(g.width, 0);
    for (var y = 0.0; riss == 1 && y < g.height; y += 5) {
      p.lineTo(g.width - z.zwischen(0, 2.4), y);
    }
    p.lineTo(g.width, g.height);
    for (var x = g.width; riss != 2 && x > 0; x -= 6) {
      p.lineTo(x, g.height - z.zwischen(0, 2.6));
    }
    p
      ..lineTo(0, g.height)
      ..close();
    c
      ..drawPath(
        p.shift(Offset(2 + hoch * 9, 3 + hoch * 15)),
        Paint()
          ..color = Color.fromRGBO(12, 6, 2, 0.5 - hoch * 0.12)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2.4 + hoch * 9),
      )
      ..drawPath(p, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [ton(f, 0.3), f, ton(f, -0.09)], stops: const [0, 0.5, 1]).createShader(r))
      ..save()
      ..clipPath(p);
    if (samen % 5 == 1) {
      // Karteikarte: Linien und ein roter Kopfstrich.
      for (var y = 13.0; y < g.height; y += 17) {
        c.drawLine(Offset(0, y), Offset(g.width, y), Paint()..color = const Color(0x1F3C6E9A));
      }
    } else if (samen % 5 == 3) {
      for (var y = 7.0; y < g.height; y += 11) {
        c.drawLine(Offset(0, y), Offset(g.width, y), Paint()..color = const Color(0x142F5F6A));
      }
      for (var x = 7.0; x < g.width; x += 11) {
        c.drawLine(Offset(x, 0), Offset(x, g.height), Paint()..color = const Color(0x142F5F6A));
      }
    }
    for (var i = 0; i < 16; i++) {
      final o = Offset(z.zwischen(0, g.width), z.zwischen(0, g.height));
      c.drawLine(o, o + Offset(z.zwischen(-8, 8), z.zwischen(-3, 3)), Paint()..color = i.isEven ? const Color(0x18604020) : const Color(0x40FFFFFF));
    }
    // Ein alter Knick.
    final k = g.width * z.zwischen(0.3, 0.7);
    c
      ..drawLine(Offset(k, 0), Offset(k + 2, g.height), Paint()..color = const Color(0x12402810)..strokeWidth = 1.6)
      ..drawLine(Offset(k + 1.6, 0), Offset(k + 3.6, g.height), Paint()..color = const Color(0x55FFFFFF))
      ..restore();
    if (gewaehlt || fest) {
      c.drawRRect(
        RRect.fromRectAndRadius(r.inflate(gewaehlt ? 3 : 0), const Radius.circular(3)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = gewaehlt ? 2.6 : 1.4
          ..color = gewaehlt ? MRoh.akzentHell : const Color(0xAAC9A227),
      );
    }
  }

  @override
  bool shouldRepaint(_ZettelMaler alt) => alt.hoch != hoch || alt.gewaehlt != gewaehlt || alt.fest != fest || alt.samen != samen;
}

/// Kork oder Tischplatte, einmal gerastert, mit Holzleiste ringsum.
class _Wandbild {
  _Wandbild(this.pixel, String grund, double dichte) {
    const u = 6.0;
    final rec = ui.PictureRecorder(), c = Canvas(rec)..scale(dichte * u);
    final g = pixel / u;
    Untergrund(c, g, 4711, farbe: grund == 'kork' ? const Color(0xFF8E6139) : null).male(grund);
    if (grund == 'kork') {
      final s = Stift(c, 12);
      // Alte Nadellöcher und ein paar ausgebleichte Flecken, wo früher etwas hing.
      for (var i = 0; i < 5; i++) {
        c.drawRect(Rect.fromLTWH(s.z.zwischen(0, g.width), s.z.zwischen(0, g.height), s.z.zwischen(12, 26), s.z.zwischen(9, 18)), Paint()..color = const Color(0x14FFF0D0));
      }
      for (var i = 0; i < 60; i++) {
        s.kreis(Offset(s.z.zwischen(0, g.width), s.z.zwischen(0, g.height)), 0.14, const Color(0xAA2A1608));
      }
    }
    c.drawRect(
      Offset.zero & g,
      Paint()..shader = const RadialGradient(center: Alignment(-0.1, -0.15), radius: 1.05, colors: [Color(0x00000000), Color(0x22100804), Color(0xB3080402)], stops: [0.35, 0.65, 1]).createShader(Offset.zero & g),
    );
    final bild = rec.endRecording();
    _bild = bild.toImageSync((pixel.width * dichte).ceil(), (pixel.height * dichte).ceil());
    bild.dispose();
  }

  final Size pixel;
  late final ui.Image _bild;

  void dispose() => _bild.dispose();
}

class _WandMaler extends CustomPainter {
  const _WandMaler(this.wand);

  final _Wandbild wand;

  @override
  void paint(Canvas c, Size g) =>
      c.drawImageRect(wand._bild, Rect.fromLTWH(0, 0, wand._bild.width.toDouble(), wand._bild.height.toDouble()), Offset.zero & g, Paint()..filterQuality = FilterQuality.medium);

  @override
  bool shouldRepaint(_WandMaler alt) => alt.wand != wand;
}

/// Wolle mit Drall und Schatten, danach die Nadeln und was die Aufgabe darüber malt.
class _FadenMaler extends CustomPainter {
  _FadenMaler(this.z, {this.hinten = false});

  final PinnwandZustand z;
  final bool hinten;

  static Path weg(WandFaden f) {
    final l = (f.nach - f.von).distance, m = Offset.lerp(f.von, f.nach, 0.5)!;
    final durchhang = f.lose ? 8 + l * 0.05 : 5 + l * 0.035;
    return Path()
      ..moveTo(f.von.dx, f.von.dy)
      ..quadraticBezierTo(m.dx + f.schwung * 0.6, m.dy + durchhang * 2 + f.schwung, f.nach.dx, f.nach.dy);
  }

  @override
  void paint(Canvas c, Size g) {
    Paint strich(Color f, double b) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = b
      ..strokeCap = StrokeCap.round
      ..color = f;
    for (final f in hinten ? z.faedenHinten() : z.faeden()) {
      final p = weg(f);
      c
        ..drawPath(p.shift(const Offset(2, 5)), strich(const Color(0x77080402), 3.2)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2))
        ..drawPath(p, strich(ton(f.farbe, -0.4), 3.6))
        ..drawPath(p, strich(f.farbe, 2.6));
      for (final m in p.computeMetrics()) {
        for (var d = 2.0; d < m.length; d += 4.6) {
          final t = m.getTangentForOffset(d)!, n = Offset(-t.vector.dy, t.vector.dx);
          c.drawLine(t.position - n * 1.1 - t.vector * 1.2, t.position + n * 1.1 + t.vector * 1.2, strich(ton(f.farbe, 0.42).withValues(alpha: 0.65), 0.8));
        }
      }
    }
    if (hinten) return;
    for (final n in z.nadeln()) {
      maleNadel(c, n.ort, n.gold ? const Color(0xFFE5B540) : n.farbe, glanz: n.gold);
    }
    z.maleDarueber(c);
  }

  @override
  bool shouldRepaint(_FadenMaler alt) => true;
}

/// Glaskopf einer Stecknadel, [r] in Bildpunkten.
void maleNadel(Canvas c, Offset o, Color f, {double r = 6.5, bool glanz = false}) {
  final k = Rect.fromCircle(center: o, radius: r);
  c
    ..drawLine(o + const Offset(1, 2), o + Offset(r * 0.9, r * 1.7), Paint()..strokeWidth = 1.4..color = const Color(0x99100804))
    ..drawCircle(o + Offset(r * 0.5, r * 0.8), r, Paint()..color = const Color(0x88080402)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4));
  if (glanz) c.drawCircle(o, r * 2.3, Paint()..blendMode = BlendMode.plus..shader = const RadialGradient(colors: [Color(0x66FFD682), Color(0x00FFD682)]).createShader(Rect.fromCircle(center: o, radius: r * 2.3)));
  c
    ..drawCircle(o, r, Paint()..shader = RadialGradient(center: const Alignment(-0.35, -0.45), radius: 0.95, colors: [ton(f, 0.55), f, ton(f, -0.45)], stops: const [0, 0.45, 1]).createShader(k))
    ..drawOval(Rect.fromCenter(center: o + Offset(-r * 0.34, -r * 0.42), width: r * 0.55, height: r * 0.36), Paint()..color = const Color(0xD9FFFFFF));
}
