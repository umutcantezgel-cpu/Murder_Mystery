import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../abend/online/qr_bild.dart';
import '../alibi/auftritt.dart' show Kopf, Platz;
import '../ermittlung/gemeinsam/runde.dart';
import '../l10n/lookup.dart';
import '../netz/relay_einstellung.dart';
import '../stil/stil.dart';
import '../ui/als_bild.dart';
import 'leinwand.dart';

/// Der Code zum Dazukommen, groß genug für eine Kamera auf dem Sofa.
class Eintrittskarte extends StatelessWidget {
  const Eintrittskarte(this.runde, {super.key, this.ziel, this.groesse = 330});
  final Ermittlungsrunde runde;

  /// Was hier gespielt wird, steht dann schon in der Einladung.
  final String? ziel;
  final double groesse;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), link = rundenLink(runde.gruppe.code, ziel: ziel), code = runde.codeSchoen, adresse = switch (link == null ? null : Uri.tryParse(link)) { final u? when u.host.isNotEmpty => '${u.host}/#/gemeinsam', _ => null };
    final text = MDruckSchrift.text.copyWith(fontSize: groesse * 0.072, height: 1.25);
    return AlsBild(
      rand: 26,
      child: Container(
        width: groesse + 56,
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 22),
        decoration: const BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.all(Radius.circular(6)), boxShadow: [BoxShadow(color: Color(0x8C000000), blurRadius: 22, offset: Offset(0, 10))]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.saal_mitspielen, textAlign: TextAlign.center, style: MRohSchrift.titel.copyWith(fontSize: groesse * 0.125, height: 1, color: const Color(0xFF7A2859))),
            const SizedBox(height: 14),
            QrBild(daten: link ?? runde.gruppe.code, semantik: l.gemeinsam_code, groesse: groesse),
            const SizedBox(height: 12),
            Text(l.saal_kamera, textAlign: TextAlign.center, style: text),
            const SizedBox(height: 10),
            Semantics(label: runde.gruppe.code.split('').join(' '), excludeSemantics: true, child: FittedBox(child: Text(code, style: MRohSchrift.titel.copyWith(fontSize: 72, letterSpacing: 4, height: 1.05, color: MDruck.tinte)))),
            if (adresse != null) ...[const SizedBox(height: 4), FittedBox(fit: BoxFit.scaleDown, child: Text(adresse, maxLines: 1, style: text.copyWith(fontWeight: FontWeight.w700)))],
          ],
        ),
      ),
    );
  }
}

/// Wer später kommt, findet oben in der Ecke, wie es hineingeht.
class Eckcode extends StatelessWidget {
  const Eckcode(this.runde, {super.key});
  final Ermittlungsrunde runde;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), link = rundenLink(runde.gruppe.code);
    return AlsBild(
      rand: 14,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 18, 10),
        decoration: const BoxDecoration(color: MDruck.karteikarte, borderRadius: BorderRadius.all(Radius.circular(5)), boxShadow: [BoxShadow(color: Color(0x73000000), blurRadius: 10, offset: Offset(0, 5))]),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: 104, child: QrBild(daten: link ?? runde.gruppe.code, semantik: l.gemeinsam_code, groesse: 104)),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.saal_mitspielen, style: MDruckSchrift.text.copyWith(fontSize: 21, height: 1.1)),
                Text(runde.codeSchoen, style: MRohSchrift.titel.copyWith(fontSize: 38, letterSpacing: 2, height: 1.1, color: MDruck.tinte)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bevor es losgeht: links der Code, daneben, was gespielt wird, und alle, die schon da sind.
class Saalaufstellung extends StatelessWidget {
  const Saalaufstellung({super.key, required this.runde, this.ziel, this.marke, required this.titel, required this.unter, required this.leute, required this.hinweis, required this.bild});
  final Ermittlungsrunde runde;
  final String? ziel, marke;
  final String titel, unter;
  final List<(Platz, Color)> leute;

  /// Worauf alle warten: auf mehr Leute, oder dass jemand auf seinem Handy anfängt.
  final String hinweis;
  final Widget bild;

  @override
  Widget build(BuildContext context) {
    final s = Saalschrift.von(context), f = MFarben.von(context), ruhig = MediaQuery.disableAnimationsOf(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(96, 82, 96, 40),
      child: LayoutBuilder(builder: (context, saal) => Row(
        children: [
          // Am Tablet bleibt sonst neben der Karte zu wenig für die Plakate.
          FittedBox(fit: BoxFit.scaleDown, child: Eintrittskarte(runde, ziel: ziel, groesse: saal.maxWidth < 1150 ? 290 : 380)),
          SizedBox(width: saal.maxWidth < 1150 ? 44 : 64),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (marke case final m?) Text(m, style: s.marke),
                FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(titel, maxLines: 1, style: s.titel.copyWith(fontSize: 96))),
                const SizedBox(height: 6),
                Text(unter, style: s.text),
                const SizedBox(height: 18),
                Expanded(child: Center(child: bild)),
                const SizedBox(height: 18),
                SizedBox(
                  height: 190,
                  child: LayoutBuilder(
                    builder: (context, box) {
                      // Viele Leute auf einem schmalen Schirm: lieber zwei Reihen als winzige Gesichter.
                      final reihen = leute.length > 6 && box.maxWidth / leute.length < 92 ? 2 : 1, je = math.min(176.0, box.maxWidth / math.max(1, (leute.length / reihen).ceil()) - 0.1);
                      final g = math.min(reihen == 2 ? 56.0 : 140.0, je * 0.84);
                      return Wrap(
                        children: [
                          for (final (p, farbe) in leute)
                            SizedBox(
                              width: je,
                              height: 190 / reihen,
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey('da-${p.name}'),
                                tween: Tween(begin: ruhig ? 1 : 0, end: 1),
                                duration: const Duration(milliseconds: 520),
                                curve: Curves.easeOutBack,
                                builder: (_, t, kind) => Transform.scale(scale: t, child: kind),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [Kopf(p, farbe, groesse: g, name: false), const SizedBox(height: 6), Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: FittedBox(fit: BoxFit.scaleDown, child: Text(p.name, maxLines: 1, style: s.fett.copyWith(height: reihen == 2 ? 1.05 : null))))],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Text(hinweis, key: const ValueKey('saal-hinweis'), maxLines: 2, overflow: TextOverflow.ellipsis, style: s.fett.copyWith(color: f.akzentHell)),
              ],
            ),
          ),
        ],
      )),
    );
  }
}
