import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../stil/mappe/abend1_bausteine.dart' show MUmschlag;
import '../stil/mappe/abend2_bausteine.dart' show MGanzwortText;
import '../stil/stil.dart';

/// Ein Umschlag für eine Person am Tisch.
class Tischumschlag {
  const Tischumschlag({
    required this.rolle,
    required this.name,
    required this.look,
    required this.zu,
    required this.zustand,
    this.farbe,
    this.dran = false,
    this.vermerk,
  });

  final String rolle;
  final String name;
  final LookDef look;
  final Color? farbe;

  /// Zu und versiegelt, sonst steckt das Foto der Person darin.
  final bool zu;

  /// Diese Person ist als Nächste dran; ihr Umschlag liegt heller da.
  final bool dran;

  /// Was der Umschlag bedeutet, für den Bildschirmleser.
  final String zustand;

  /// Derselbe Zustand sichtbar unter dem Namen, wenn das Bild allein nicht reicht.
  final String? vermerk;
}

/// Umschläge nebeneinander auf dem Tisch, für breite Seiten am PC. Ihnen sieht
/// man nur an, wer fertig ist, nie was darin steckt.
class Tischumschlaege extends StatelessWidget {
  const Tischumschlaege({super.key, required this.umschlaege, required this.siegel});

  final List<Tischumschlag> umschlaege;

  /// Kürzel der Akte im Siegel.
  final String siegel;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          const abstand = 22.0;
          final n = umschlaege.length;
          final platz = ((box.maxWidth + abstand) / (150 + abstand)).floor().clamp(2, 6);
          // Zwei gleich volle Reihen sehen ruhiger aus als eine volle und ein Rest.
          final spalten = n <= platz ? math.max(n, 4) : math.min(platz, (n / (n / platz).ceil()).ceil());
          final breite = math.min(210.0, (box.maxWidth - abstand * (spalten - 1)) / spalten);
          return Wrap(
            alignment: WrapAlignment.center,
            spacing: abstand,
            runSpacing: 20,
            children: [
              for (final (i, u) in umschlaege.indexed)
                SizedBox(key: ValueKey(u.rolle), width: breite, child: _Umschlag(umschlag: u, siegel: siegel, nr: i)),
            ],
          );
        },
      );
}

class _Umschlag extends StatelessWidget {
  const _Umschlag({required this.umschlag, required this.siegel, required this.nr});

  final Tischumschlag umschlag;
  final String siegel;
  final int nr;

  static const _hoehe = 186.0;

  @override
  Widget build(BuildContext context) {
    final u = umschlag;
    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MGanzwortText(u.name, style: MPapierSchrift.hand.copyWith(fontSize: 21), textAlign: TextAlign.center),
        if (u.vermerk case final v?)
          Text(v, style: MPapierSchrift.maschine.copyWith(fontSize: 12, color: MRoh.tinteLeise), textAlign: TextAlign.center),
      ],
    );
    return Semantics(
      container: true,
      label: '${u.name}, ${u.zustand}',
      excludeSemantics: true,
      child: Transform.rotate(
        angle: const [-0.02, 0.014, -0.008, 0.022, 0.006][nr % 5],
        child: AnimatedSwitcher(
          duration: MBewegung.normal(context),
          child: SizedBox(
            key: ValueKey(u.zu),
            width: double.infinity,
            // Mit großer Schrift wächst der Umschlag mit.
            height: _hoehe + MediaQuery.textScalerOf(context).scale(40) - 40,
            child: u.zu ? _zu(context, name) : _offen(u, name),
          ),
        ),
      ),
    );
  }

  Widget _zu(BuildContext context, Widget name) => Align(
        alignment: Alignment.bottomCenter,
        child: MUmschlag(
          offen: false,
          siegel: siegel,
          siegelFarbe: MFarben.von(context).gefahr,
          child: SizedBox(width: double.infinity, child: name),
        ),
      );

  Widget _offen(Tischumschlag u, Widget name) => Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: MUmschlag(
              einstecken: 22,
              farbe: u.dran ? const Color(0xFFE2C48C) : const Color(0xFFCDB284),
              child: Center(child: MFotoabzug(look: u.look, groesse: 96, neigung: nr.isEven ? -0.05 : 0.04, akzent: u.farbe)),
            ),
          ),
          Positioned(left: 14, right: 14, bottom: u.vermerk == null ? 14 : 7, child: MFlaeche.papier(child: name)),
        ],
      );
}
