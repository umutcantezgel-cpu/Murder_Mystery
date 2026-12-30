import 'package:flutter/material.dart';

import '../geraet/fernseher.dart';
import '../stil/fokus_rahmen.dart' show FokusRahmen;
import '../stil/stil.dart';

/// Der Kopf über der Spielwelt in Nachteinsatz, Beschattung und Altstadt. Er sieht aus wie der in
/// den Kapiteln: links hinaus, daneben der Zettel mit dem nächsten Ziel, rechts Lage und Knöpfe.
class Weltkopf extends StatefulWidget {
  const Weltkopf({super.key, required this.hinaus, required this.onHinaus, this.zettel, this.rechts = const []});

  /// Was der Pfeil tut, für Vorlesen und Schwebehilfe.
  final String hinaus;
  final VoidCallback? onHinaus;
  final Widget? zettel;
  final List<Widget> rechts;

  /// Am PC stehen auch Kamera, Ducken und Notizbuch oben, mit Wort und Taste. Auf dem Handy
  /// bleiben sie rund unter dem Daumen.
  static bool amPc(BuildContext context) => Eingabe.ohneFinger && MRahmen.doppelseite(context);

  /// So viel Bild deckt der Kopf ab.
  static double hoehe(BuildContext context) => MRahmen.doppelseite(context) ? 88 : 64;

  static _WeltkopfState? _jetzt;

  /// Mit der Fernbedienung gibt es für Kamera, Ducken und Notizbuch keine Tasten. OK gehalten führt darum zu den Knöpfen im
  /// Kopf, Zurück oder ein Druck darauf wieder in die Szene.
  static bool zuDenKnoepfen() => _jetzt?._hin() ?? false;

  @override
  State<Weltkopf> createState() => _WeltkopfState();
}

class _WeltkopfState extends State<Weltkopf> {
  final _reihe = FocusNode(debugLabel: 'Weltkopf', canRequestFocus: false, skipTraversal: true);
  FocusNode? _szene;

  @override
  void initState() {
    super.initState();
    Weltkopf._jetzt = this;
    MFokus.beiZurueck(_reihe, _her);
  }

  @override
  void dispose() {
    if (identical(Weltkopf._jetzt, this)) Weltkopf._jetzt = null;
    _reihe.dispose();
    super.dispose();
  }

  bool _hin() {
    final ziel = MFokus.hauptknopf(_reihe, szene: false);
    if (ziel == null || _reihe.hasFocus) return false;
    _szene = FocusManager.instance.primaryFocus;
    FokusRahmen.waehle(ziel);
    return true;
  }

  bool _her() {
    if (_szene?.context == null) return false;
    FokusRahmen.waehle(_szene);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    final Weltkopf(:hinaus, :onHinaus, :zettel, :rechts) = widget;
    // Neben den Knöpfen gehört jeder Klick der Welt: Der dunkle Streifen fängt nichts ab, und die
    // Zeile ist nur so hoch wie ihr Inhalt.
    return Align(
      alignment: Alignment.topCenter,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [f.grund.withValues(alpha: 0.72), f.grund.withValues(alpha: 0)])),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(breit ? 28 : MMass.s8, breit ? MMass.s20 : MMass.s8, breit ? 28 : MMass.s8, MMass.s24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KopfKnopf(icon: Icons.arrow_back_rounded, text: hinaus, onTap: onHinaus),
                  const SizedBox(width: MMass.s8),
                  Expanded(child: Align(alignment: Alignment.topLeft, heightFactor: 1, child: zettel ?? const SizedBox.shrink())),
                  Focus(
                    focusNode: _reihe,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [for (final w in rechts) Padding(padding: const EdgeInsets.only(left: MMass.s8), child: w)],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Schräger Knopf im Kopf; mit [taste] stehen Wort und Taste daneben. Die Tasten nimmt er nie an
/// sich, die gehören dem Laufen. Nur mit der Fernbedienung geht man zu ihm hin ([Weltkopf.zuDenKnoepfen]).
class KopfKnopf extends StatelessWidget {
  const KopfKnopf({super.key, this.icon, this.bild, required this.text, this.kurz, required this.onTap, this.zahl, this.an = false, this.taste, this.pad});
  final IconData? icon;
  final Widget? bild;
  final String text;

  /// Das Wort auf dem Knopf, wenn [text] dafür zu lang ist.
  final String? kurz;
  final VoidCallback? onTap;
  final int? zahl;
  final bool an;
  final String? taste, pad;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), s = MSchrift.von(context);
    final vorn = an ? f.akzentAuf : f.papier;
    final zeichen = bild ?? Icon(icon, color: vorn, size: taste == null ? 26 : 24);
    void druecke() {
      if (Eingabe.fernbedienung.value) context.findAncestorStateOfType<_WeltkopfState>()?._her();
      onTap!();
    }

    return ExcludeFocus(
      excluding: !Fernseher.ist || pad == null,
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
        child: Tooltip(
          // Steht das ganze Wort schon auf dem Knopf, braucht es kein Schildchen darunter.
          message: taste != null && kurz == null ? '' : text,
          child: Semantics(
            button: true,
            label: text,
            enabled: onTap != null,
            toggled: an ? true : null,
            excludeSemantics: true,
            onTap: onTap,
            child: Material(
              color: an ? f.akzent : f.grund.withValues(alpha: 0.78),
              shape: MSchraege(schraege: 10, side: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap == null ? null : druecke,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
                  child: taste == null
                      ? Center(widthFactor: 1, heightFactor: 1, child: zeichen)
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(14, 0, 22, 0),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              zeichen,
                              const SizedBox(width: 10),
                              Text(kurz ?? text, style: s.marke.copyWith(color: vorn, fontSize: 18)),
                              if (zahl case final z?) ...[
                                const SizedBox(width: 8),
                                DecoratedBox(
                                  decoration: ShapeDecoration(color: f.akzent, shape: const StadiumBorder()),
                                  child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1), child: Text('$z', style: s.marke.copyWith(color: f.akzentAuf, fontSize: 16))),
                                ),
                              ],
                              const SizedBox(width: 10),
                              MTaste(taste!, pad: pad, hell: true),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Der Zettel mit dem nächsten Ziel, von Hand geschrieben wie in den Kapiteln. [dazu] steht
/// kleiner darunter.
class KopfZettel extends StatelessWidget {
  const KopfZettel(this.zeilen, {super.key, this.dazu, this.onTap});
  final List<String> zeilen;
  final String? dazu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (zeilen.isEmpty) return const SizedBox.shrink();
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context), mehrere = zeilen.length > 1;
    final groesse = (breit ? 25.0 : 20.0) * (mehrere ? 0.88 : 1) * (MKlareSchrift.an ? 0.72 : 1);
    final hand = MDruckSchrift.hand.copyWith(fontSize: groesse, height: 1.05);
    return Semantics(
      liveRegion: true,
      button: onTap != null,
      child: ExcludeFocus(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: DecoratedBox(
            decoration: BoxDecoration(color: MDruck.karteikarte, boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 10, offset: const Offset(1, 5))]),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                child: IntrinsicHeight(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ColoredBox(color: f.signal, child: const SizedBox(width: 6)),
                      Flexible(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 52),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(12, 5, breit ? 20 : 14, 7),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final z in zeilen.take(3)) Text(mehrere ? '– $z' : z, style: hand, maxLines: mehrere ? 2 : 3, overflow: TextOverflow.ellipsis),
                                if (dazu case final d?) Text(d, style: hand.copyWith(fontSize: groesse * 0.8, color: MDruck.rot)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wie es gerade steht: ein Zeichen, um das sich ein Ring füllt, daneben Worte und Zahlen.
class KopfSchild extends StatelessWidget {
  const KopfSchild({super.key, required this.icon, required this.farbe, required this.text, this.ring, this.ringFarbe, this.warnt = false, this.zeigeText = true, this.zahlen});
  final IconData icon;
  final Color farbe;

  /// Zum Vorlesen, und am PC auch zu sehen.
  final String text;

  /// 0 bis 1; ohne bleibt das Zeichen allein.
  final double? ring;
  final Color? ringFarbe;
  final bool warnt, zeigeText;
  final Widget? zahlen;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context), breit = MRahmen.doppelseite(context);
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: f.grund.withValues(alpha: 0.78),
          shape: MSchraege(schraege: 10, side: BorderSide(color: warnt ? farbe : Colors.white.withValues(alpha: 0.2), width: warnt ? 2 : 1)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
          child: Padding(
            padding: EdgeInsets.fromLTRB(breit ? 14 : 10, 4, breit ? 22 : 14, 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 36,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (ring case final r?) SizedBox.square(dimension: 34, child: CircularProgressIndicator(value: r, strokeWidth: 3.5, color: ringFarbe ?? farbe, backgroundColor: f.linie)),
                      Icon(icon, size: ring == null ? 26 : 20, color: farbe),
                    ],
                  ),
                ),
                if (breit && zeigeText) ...[
                  const SizedBox(width: 10),
                  Text(text, style: MSchrift.von(context).marke.copyWith(color: warnt ? farbe : f.papier, fontSize: 18)),
                ],
                if (zahlen case final z?) ...[SizedBox(width: breit ? 16 : 8), z],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
