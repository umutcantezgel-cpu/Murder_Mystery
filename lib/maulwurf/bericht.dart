import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../alibi/auftritt.dart' show Kopf, Platz;
import '../alibi/zeichen.dart' show stiftfarben;
import '../geschichte/bildkarte.dart';
import '../l10n/lookup.dart';
import '../stil/stil.dart';
import 'nachtbild.dart';
import 'teile.dart';
import 'tisch.dart';
import 'vorrat.dart';

String urkundenname(L l, Urkunde u) => switch (u) {
  Urkunde.durchschaut => l.maul_u_durchschaut,
  Urkunde.verkannt => l.maul_u_verkannt,
  Urkunde.schaufel => l.maul_u_schaufel,
  Urkunde.unschuld => l.maul_u_unschuld,
  Urkunde.pech => l.maul_u_pech,
  Urkunde.nase => l.maul_u_nase,
  Urkunde.weste => l.maul_u_weste,
  Urkunde.vertrauen => l.maul_u_vertrauen,
};

String urkundentext(L l, Urkunde u) => switch (u) {
  Urkunde.durchschaut => l.maul_u_durchschaut_text,
  Urkunde.verkannt => l.maul_u_verkannt_text,
  Urkunde.schaufel => l.maul_u_schaufel_text,
  Urkunde.unschuld => l.maul_u_unschuld_text,
  Urkunde.pech => l.maul_u_pech_text,
  Urkunde.nase => l.maul_u_nase_text,
  Urkunde.weste => l.maul_u_weste_text,
  Urkunde.vertrauen => l.maul_u_vertrauen_text,
};

/// Warum es so ausging, in einem Satz.
String schlusssatz(L l, Maulwurftisch t) {
  String n(int i) => t.leute[i].name;
  if (t.gejagt case final g?) return g == t.quelle ? l.maul_ende_entdeckt(n(g)) : l.maul_ende_verkannt(n(g), n(t.quelle));
  if (t.verdaechtigt case final v?) return t.laterneSiegt! ? l.maul_ende_erwischt : l.maul_ende_daneben(aufzaehlung(l, [for (final i in v) n(i)]));
  return l.maul_ende_geschwiegen;
}

/// Wer jemand war: alle Gesichter, darunter die Rolle in der Farbe ihrer Seite. Sie decken sich nacheinander auf.
class Enthuellung extends StatefulWidget {
  const Enthuellung({super.key, required this.tisch, required this.leute});
  final Maulwurftisch tisch;
  final List<Platz> leute;

  @override
  State<Enthuellung> createState() => _EnthuellungState();
}

class _EnthuellungState extends State<Enthuellung> with SingleTickerProviderStateMixin {
  late final _ablauf = AnimationController(vsync: this, duration: Duration(milliseconds: 260 * widget.leute.length + 300));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ablauf.value = 1;
    } else if (!_ablauf.isAnimating && _ablauf.value == 0) {
      _ablauf.forward();
    }
  }

  @override
  void dispose() {
    _ablauf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = widget.tisch, breit = MRahmen.doppelseite(context);
    // Erst die Laterne, die Maulwürfe zuletzt.
    final reihe = [for (var i = 0; i < t.leute.length; i++) i]..sort((a, b) => t.rollen[a].index != t.rollen[b].index ? t.rollen[a].index - t.rollen[b].index : a - b);
    return AnimatedBuilder(
      animation: _ablauf,
      builder: (context, _) {
        final offen = _ablauf.value * (reihe.length + 1), da = {for (final (k, i) in reihe.indexed) if (offen >= k + 1) i};
        return Kopfwahl(
          leute: widget.leute,
          gewaehlt: {for (final i in da) if (t.rollen[i].graebt) i},
          marke: (zeichen: Icons.hardware_rounded, farbe: const Color(0xFFB5472C)),
          dazu: (i) => AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: da.contains(i) ? 1 : 0,
            child: Container(
              constraints: const BoxConstraints(minHeight: 22),
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
              decoration: BoxDecoration(color: t.rollen[i].graebt ? const Color(0xFF8E3A24) : const Color(0xFF55682A), borderRadius: BorderRadius.circular(4)),
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(rollenname(l, t.rollen[i]), style: MRohSchrift.marke.copyWith(fontSize: breit ? 15 : 13, height: 1.3, letterSpacing: 0.2, color: const Color(0xFFFFF3D2)))),
            ),
          ),
        );
      },
    );
  }
}

/// Alle Nächte noch einmal, diesmal mit der Wahrheit: wer danebengriff und was wirklich auf den Funden stand.
class Wahrheitsblatt extends StatelessWidget {
  const Wahrheitsblatt({super.key, required this.tisch, required this.vorrat});
  final Maulwurftisch tisch;
  final Maulwurfvorrat vorrat;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = tisch, breit = MRahmen.doppelseite(context), text = MDruckSchrift.text.copyWith(fontSize: breit ? 17 : 15.5, height: 1.28);
    String namen(Iterable<int> wer) => aufzaehlung(l, [for (final i in wer) t.leute[i].name]);
    final naechte = t.nachtbuch.where((n) => n.geglueckt != null).toList();
    return Container(
      padding: EdgeInsets.fromLTRB(breit ? 26 : 16, 14, breit ? 26 : 16, 10),
      decoration: BoxDecoration(color: const Color(0xFFFBF3DD), borderRadius: BorderRadius.circular(4), boxShadow: const [BoxShadow(color: Color(0x88000000), blurRadius: 10, offset: Offset(0, 5))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.maul_wahrheit, style: MRohSchrift.titel.copyWith(fontSize: breit ? 30 : 25, height: 1.1, color: MDruck.tinte)),
          const SizedBox(height: 10),
          for (final (nr, n) in naechte.indexed) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: breit ? 132 : 92,
                  height: breit ? 94 : 66,
                  child: Nachtbild(haus: vorrat.orte[n.ort].haus, zeichen: vorrat.orte[n.ort].zeichen, hell: n.geglueckt, saat: nr),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${nr + 1}. ${vorrat.orte[n.ort].name}', style: text.copyWith(fontWeight: FontWeight.w700, fontSize: text.fontSize! + 1.5)),
                      Text('${l.maul_b_team(namen(n.team))}.', style: text),
                      if (n.patzer > 0) Text('${l.maul_b_patzer(namen([for (final e in n.taten.entries) if (e.value) e.key]))}.', style: text.copyWith(color: const Color(0xFF9A2F1A), fontWeight: FontWeight.w700)),
                      if (n.vorschlaege.length > 1) Text(l.maul_b_vorher(n.vorschlaege.length - 1), style: text),
                      if (n.leser case final wer? when n.gezeigt.isNotEmpty) Text('${l.maul_b_fund(t.leute[wer].name)} ${fundtext(l, t, n, Maulwurftisch.fundIn(nr)!)}', style: text.copyWith(fontStyle: FontStyle.italic)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

/// Der Nachtbericht zum Verschicken, so groß wie verschickt.
class Nachtbericht extends StatelessWidget {
  const Nachtbericht({super.key, required this.tisch, required this.leute});
  final Maulwurftisch tisch;
  final List<Platz> leute;

  /// Vier zu fünf, dreifach aufgenommen ergibt 1080 mal 1350 Punkte.
  static const groesse = Size(360, 450);
  static const schaerfe = 3.0;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = tisch, gut = t.laterneSiegt!, urkunden = t.urkunden.take(2).toList(), n = leute.length, spalten = n > 8 ? 6 : (n > 6 ? 4 : math.min(5, n)), g = math.min(312 / spalten - 10, n > 8 ? 42.0 : 50.0);
    final reihe = [for (var i = 0; i < n; i++) i]..sort((a, b) => t.rollen[b].graebt == t.rollen[a].graebt ? a - b : (t.rollen[a].graebt ? -1 : 1));
    return MediaQuery.withNoTextScaling(
      child: SizedBox.fromSize(
        size: groesse,
        child: CustomPaint(
          painter: _Nachtblatt(gut),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
            child: Column(
              children: [
                Text(l.maul_bericht.toUpperCase(), style: MRohSchrift.marke.copyWith(fontSize: 13, letterSpacing: 3, height: 1.1, color: const Color(0xFFFFE9B0))),
                const SizedBox(height: 3),
                SizedBox(height: 38, child: FittedBox(fit: BoxFit.scaleDown, child: Text(gut ? l.maul_gerettet : l.maul_untergraben, style: MRohSchrift.titel.copyWith(fontSize: 34, height: 1.05, color: const Color(0xFFFFF6DE))))),
                const SizedBox(height: 4),
                SizedBox(
                  height: 92,
                  child: Row(
                    children: [
                      for (var i = 0; i < Maulwurftisch.naechte; i++)
                        Expanded(child: SizedBox(height: 92, child: CustomPaint(painter: _Kleinstelle(i < t.nachtbuch.length ? t.nachtbuch[i].geglueckt : null)))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 34,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 316), child: Text(schlusssatz(l, t), textAlign: TextAlign.center, style: MRohSchrift.fliesstext.copyWith(fontSize: 14, height: 1.2, color: const Color(0xFFFFF3D2)))),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 316,
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 6,
                          runSpacing: 5,
                          children: [
                            for (final i in reihe)
                              SizedBox(
                                width: 312 / spalten - 6,
                                child: Column(
                                  children: [
                                    Kopf(leute[i], stiftfarben[i % stiftfarben.length], groesse: g, name: false),
                                    SizedBox(height: 15, child: FittedBox(fit: BoxFit.scaleDown, child: Text(leute[i].name, style: MRohSchrift.fliesstext.copyWith(fontSize: 12.5, height: 1.15, fontWeight: FontWeight.w700, color: const Color(0xFFFFF6DE))))),
                                    Container(
                                      height: 14,
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      decoration: BoxDecoration(color: t.rollen[i].graebt ? const Color(0xFFA8432A) : const Color(0xFF5E7230), borderRadius: BorderRadius.circular(3)),
                                      child: FittedBox(fit: BoxFit.scaleDown, child: Text(rollenname(l, t.rollen[i]), style: MRohSchrift.marke.copyWith(fontSize: 10, height: 1.2, letterSpacing: 0.2, color: const Color(0xFFFFF3D2)))),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                for (final u in urkunden)
                  SizedBox(
                    height: 18,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text.rich(
                        TextSpan(children: [TextSpan(text: '${urkundenname(l, u.art)}: ', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFFFCB62))), TextSpan(text: '${leute[u.wer].name} ${urkundentext(l, u.art)}')]),
                        style: MRohSchrift.fliesstext.copyWith(fontSize: 12.5, height: 1.2, color: const Color(0xFFFFF3D2)),
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                Text(l.maul_titel, style: MRohSchrift.marke.copyWith(fontSize: 11, letterSpacing: 1.5, color: const Color(0xAAFFE9B0))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Nachtblatt extends CustomPainter {
  const _Nachtblatt(this.gut);
  final bool gut;

  @override
  void paint(Canvas c, Size s) {
    final r = Offset.zero & s;
    c
      ..drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: gut ? const [Color(0xFF2B3A1B), Color(0xFF46561F), Color(0xFF1A220D)] : const [Color(0xFF231A12), Color(0xFF4A2A1A), Color(0xFF160D08)], stops: const [0, 0.4, 1]).createShader(r))
      ..drawRect(r.deflate(8), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = const Color(0x88FFCB62));
  }

  @override
  bool shouldRepaint(_Nachtblatt alt) => alt.gut != gut;
}

class _Kleinstelle extends CustomPainter {
  const _Kleinstelle(this.war);
  final bool? war;

  @override
  void paint(Canvas c, Size s) {
    final boden = s.height * 0.94, m = s.width / 2;
    c
      ..drawRect(Rect.fromLTRB(0, boden, s.width, boden + 1.6), Paint()..color = const Color(0xFF9A7B45))
      ..save()
      ..clipRect(Rect.fromLTRB(-14, -10, s.width + 14, boden + 1));
    malLaterne(c, Offset(war == false ? m - s.height * 0.14 : m, boden), s.height * 0.95, an: war == true, weit: 0.36, eisen: const Color(0xFF12170B));
    if (war == false) malHuegel(c, Offset(m + s.height * 0.1, boden + 1), s.height * 0.7, schaut: true);
    c.restore();
  }

  @override
  bool shouldRepaint(_Kleinstelle alt) => alt.war != war;
}

Future<void> zeigeNachtbericht(BuildContext context, {required Maulwurftisch tisch, required List<Platz> leute}) {
  final l = L.of(context);
  return zeigeBildkarte(
    context,
    karte: Nachtbericht(tisch: tisch, leute: leute),
    groesse: Nachtbericht.groesse,
    schaerfe: Nachtbericht.schaerfe,
    beschreibung: '${l.maul_bericht}: ${tisch.laterneSiegt! ? l.maul_gerettet : l.maul_untergraben}. ${schlusssatz(l, tisch)}',
    knopf: l.maul_teilen,
    datei: 'maulwurf.png',
  );
}
