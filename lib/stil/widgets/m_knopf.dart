import 'package:flutter/material.dart';

import '../../klang/klang.dart';
import '../eingabe.dart';
import '../kino.dart';
import '../tokens.dart';
import 'm_ganze_worte.dart';
import 'm_haupttaste.dart';
import 'm_rahmen.dart' show MRahmen, RahmenKnopf;
import 'm_taste.dart';

/// Art eines Knopfs:
/// - [haupt]: Fläche im Signalton der Akte, rechts schräg angeschnitten.
/// - [zweit]: dieselbe Form als Umriss.
/// - [leise]: nur Schrift, unterstrichen.
/// - [gefahr]: dunkelrote Fläche.
enum MKnopfArt { haupt, zweit, leise, gefahr }

/// Knopf des Spiels, mindestens 48 × 48 Pixel. Ohne [onPressed] ist er gesperrt.
/// Das Material meldet ihn dem Bildschirmleser als Knopf mit seinem Text; mit
/// [semantik] ersetzt eine eigene Beschriftung den Text.
class MKnopf extends StatelessWidget implements RahmenKnopf {
  const MKnopf({
    super.key,
    required this.text,
    required this.onPressed,
    this.art = MKnopfArt.haupt,
    this.icon,
    this.breit = false,
    this.gross = false,
    this.semantik,
    this.ganzeWorte = false,
    this.taste,
    this.pad = 'A',
  });

  final String text;
  final VoidCallback? onPressed;
  final MKnopfArt art;
  final IconData? icon;

  /// Füllt die ganze Breite.
  final bool breit;

  /// Großer Knopf für die Hauptaktion einer Seite.
  final bool gross;

  /// Eigene Beschriftung für den Bildschirmleser (sonst [text]).
  final String? semantik;

  /// Schmal und mit großer Schrift wird die Beschriftung kleiner, statt ein
  /// Wort mitten durch zu brechen ([ganzeWorteGroesse]). Für Knöpfe mit langen
  /// Wörtern („Nachtminuten“) auf dem Handy. Passt ein Wort selbst in der
  /// kleinsten Schrift nicht neben das Symbol, entfällt das Symbol.
  final bool ganzeWorte;

  /// Taste mit derselben Wirkung. Zu sehen nur, wo jemand an einer Tastatur sitzt und Platz ist.
  final String? taste;

  /// Der Knopf am Controller dazu.
  final String pad;

  @override
  bool get hauptaktion => art == MKnopfArt.haupt || art == MKnopfArt.gefahr;

  @override
  bool get gesperrt => onPressed == null;

  /// Kleinste Schrift der Beschriftung mit [ganzeWorte] (vor der Skalierung des Geräts).
  static const _minimum = 11.0;

  /// Waagrechtes Polster je Seite.
  static const _seite = 24.0;

  /// Symbol mit seinem Abstand zur Beschriftung.
  static const _symbol = 22.0 + MMass.s8;

  /// Schrift der Beschriftung.
  static TextStyle _schrift(MKnopfArt art, bool gross) => switch (art) {
        MKnopfArt.haupt || MKnopfArt.gefahr => MRohSchrift.knopf.copyWith(fontSize: gross ? 26 : 21),
        MKnopfArt.zweit || MKnopfArt.leise => MRohSchrift.knopf.copyWith(fontSize: gross ? 23 : 19),
      };

  /// Passt jedes Wort von [text] auf einen Knopf der Art [art], der höchstens
  /// [breite] breit ist, ganz in eine Zeile, notfalls in der kleinsten Schrift
  /// von [ganzeWorte] und ohne Symbol? Für Knöpfe, die sonst eine kürzere
  /// Beschriftung wählen (die fertige Datei des Dateiknopfs).
  static bool passtGanz(BuildContext context, String text, double breite, {MKnopfArt art = MKnopfArt.haupt, bool gross = false}) =>
      // Im Knopf gilt allein seine Schrift, nicht die der Umgebung.
      ganzeWortePassen(context, text, _schrift(art, gross).copyWith(inherit: false), breite - 2 * _seite, minimum: _minimum);

  /// Mit Klang: Der Hauptknopf klickt, der zweite raschelt, der leise bleibt still.
  VoidCallback? get _gedrueckt {
    final aktion = onPressed;
    if (aktion == null) return null;
    return () {
      switch (art) {
        case MKnopfArt.haupt:
          Klang.instanz.spiele('knopf');
        case MKnopfArt.gefahr:
          Klang.instanz.spiele('stempel', laut: 0.6);
        case MKnopfArt.zweit:
          Klang.instanz.spiele('blatt', laut: 0.5);
        case MKnopfArt.leise:
          break;
      }
      aktion();
    };
  }

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final onPressed = _gedrueckt;
    const form = MSchraege();
    const mindest = Size(MMass.tippflaeche, MMass.tippflaeche);
    final polster = EdgeInsets.fromLTRB(_seite - 2, gross ? 17 : 13, _seite + 2, gross ? 17 : 13);
    final schrift = _schrift(art, gross);
    // Gemessen wird im Knopf: Dort gilt seine Schrift (DefaultTextStyle).
    final Widget beschriftung = ganzeWorte
        ? LayoutBuilder(
            builder: (context, box) {
              final groesse = DefaultTextStyle.of(context).style.fontSize;
              final g = ganzeWorteGroesse(context, text, const TextStyle(), box.maxWidth, minimum: _minimum);
              return Text(text, textAlign: TextAlign.center, style: g == groesse ? null : TextStyle(fontSize: g));
            },
          )
        : Text(text, textAlign: TextAlign.center);
    Widget mitSymbol(IconData icon) => Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [Icon(icon, size: 22), const SizedBox(width: MMass.s8), Flexible(child: beschriftung)],
        );
    final symbol = icon;
    final Widget inhalt = symbol == null
        ? beschriftung
        : ganzeWorte
            // Das Symbol schmückt nur: Bräche sonst ein Wort, steht die Beschriftung allein.
            ? LayoutBuilder(
                builder: (context, box) => ganzeWortePassen(context, text, const TextStyle(), box.maxWidth - _symbol, minimum: _minimum)
                    ? mitSymbol(symbol)
                    : beschriftung,
              )
            : mitSymbol(symbol);
    final taste = this.taste ?? (art == MKnopfArt.haupt && MHaupttaste.gilt(context) ? 'E' : null);
    final mitTaste = taste != null && Eingabe.tastatur && MRahmen.doppelseite(context);
    final Widget ganz = mitTaste
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [Flexible(child: inhalt), const SizedBox(width: MMass.s12), MTaste(taste, pad: pad, farbe: art == MKnopfArt.haupt ? f.signalAuf : f.papier)],
          )
        : inhalt;
    final grund = art == MKnopfArt.gefahr ? const Color(0xFF9C1B2E) : f.signal;
    final auf = art == MKnopfArt.gefahr ? Colors.white : f.signalAuf;
    bool hat(Set<WidgetState> z, WidgetState w) => z.contains(w);
    final Widget knopf = switch (art) {
      MKnopfArt.haupt || MKnopfArt.gefahr => FilledButton(
          onPressed: onPressed,
          style: ButtonStyle(
            minimumSize: const WidgetStatePropertyAll(mindest),
            padding: WidgetStatePropertyAll(polster),
            shape: const WidgetStatePropertyAll(form),
            textStyle: WidgetStatePropertyAll(schrift),
            elevation: const WidgetStatePropertyAll(0),
            overlayColor: WidgetStatePropertyAll(Colors.white.withValues(alpha: 0.12)),
            backgroundColor: WidgetStateProperty.resolveWith(
              (z) => hat(z, WidgetState.disabled)
                  ? f.papier.withValues(alpha: 0.12)
                  : hat(z, WidgetState.pressed)
                      ? Color.lerp(grund, Colors.black, 0.2)
                      : hat(z, WidgetState.hovered)
                          ? Color.lerp(grund, Colors.white, 0.1)
                          : grund,
            ),
            foregroundColor: WidgetStateProperty.resolveWith((z) => hat(z, WidgetState.disabled) ? f.papier.withValues(alpha: 0.5) : auf),
          ),
          child: ganz,
        ),
      MKnopfArt.zweit => OutlinedButton(
          onPressed: onPressed,
          style: ButtonStyle(
            minimumSize: const WidgetStatePropertyAll(mindest),
            padding: WidgetStatePropertyAll(polster),
            shape: const WidgetStatePropertyAll(form),
            textStyle: WidgetStatePropertyAll(schrift),
            overlayColor: WidgetStatePropertyAll(f.akzentSchwach),
            backgroundColor: WidgetStateProperty.resolveWith((z) => hat(z, WidgetState.hovered) ? f.flaecheHoch : f.flaeche.withValues(alpha: 0.72)),
            foregroundColor: WidgetStateProperty.resolveWith((z) => f.papier.withValues(alpha: hat(z, WidgetState.disabled) ? 0.45 : 1)),
            side: WidgetStateProperty.resolveWith((z) => BorderSide(color: f.linieStark.withValues(alpha: hat(z, WidgetState.disabled) ? 0.18 : 0.42), width: 1.4)),
          ),
          child: ganz,
        ),
      MKnopfArt.leise => TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: f.akzentHell,
            disabledForegroundColor: f.papierLeise.withValues(alpha: 0.6),
            minimumSize: mindest,
            padding: polster,
            textStyle: schrift.copyWith(decoration: TextDecoration.underline, decorationThickness: 1, decorationColor: f.akzentHell.withValues(alpha: 0.5)),
            shape: form,
          ),
          child: ganz,
        ),
    };
    final breitKnopf = breit ? SizedBox(width: double.infinity, child: knopf) : knopf;
    if (semantik == null) return breitKnopf;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: semantik,
      onTap: onPressed,
      excludeSemantics: true,
      child: breitKnopf,
    );
  }
}
