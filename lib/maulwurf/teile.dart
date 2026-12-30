import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/karte.dart' show Kartentext;
import '../alibi/zeichen.dart' show stiftfarben;
import '../klang/klang.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'nachtbild.dart';
import 'tisch.dart';

/// „Anna, Ben und Carla“
String aufzaehlung(L l, List<String> namen) => switch (namen) { [] => '', [final n] => n, _ => '${namen.take(namen.length - 1).join(', ')} ${l.pass_und} ${namen.last}' };

String rollenname(L l, Rolle r) => switch (r) {
  Rolle.laterne => l.maul_r_laterne,
  Rolle.quelle => l.maul_r_quelle,
  Rolle.zwilling => l.maul_r_zwilling,
  Rolle.tollpatsch => l.maul_r_tollpatsch,
  Rolle.maulwurf => l.maul_r_maulwurf,
  Rolle.schatten => l.maul_r_schatten,
  Rolle.einzelgaenger => l.maul_r_einzelgaenger,
};

String rollentext(L l, Rolle r) => switch (r) {
  Rolle.laterne => l.maul_o_laterne,
  Rolle.quelle => l.maul_o_quelle,
  Rolle.zwilling => l.maul_o_zwilling,
  Rolle.tollpatsch => l.maul_o_tollpatsch,
  Rolle.maulwurf => l.maul_o_maulwurf,
  Rolle.schatten => l.maul_o_schatten,
  Rolle.einzelgaenger => l.maul_o_einzelgaenger,
};

IconData rollenzeichen(Rolle r) => switch (r) {
  Rolle.laterne => Icons.lightbulb_rounded,
  Rolle.quelle => Icons.visibility_rounded,
  Rolle.zwilling => Icons.people_alt_rounded,
  Rolle.tollpatsch => Icons.personal_injury_rounded,
  Rolle.maulwurf => Icons.hardware_rounded,
  Rolle.schatten => Icons.nightlight_round,
  Rolle.einzelgaenger => Icons.person_rounded,
};

/// Die Karte, auf der steht, wer [i] ist und was diese Person weiß.
Kartentext rollenkarte(L l, Maulwurftisch t, int i) {
  final r = t.rollen[i], zahl = t.kennt(i).length, namen = aufzaehlung(l, [for (final j in t.kennt(i)) t.leute[j].name]), allein = t.rollen.contains(Rolle.einzelgaenger);
  return Kartentext(
    zeichen: rollenzeichen(r),
    farbe: r.graebt ? const Color(0xFF7A3524) : const Color(0xFF47561F),
    marke: r.graebt ? l.maul_seite_maulwurf : l.maul_seite_laterne,
    titel: rollenname(l, r),
    bild: (g) => r.graebt ? Maulwurfkopf(groesse: g) : Laternenkopf(groesse: g),
    text: switch (r) {
      Rolle.laterne => l.maul_k_laterne,
      Rolle.quelle => l.maul_k_quelle(namen),
      Rolle.zwilling => l.maul_k_zwilling(namen),
      Rolle.tollpatsch => l.maul_k_tollpatsch,
      Rolle.maulwurf => namen.isEmpty ? l.maul_k_maulwurf_allein : l.maul_k_maulwurf(zahl, namen),
      Rolle.schatten => namen.isEmpty ? l.maul_k_maulwurf_allein : l.maul_k_schatten(zahl, namen),
      Rolle.einzelgaenger => l.maul_k_einzelgaenger,
    },
    fuss: switch (r) {
      Rolle.quelle => t.rollen.contains(Rolle.schatten) ? l.maul_k_schatten_da : l.maul_k_quelle_fuss,
      Rolle.maulwurf || Rolle.schatten when allein => l.maul_k_noch_einer,
      _ => null,
    },
  );
}

/// Was der Fund aus [n] sagt.
String fundtext(L l, Maulwurftisch t, Nacht n, Fund art) {
  final namen = aufzaehlung(l, [for (final i in n.gezeigt) t.leute[i].name]), m = t.graebtDarunter(n);
  return switch (art) {
    Fund.zettel => switch (m) { 0 => l.maul_zettel_0(namen), 1 => l.maul_zettel_1(namen), 2 => l.maul_zettel_2(namen), _ => l.maul_zettel_3(namen) },
    Fund.foto => m == 1 ? l.maul_foto_anders(namen) : l.maul_foto_gleich(namen),
    Fund.kartei => m == 0 ? l.maul_kartei_gut(namen) : l.maul_kartei_boese(namen),
  };
}

String fundname(L l, Fund f) => switch (f) { Fund.zettel => l.maul_zettel, Fund.foto => l.maul_foto, Fund.kartei => l.maul_kartei };
IconData fundzeichen(Fund f) => switch (f) { Fund.zettel => Icons.sticky_note_2_rounded, Fund.foto => Icons.photo_camera_rounded, Fund.kartei => Icons.badge_rounded };

/// Die fünf Aufträge der Nacht: Was glückt, zündet eine Laterne an, was schiefgeht, ist ein Hügel im Parkett.
class Laternenreihe extends StatelessWidget {
  const Laternenreihe(this.tisch, {super.key});
  final Maulwurftisch tisch;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), t = tisch, breit = MRahmen.doppelseite(context), h = breit ? 132.0 : 84.0, zahl = MRohSchrift.titel.copyWith(fontSize: breit ? 24 : 18, height: 1);
    return AlsBild(
      child: Row(
        children: [
          for (var n = 0; n < Maulwurftisch.naechte; n++)
            Expanded(
              child: Builder(
                builder: (context) {
                  final war = n < t.nachtbuch.length ? t.nachtbuch[n].geglueckt : null, jetzt = n == t.nacht && t.laeuft, wieviele = Maulwurftisch.besetzung(t.leute.length, n);
                  return Semantics(
                    label: switch (war) { true => l.maul_laterne_an(n + 1), false => l.maul_laterne_aus(n + 1), null => l.maul_laterne_offen(n + 1, wieviele) },
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        SizedBox(height: h, width: double.infinity, child: CustomPaint(painter: Stelle(war, jetzt: jetzt))),
                        const SizedBox(height: 3),
                        SizedBox(
                          height: breit ? 28 : 22,
                          child: FittedBox(
                            child: Row(
                              children: [
                                Icon(Icons.person_rounded, size: breit ? 22 : 17, color: jetzt ? f.akzent : f.papier.withValues(alpha: war == null ? 0.7 : 0.4)),
                                Text('$wieviele', style: zahl.copyWith(color: jetzt ? f.akzent : f.papier.withValues(alpha: war == null ? 0.85 : 0.45))),
                                if (Maulwurftisch.noetig(t.leute.length, n) > 1) Padding(padding: const EdgeInsets.only(left: 4), child: Icon(Icons.exposure_plus_1_rounded, size: breit ? 20 : 16, color: f.papier.withValues(alpha: 0.6))),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Eine Stelle im Parkett: die Laterne für einen geglückten Auftrag oder der Hügel für einen verpatzten.
class Stelle extends CustomPainter {
  const Stelle(this.war, {this.jetzt = false});
  final bool? war;
  final bool jetzt;

  @override
  void paint(Canvas c, Size s) {
    final boden = s.height * 0.95, m = s.width / 2;
    c.drawRect(Rect.fromLTRB(0, boden, s.width, boden + 2), Paint()..color = const Color(0xFF6B4A2A));
    c
      ..save()
      ..clipRect(Rect.fromLTRB(-20, -10, s.width + 20, boden + 2));
    malLaterne(c, Offset(war == false ? m - s.height * 0.2 : m, boden), s.height * 0.98, an: war == true, weit: 0.42, eisen: Color(jetzt ? 0xFFB99A52 : 0xFF3E4C28));
    if (war == false) malHuegel(c, Offset(m + s.height * 0.16, boden + 1), s.height * 0.82, schaut: true);
    c.restore();
    if (jetzt) {
      final p = Path()..addPolygon([Offset(m - 6, -2), Offset(m + 6, -2), Offset(m, 5)], true);
      c.drawPath(p, Paint()..color = const Color(0xFFFFCB62));
    }
  }

  @override
  bool shouldRepaint(Stelle alt) => alt.war != war || alt.jetzt != jetzt;
}

/// Notburga Zapf in der Nachtzentrale: silberner Dutt, Strickjacke, der Hörer am Ohr.
const zapf = LookDef(skin: '#ebc3a2', hair: '#d7d2cb', coat: '#8a4b32', hat: 'bun', gender: 'w', feature: 'Brille, Lachfalten', clothing: 'Rostrote Strickjacke');

/// Was die Zentrale durchs Telefon sagt.
class Zentralenwort extends StatelessWidget {
  const Zentralenwort(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), breit = MRahmen.doppelseite(context), g = breit ? 84.0 : 60.0;
    return Semantics(
      label: '${l.maul_zentrale}: $text',
      excludeSemantics: true,
      child: Row(
        children: [
          SizedBox(
            width: g,
            height: g,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Kopf((look: zapf, name: ''), const Color(0xFFC98A34), groesse: g, name: false),
                Positioned(
                  right: -4,
                  bottom: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: Color(0xFFC98A34), shape: BoxShape.circle),
                    child: Icon(Icons.phone_in_talk_rounded, size: g * 0.28, color: const Color(0xFF1C1206)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CustomPaint(
              painter: const _Blase(),
              child: Padding(
                padding: EdgeInsets.fromLTRB(breit ? 26 : 20, breit ? 12 : 8, 12, breit ? 13 : 9),
                child: Text(text, style: MDruckSchrift.text.copyWith(fontSize: breit ? 18.5 : 15.5, height: 1.25, fontStyle: FontStyle.italic)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Blase extends CustomPainter {
  const _Blase();
  @override
  void paint(Canvas c, Size s) {
    final p = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTRB(9, 0, s.width, s.height), const Radius.circular(8)))
      ..addPolygon([Offset(10, s.height * 0.4), Offset(0, s.height * 0.62), Offset(10, s.height * 0.68)], true);
    c.drawPath(p, Paint()..color = const Color(0xFFFBF3DD));
  }

  @override
  bool shouldRepaint(_Blase alt) => false;
}

/// Alle am Tisch zum Antippen. [marke] steht auf dem Kopf von Gewählten, [klein] an den Übrigen.
class Kopfwahl extends StatelessWidget {
  const Kopfwahl({super.key, required this.leute, required this.gewaehlt, required this.marke, this.onTipp, this.darf, this.lampe, this.dazu, this.kennung = 'maul-kopf'});
  final List<Platz> leute;
  final Set<int> gewaehlt;
  final ({IconData zeichen, Color farbe}) marke;
  final ValueChanged<int>? onTipp;
  final bool Function(int i)? darf;

  /// Wer die Lampe hat.
  final int? lampe;

  /// Etwas unter dem Namen.
  final Widget? Function(int i)? dazu;
  final String kennung;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), n = leute.length;
    return LayoutBuilder(
      builder: (context, box) {
        final breit = box.maxWidth > 560, spalten = breit ? (n > 8 ? 6 : (n > 6 ? 4 : math.min(5, n))) : (n > 9 ? 4 : 3);
        final feld = (box.maxWidth - (spalten - 1) * 8) / spalten, g = math.min(feld * 0.78, breit ? 120.0 : 88.0);
        return Wrap(
          spacing: 8,
          runSpacing: breit ? 14 : 8,
          alignment: WrapAlignment.center,
          children: [
            for (final (i, p) in leute.indexed)
              SizedBox(
                width: feld,
                child: Builder(
                  builder: (context) {
                    final an = gewaehlt.contains(i), offen = onTipp != null && (darf?.call(i) ?? true);
                    final kopf = Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.topCenter,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [if (an) BoxShadow(color: marke.farbe.withValues(alpha: 0.85), blurRadius: 14, spreadRadius: 3)]),
                              child: Kopf(p, stiftfarben[i % stiftfarben.length], groesse: g, name: false),
                            ),
                            if (an)
                              Positioned(
                                right: -g * 0.04,
                                top: -g * 0.04,
                                child: Container(
                                  width: g * 0.4,
                                  height: g * 0.4,
                                  decoration: BoxDecoration(color: marke.farbe, shape: BoxShape.circle, border: Border.all(color: f.grund, width: 2)),
                                  child: Icon(marke.zeichen, size: g * 0.26, color: ThemeData.estimateBrightnessForColor(marke.farbe) == Brightness.dark ? const Color(0xFFFFF8E8) : const Color(0xFF1C1206)),
                                ),
                              ),
                            if (lampe == i)
                              Positioned(
                                left: -g * 0.08,
                                bottom: -g * 0.03,
                                child: Container(
                                  width: g * 0.4,
                                  height: g * 0.4,
                                  decoration: BoxDecoration(color: const Color(0xFF1C2410), shape: BoxShape.circle, border: Border.all(color: f.akzent, width: 2)),
                                  child: Icon(Icons.flashlight_on_rounded, size: g * 0.24, color: f.akzent),
                                ),
                              ),
                          ],
                        ),
                        SizedBox(
                          height: 24,
                          child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text(p.name, maxLines: 1, style: MSchrift.von(context).text.copyWith(fontSize: 16.5, height: 1.2, fontWeight: FontWeight.w700, color: an ? f.akzentHell : null)))),
                        ),
                        ?dazu?.call(i),
                      ],
                    );
                    if (onTipp == null) return Semantics(label: p.name, selected: an, excludeSemantics: true, child: kopf);
                    void tipp() => onTipp!(i);
                    return Opacity(
                      opacity: offen ? 1 : 0.4,
                      child: Semantics(
                        button: true,
                        enabled: offen,
                        selected: an,
                        label: p.name,
                        excludeSemantics: true,
                        onTap: offen ? tipp : null,
                        child: MTipp(key: ValueKey('$kennung-$i'), onTap: offen ? tipp : null, child: kopf),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Zwei Karten, eine davon kommt in den Umschlag. Welche links liegt, wechselt, damit niemand vom Finger etwas abliest.
class Einsatzkarten extends StatelessWidget {
  const Einsatzkarten({super.key, required this.danebenLinks, required this.wahl, required this.onWahl});
  final bool danebenLinks;

  /// `true` heißt danebengegriffen.
  final bool? wahl;
  final ValueChanged<bool> onWahl;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final b = math.min((box.maxWidth - 16) / 2, 250.0);
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final daneben in danebenLinks ? const [true, false] : const [false, true]) ...[
              if (daneben != danebenLinks) const SizedBox(width: 16),
              Semantics(
                button: true,
                selected: wahl == daneben,
                label: daneben ? l.maul_daneben : l.maul_sauber,
                excludeSemantics: true,
                onTap: () => onWahl(daneben),
                child: MTipp(
                  key: ValueKey('maul-tat-${daneben ? 1 : 0}'),
                  onTap: () => onWahl(daneben),
                  child: AnimatedSlide(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    offset: wahl == daneben ? const Offset(0, -0.04) : Offset.zero,
                    child: Einsatzkarte(daneben: daneben, breite: b, gewaehlt: wahl == daneben),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Eine Karte aus dem Umschlag.
class Einsatzkarte extends StatelessWidget {
  const Einsatzkarte({super.key, required this.daneben, required this.breite, this.gewaehlt = false, this.text = true});
  final bool daneben, gewaehlt, text;
  final double breite;

  static double hoehe(double breite, {bool text = true}) => breite * (text ? 1.42 : 1.05);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), b = breite, f = MFarben.von(context), farbe = daneben ? const Color(0xFF8E3A24) : const Color(0xFF47561F);
    return Container(
      width: b,
      height: hoehe(b, text: text),
      decoration: BoxDecoration(
        color: const Color(0xFFFBF3DD),
        borderRadius: BorderRadius.circular(b * 0.05),
        border: Border.all(color: gewaehlt ? f.akzent : const Color(0xFFCDBB8C), width: gewaehlt ? 4 : 1.5),
        boxShadow: [BoxShadow(color: gewaehlt ? f.akzent.withValues(alpha: 0.5) : const Color(0x88000000), blurRadius: gewaehlt ? 18 : 8, offset: const Offset(0, 4))],
      ),
      padding: EdgeInsets.all(b * 0.05),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(color: farbe, borderRadius: BorderRadius.circular(b * 0.03)),
              padding: EdgeInsets.all(b * 0.04),
              child: FittedBox(child: daneben ? const Maulwurfkopf(groesse: 120, huegel: true) : const Laternenkopf(groesse: 120)),
            ),
          ),
          if (text) ...[
            SizedBox(height: b * 0.04),
            MGanzeWorte(daneben ? l.maul_daneben : l.maul_sauber, stil: MRohSchrift.titel.copyWith(fontSize: b * 0.125, height: 1, color: farbe), minimum: 11, textAlign: TextAlign.center),
            SizedBox(height: b * 0.03),
            SizedBox(
              height: b * 0.24,
              child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: SizedBox(width: b * 0.86, child: Text(daneben ? l.maul_daneben_text : l.maul_sauber_text, textAlign: TextAlign.center, style: MDruckSchrift.text.copyWith(fontSize: math.max(13, b * 0.078), height: 1.2))))),
            ),
          ],
        ],
      ),
    );
  }
}

/// Die Umschläge gehen einer nach dem anderen auf. Die Patzer liegen zuunterst, damit es bis zuletzt spannend bleibt.
class Umschlagreihe extends StatefulWidget {
  const Umschlagreihe({super.key, required this.zahl, required this.patzer, required this.onOffen, this.sofort = false});
  final int zahl, patzer;
  final VoidCallback onOffen;
  final bool sofort;

  /// So lange dauert es, bis alle [zahl] auf sind.
  static Duration dauer(int zahl) => Duration(milliseconds: 1100 + (zahl - 1) * 950 + 750 + 900);

  @override
  State<Umschlagreihe> createState() => _UmschlagreiheState();
}

class _UmschlagreiheState extends State<Umschlagreihe> {
  late int _offen = widget.sofort ? widget.zahl : 0;
  Timer? _takt;

  @override
  void initState() {
    super.initState();
    if (widget.sofort) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onOffen();
      });
    } else {
      _naechster(const Duration(milliseconds: 1100));
    }
  }

  /// Zum Schluss hin wird die Pause länger.
  void _naechster(Duration warte) => _takt = Timer(warte, () {
    final daneben = _offen >= widget.zahl - widget.patzer;
    setState(() => _offen++);
    // Jede saubere Karte klingt eine Stufe höher als die davor.
    const stufen = [1.0, 1.122, 1.26, 1.498, 1.682];
    Klang.instanz
      ..spiele('maul_umschlag', varianten: 2, laut: 0.7)
      ..spiele(daneben ? 'maul_patzer' : 'maul_sauber', laut: 0.7, streuung: daneben ? 0.05 : 0, tonhoehe: daneben ? 1 : stufen[(_offen - 1).clamp(0, 4)], nach: const Duration(milliseconds: 420));
    if (_offen == widget.zahl) {
      _takt = Timer(const Duration(milliseconds: 900), widget.onOffen);
    } else {
      _naechster(Duration(milliseconds: _offen == widget.zahl - 1 ? 1700 : 950));
    }
  });

  void _alle() {
    if (_offen == widget.zahl) return;
    _takt?.cancel();
    setState(() => _offen = widget.zahl);
    widget.onOffen();
  }

  @override
  void dispose() {
    _takt?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = widget.zahl, b = math.min((box.maxWidth - (n - 1) * 8) / n, 150.0), h = Einsatzkarte.hoehe(b, text: false);
      return MTipp(
        key: const ValueKey('maul-umschlaege'),
        onTap: _alle,
        child: SizedBox(
          height: h + b * 0.3,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < n; i++)
                Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 8),
                  child: SizedBox(
                    width: b,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 420),
                          curve: Curves.easeOutBack,
                          left: b * 0.04,
                          top: i < _offen ? 0 : h * 0.42,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 120),
                            opacity: i < _offen ? 1 : 0,
                            child: AlsBild(rand: 8, child: Einsatzkarte(daneben: i >= n - widget.patzer, breite: b * 0.92, text: false)),
                          ),
                        ),
                        Positioned(left: 0, right: 0, bottom: 0, height: b * 0.62, child: CustomPaint(painter: Umschlag(offen: i < _offen))),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Ein Umschlag, verschlossen und versiegelt oder schon aufgerissen.
class Umschlag extends CustomPainter {
  const Umschlag({this.offen = false});
  final bool offen;

  @override
  void paint(Canvas c, Size s) {
    final r = RRect.fromRectAndRadius(Offset.zero & s, Radius.circular(s.width * 0.04)), falte = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = const Color(0xFF9A7B45);
    c
      ..drawRRect(r.shift(const Offset(0, 3)), Paint()..color = const Color(0x66000000))
      ..drawRRect(r, Paint()..color = const Color(0xFFE0C58C))
      ..drawPath(Path()
        ..moveTo(0, s.height)
        ..lineTo(s.width * 0.5, s.height * 0.45)
        ..lineTo(s.width, s.height), falte);
    if (offen) return;
    c
      ..drawPath(Path()..addPolygon([Offset.zero, Offset(s.width * 0.5, s.height * 0.58), Offset(s.width, 0)], true), Paint()..color = const Color(0xFFEBD5A2))
      ..drawPath(Path()
        ..moveTo(0, 0)
        ..lineTo(s.width * 0.5, s.height * 0.58)
        ..lineTo(s.width, 0), falte)
      ..drawCircle(Offset(s.width * 0.5, s.height * 0.55), s.width * 0.1, Paint()..color = const Color(0xFFA63C24));
  }

  @override
  bool shouldRepaint(Umschlag alt) => alt.offen != offen;
}

/// Welche Rollen heute im Spiel sind, jede mit einem Satz dazu.
class Rollenliste extends StatelessWidget {
  const Rollenliste({super.key, required this.leute, required this.stufe, this.kurz = false});
  final int leute, stufe;

  /// Nur Zeichen und Namen, für eine Zeile am Rand.
  final bool kurz;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), text = MSchrift.von(context).text.copyWith(fontSize: breit ? 18 : 16, height: 1.25);
    final rollen = Maulwurftisch.gibt(leute, stufe).toList()..sort((a, b) => a.index - b.index);
    Widget punkt(Rolle r, double g) => Container(
      width: g,
      height: g,
      decoration: BoxDecoration(shape: BoxShape.circle, color: r.graebt ? const Color(0xFF8E3A24) : const Color(0xFF5C6E2B)),
      child: Icon(rollenzeichen(r), size: g * 0.6, color: const Color(0xFFFFF3D2)),
    );
    if (kurz) {
      return Wrap(
        spacing: 12,
        runSpacing: 6,
        children: [
          for (final r in rollen) Row(mainAxisSize: MainAxisSize.min, children: [punkt(r, 24), const SizedBox(width: 6), Text(rollenname(l, r), style: text.copyWith(fontSize: breit ? 16 : 14.5, color: f.papier.withValues(alpha: 0.85)))]),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in rollen)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                punkt(r, 38),
                const SizedBox(width: 12),
                Expanded(child: Text.rich(TextSpan(children: [TextSpan(text: '${rollenname(l, r)}. ', style: text.copyWith(fontWeight: FontWeight.w700)), TextSpan(text: rollentext(l, r))]), style: text)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Wie verzwickt es wird.
class Stufenwahl extends StatelessWidget {
  const Stufenwahl({super.key, required this.leute, required this.stufe, required this.onStufe});
  final int leute, stufe;
  final ValueChanged<int> onStufe;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), f = MFarben.von(context), breit = MRahmen.doppelseite(context), s = MSchrift.von(context), text = s.text.copyWith(fontSize: breit ? 19 : 16.5, height: 1.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.maul_besetzung, style: s.ueberschrift.copyWith(fontSize: breit ? 28 : 23, height: 1.15)),
        const SizedBox(height: MMass.s8),
        for (final (i, (name, was)) in [(l.maul_stufe_0, l.maul_stufe_0_text), (l.maul_stufe_1, l.maul_stufe_1_text), (l.maul_stufe_2, l.maul_stufe_2_text)].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              button: true,
              selected: i == stufe,
              label: '$name. $was',
              excludeSemantics: true,
              onTap: () => onStufe(i),
              child: MTipp(
                key: ValueKey('maul-stufe-$i'),
                onTap: () => onStufe(i),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
                  decoration: BoxDecoration(color: i == stufe ? f.flaecheHoch : f.flaeche.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(MMass.r6), border: Border.all(color: i == stufe ? f.akzent : f.linieStark, width: i == stufe ? 2 : 1.2)),
                  child: Row(
                    children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: text.copyWith(fontWeight: FontWeight.w700, fontSize: text.fontSize! + 2)), Text(was, style: text)])),
                      const SizedBox(width: 10),
                      Icon(i == stufe ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, size: 26, color: i == stufe ? f.akzent : f.linieStark),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (leute >= Maulwurftisch.mindestens) Text(l.maul_graben(leute, Maulwurftisch.maulwuerfe(leute)), style: text.copyWith(color: f.akzentHell)),
      ],
    );
  }
}
