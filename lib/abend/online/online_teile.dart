import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef, renderLook;
import 'package:mordakte_core/runden.dart' show Sitz;

import '../../game/detektiv_look.dart';
import '../../game/szenen_erweiterung.dart' show SzenenUmgebung;
import '../../l10n/lookup.dart';
import '../../party/daten.dart';
import '../../stil/mappe/online_bausteine.dart';
import '../../stil/stil.dart';
import '../../ui/widgets/portrait.dart';
import 'ansicht.dart';

/// Gemeinsame Teile der Online-Bildschirme: Zeile eines Platzes am Tisch, Köpfe,
/// Zeile zum Warten, Hinweis und Überschrift eines Abschnitts.

/// Getrennt oder pausiert.
const onlineWarnTinte = MRoh.warnung;

final _aussehen = Expando<Map<String, LookDef?>>();

/// Aussehen einer Figur der Akte für Fotoabzüge; `null`, wenn Akte oder Figur
/// fehlen (dann zeigt die Karte einen Schattenriss). [detektiv]: Detektivin (`w`)
/// oder Detektiv (`m`) an diesem Abend.
LookDef? onlineAussehen(PartyDaten? daten, String? id, {String? detektiv}) {
  if (daten == null || id == null || id.isEmpty) return null;
  final cache = _aussehen[daten] ??= {};
  final istDetektiv = id == onlineDetektivId(daten);
  return cache.putIfAbsent(istDetektiv ? '$id-$detektiv' : id, () {
    try {
      final f = daten.kanon.figur(id);
      return f == null ? null : (istDetektiv ? detektivLook(f, detektiv) : LookDef.fromJson(renderLook(f)));
    } catch (_) {
      return null;
    }
  });
}

/// Kennung der Detektivfigur der Akte (das Gerät auf dem Detektiv-Sitz spielt sie).
String? onlineDetektivId(PartyDaten? daten) {
  final d = daten?.kanon.figurenJson['detektiv'];
  return d is Map && d['id'] is String ? d['id'] as String : null;
}

/// Der Platz auf dem Detektiv-Sitz (Gastgeber oder Gast), sonst `null`.
SpielerInfo? onlineDetektivPlatz(List<SpielerInfo> spieler) {
  for (final s in spieler) {
    if (s.sitz == Sitz.detektiv) return s;
  }
  return null;
}

/// Wie die Akte den Ermittler nennt, als Etikett des Detektiv-Sitzes
/// (`ui.allgemein.detektiv`): in den Noir-Akten „Inspektor“, im Gewölbe
/// „Geburtstagskind“, im Schlosskeller „Detektiv“. Ohne Akte (sie lädt noch)
/// oder ohne eigenes Wort „Detektiv“. So tragen Altakten ihr eigenes Wort
/// (Besitzerentscheidung 1), nie das neutrale des Schlosskellers.
String detektivBezeichnung(L l, PartyDaten? daten) {
  if (daten != null) {
    try {
      final wort = daten.texte.baustein('ui.allgemein.detektiv').trim();
      if (wort.isNotEmpty) return wort;
    } on ArgumentError {
      // Keine eigene Bezeichnung: wie im Schlosskeller.
    }
  }
  return l.abend_platz_detektiv;
}

/// Hintergrund außerhalb der Karte in den Farben der Akte, wie am Tisch.
SzenenUmgebung onlineUmgebung(BuildContext context) {
  final f = MFarben.von(context);
  return SzenenUmgebung(mitte: Color.lerp(f.nachtOben, f.schein, 0.1)!, rand: f.grund);
}

/// Etikett für einen erledigten Zustand („Bereit“, „Gelesen“, „Abgestimmt“).
Widget onlineStempel(String text, {Color farbe = MRoh.erfolg}) => MChip(text, icon: Icons.check_rounded, farbe: farbe);

/// Überschrift eines Abschnitts über einer auslaufenden Linie im Licht der Akte.
class OnlineRegisterKopf extends StatelessWidget {
  const OnlineRegisterKopf(this.titel, {super.key});

  final String titel;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final s = MSchrift.von(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(titel, style: s.zwischentitel.copyWith(color: f.akzentHell)),
          const SizedBox(height: 6),
          Container(height: 2, decoration: BoxDecoration(gradient: LinearGradient(colors: [f.akzent.withValues(alpha: 0.7), f.akzent.withValues(alpha: 0)]))),
        ],
      ),
    );
  }
}

/// Kopf einer Figur für Listen: das Bild mit schräger Kante, darunter ein Strich in ihrer Farbe.
/// Ohne [look] weiß noch niemand, wer hier sitzt.
class OnlineKopf extends StatelessWidget {
  const OnlineKopf({super.key, required this.look, this.groesse = 56, this.farbe, this.blass = false, this.icon = Icons.person_rounded});

  final LookDef? look;
  final double groesse;
  final Color? farbe;

  /// Gerade nicht dabei (getrennt).
  final bool blass;

  /// Steht statt eines Gesichts da.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final form = MSchraege(schraege: groesse * 0.14);
    return ExcludeSemantics(
      child: Opacity(
        opacity: blass ? 0.45 : 1,
        child: SizedBox(
          width: groesse,
          height: groesse,
          child: ClipPath(
            clipper: ShapeBorderClipper(shape: form),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(border: Border(bottom: BorderSide(color: farbe ?? f.linieStark, width: 4))),
              child: look == null
                  ? ColoredBox(color: f.flaecheHoch, child: Icon(icon, size: groesse * 0.56, color: f.papierLeise.withValues(alpha: 0.75)))
                  : Portrait(look: look!, size: groesse, accent: farbe ?? f.akzent),
            ),
          ),
        ),
      ),
    );
  }
}

/// Zeile eines Platzes am Tisch: Kopf der Figur (solange sie unbekannt ist, ein leerer Platz), Name,
/// darunter die Figur, rechts der Zustand. Sie steht ohne Kasten auf dem Raum.
class OnlinePlatzKarte extends StatelessWidget {
  const OnlinePlatzKarte({super.key, required this.name, this.notiz, this.unter, this.look, this.farbe, this.zustand, this.blass = false, this.icon = Icons.person_rounded, this.nr = 0});

  final String name;

  /// Hinter dem Namen, im Licht der Akte (z. B. „(Du)“); der Text bleibt „Name · Notiz“.
  final String? notiz;
  final String? unter;
  final LookDef? look;
  final Color? farbe;
  final Widget? zustand;
  final bool blass;
  final IconData icon;

  /// Platz in der Liste; vor dem ersten steht keine Trennlinie.
  final int nr;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final unterzeile = unter;
    final rand = notiz;
    final namensStil = MPapierSchrift.ueberschrift.copyWith(fontSize: 21);
    return DecoratedBox(
      decoration: BoxDecoration(border: nr == 0 ? null : Border(top: BorderSide(color: f.linie))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: MOnlineBildZeile(
          bild: OnlineKopf(look: look, farbe: farbe, blass: blass, icon: icon),
          text: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (rand == null)
                Text(name, maxLines: 4, overflow: TextOverflow.ellipsis, style: namensStil)
              else
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: name),
                      const TextSpan(text: ' · '),
                      TextSpan(text: rand, style: TextStyle(color: f.akzentHell)),
                    ],
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: namensStil,
                ),
              if (unterzeile != null && unterzeile.isNotEmpty) Text(unterzeile, style: MPapierSchrift.leise),
            ],
          ),
          rechts: zustand,
        ),
      ),
    );
  }
}

/// Wie weit jemand am Tisch ist: Wer fertig ist, steht im Licht.
enum PlatzZustand { offen, fertig, getrennt }

/// Ein Platz am Tisch als Bild: die Figur groß im Licht ihrer Farbe, darunter Name und Rolle.
/// Wer noch nicht fertig ist, steht halb im Dunkel; wer neu dazukommt, tritt auf.
class PlatzKachel extends StatelessWidget {
  const PlatzKachel({
    super.key,
    required this.name,
    this.unter,
    this.look,
    this.farbe,
    this.zustand,
    this.zustandText = '',
    this.icon = Icons.person_rounded,
  });

  final String name;
  final String? unter;
  final LookDef? look;
  final Color? farbe;

  /// `null`: Hier gibt es nichts abzuwarten (der Gastgeber selbst).
  final PlatzZustand? zustand;
  final String zustandText;

  /// Steht statt eines Gesichts da.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final licht = plakatLicht(farbe ?? Color.lerp(f.flaecheHoch, f.akzent, 0.35)!, f.akzent);
    final dunkel = switch (zustand) {
      PlatzZustand.offen => 0.42,
      PlatzZustand.getrennt => 0.72,
      _ => 0.0,
    };
    final marke = switch (zustand) {
      PlatzZustand.fertig => onlineStempel(zustandText),
      PlatzZustand.offen => MChip(zustandText, icon: Icons.hourglass_empty_rounded, farbe: f.papierLeise),
      PlatzZustand.getrennt => MChip(zustandText, icon: Icons.wifi_off_rounded, farbe: onlineWarnTinte),
      null => null,
    };
    final bild = AspectRatio(
      aspectRatio: 1,
      child: AnimatedContainer(
        duration: MBewegung.langsam(context),
        foregroundDecoration: BoxDecoration(
          color: f.grund.withValues(alpha: dunkel),
          border: Border(bottom: BorderSide(color: zustand == PlatzZustand.fertig ? MRoh.erfolg : licht, width: 4)),
        ),
        decoration: BoxDecoration(
          gradient: RadialGradient(center: const Alignment(0, -0.2), radius: 0.95, colors: [Color.lerp(licht, Colors.white, 0.1)!, Color.lerp(licht, Colors.black, 0.78)!]),
        ),
        child: LayoutBuilder(
          builder: (context, box) => ClipRect(
            child: look == null
                ? Icon(icon, size: box.maxWidth * 0.5, color: f.papier.withValues(alpha: 0.55))
                : OverflowBox(
                    maxWidth: box.maxWidth * 1.12,
                    maxHeight: box.maxWidth * 1.12,
                    alignment: const Alignment(0, -0.2),
                    child: Portrait(look: look!, size: box.maxWidth * 1.12, background: false),
                  ),
          ),
        ),
      ),
    );
    final kachel = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: bild),
        const SizedBox(height: 6),
        MGanzeWorte(name, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 21, height: 1.1), minimum: 11),
        if (unter case final u? when u.isNotEmpty) MGanzeWorte(u, stil: MPapierSchrift.leise.copyWith(fontSize: 15), minimum: 8),
        if (marke != null) ...[const SizedBox(height: 4), Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, child: marke))],
      ],
    );
    if (MBewegung.ruhig(context)) return kachel;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      builder: (context, v, kind) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 26 * (1 - v)), child: kind)),
      child: kachel,
    );
  }
}

/// Dunkle und graue Farben einer Figur bekommen Licht, sonst stünde jemand vor schwarzer Wand.
Color plakatLicht(Color farbe, Color akzent) {
  final ton = HSLColor.fromColor(HSLColor.fromColor(farbe).saturation < 0.18 ? Color.lerp(farbe, akzent, 0.3)! : farbe);
  return ton.withLightness(ton.lightness.clamp(0.3, 0.48)).toColor();
}

/// Plätze ([PlatzKachel]) nebeneinander: am Handy zwei, am Fernseher so viele, dass alle im Bild sind.
class PlatzReihe extends StatelessWidget {
  const PlatzReihe({super.key, required this.kinder});

  final List<Widget> kinder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          const abstand = MMass.s12;
          final w = box.maxWidth, n = kinder.length;
          final spalten = w < 420 ? 2 : (w < 700 ? 3 : (n <= 4 ? 4 : (n <= 10 ? 5 : 6)));
          final breite = ((w - abstand * (spalten - 1)) / spalten).floorToDouble();
          return Wrap(spacing: abstand, runSpacing: MMass.s16, children: [for (final k in kinder) SizedBox(width: breite, child: k)]);
        },
      );
}

/// Der Raumcode als sechs große Kacheln mit Trennstrich. Nur Bild; vorgelesen wird, was drumherum steht.
class CodeKacheln extends StatelessWidget {
  const CodeKacheln({super.key, required this.zeichen, this.dran, this.groesste = 84, this.anzahl = 6});

  /// So viele Kacheln; bei sechs steht der Trennstrich in der Mitte.
  final int anzahl;

  /// Bis zu sechs Zeichen ohne Trennstrich.
  final String zeichen;

  /// Hier landet das nächste Zeichen (beim Tippen).
  final int? dran;

  /// Größte Breite einer Kachel.
  final double groesste;

  static const _luecke = 6.0, _strich = 22.0;

  static double hoeheBei(double platz, {double groesste = 84}) => _breiteBei(platz, groesste) * 1.28;
  static double _breiteBei(double platz, double groesste) => ((platz - _luecke * 4 - _strich) / 6).clamp(30.0, groesste);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final breite = _breiteBei(box.maxWidth, groesste);
          return ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < anzahl; i++) ...[
                  if (i == 3 && anzahl == 6)
                    SizedBox(width: _strich, child: Center(child: Container(width: 10, height: 3, color: MFarben.von(context).papierLeise)))
                  else if (i > 0)
                    const SizedBox(width: _luecke),
                  _CodeKachel(breite: breite, hoehe: breite * 1.28, zeichen: i < zeichen.length ? zeichen[i] : '', dran: i == dran),
                ],
              ],
            ),
          );
        },
      );
}

class _CodeKachel extends StatelessWidget {
  const _CodeKachel({required this.breite, required this.hoehe, required this.zeichen, required this.dran});

  final double breite, hoehe;
  final String zeichen;
  final bool dran;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final voll = zeichen.isNotEmpty;
    // Nur die Farbe geht über; die Größe gilt sofort, sonst passt die Reihe beim Drehen des Handys kurz nicht.
    return SizedBox(
      width: breite,
      height: hoehe,
      child: AnimatedContainer(
        duration: MBewegung.schnell(context),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: voll ? f.akzent : f.flaeche.withValues(alpha: 0.85),
          shape: MSchraege(schraege: breite * 0.14, side: BorderSide(color: dran ? f.akzentHell : (voll ? f.akzent : f.linieStark), width: dran ? 3 : 1.4)),
        ),
        child: MediaQuery.withNoTextScaling(
          child: Text(zeichen, style: MRohSchrift.titel.copyWith(fontSize: breite * 0.82, height: 1, color: f.akzentAuf)),
        ),
      ),
    );
  }
}

/// Der Raumcode als sechs große Kacheln, dazwischen der Trennstrich. Darüber liegt ein
/// gewöhnliches Textfeld ohne eigene Schrift: Tippen, Einfügen und Bildschirmleser gehen wie überall.
class CodeFeld extends StatefulWidget {
  const CodeFeld({super.key, this.feldKey, required this.controller, this.enabled = true, required this.semantik, required this.onVoll, this.autofocus = false, this.groesste = 84});

  /// Schlüssel des Textfelds selbst.
  final Key? feldKey;
  final bool autofocus;

  /// Größte Breite einer Kachel.
  final double groesste;

  final TextEditingController controller;
  final bool enabled;
  final String semantik;

  /// Das sechste Zeichen ist getippt.
  final VoidCallback onVoll;

  @override
  State<CodeFeld> createState() => _CodeFeldZustand();
}

class _CodeFeldZustand extends State<CodeFeld> {
  final _fokus = FocusNode();

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  void _getippt(String text) {
    if (text.length < 7) return;
    HapticFeedback.lightImpact();
    widget.onVoll();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          return SizedBox(
            height: CodeKacheln.hoeheBei(box.maxWidth, groesste: widget.groesste),
            child: Stack(
              children: [
                ListenableBuilder(
                  listenable: Listenable.merge([widget.controller, _fokus]),
                  builder: (context, _) {
                    final zeichen = widget.controller.text.replaceAll('-', '');
                    return CodeKacheln(zeichen: zeichen, groesste: widget.groesste, dran: _fokus.hasFocus ? zeichen.length.clamp(0, 5) : null);
                  },
                ),
                Positioned.fill(
                  child: Semantics(
                    label: widget.semantik,
                    child: TextField(
                      key: widget.feldKey,
                      autofocus: widget.autofocus,
                      controller: widget.controller,
                      focusNode: _fokus,
                      enabled: widget.enabled,
                      autocorrect: false,
                      enableSuggestions: false,
                      showCursor: false,
                      expands: true,
                      maxLines: null,
                      keyboardType: TextInputType.visiblePassword,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: widget.autofocus ? TextInputAction.done : TextInputAction.next,
                      onSubmitted: widget.autofocus ? (_) => widget.onVoll() : null,
                      onChanged: _getippt,
                      inputFormatters: const [RaumCodeFormat()],
                      style: const TextStyle(color: Colors.transparent, fontSize: 1),
                      decoration: const InputDecoration(border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, disabledBorder: InputBorder.none, filled: false),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}

/// Raumcode so, wie er angezeigt wird (`ABC-DEF`); alles Ungültige fällt weg.
String raumCodeSchoen(String eingabe) {
  final roh = eingabe.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  final gekuerzt = roh.length > 6 ? roh.substring(0, 6) : roh;
  return gekuerzt.length > 3
      ? '${gekuerzt.substring(0, 3)}-${gekuerzt.substring(3)}'
      : gekuerzt;
}

/// Beim Tippen: Großbuchstaben, Trennstrich nach drei Zeichen, höchstens sechs Zeichen.
class RaumCodeFormat extends TextInputFormatter {
  const RaumCodeFormat();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue alt,
    TextEditingValue neu,
  ) {
    final text = raumCodeSchoen(neu.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Reihe von Bots: Köpfe mit Namen und dem Vermerk [stempel], nebeneinander und umbrechend.
class OnlineBotReihe extends StatelessWidget {
  const OnlineBotReihe({super.key, required this.bots, required this.stempel});

  /// Aussehen, Name und Farbe je Bot; ohne Aussehen ein Schattenriss.
  final List<({LookDef? look, String? name, Color? farbe})> bots;
  final String stempel;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 10,
        runSpacing: 12,
        children: [
          for (final b in bots)
            Semantics(
              image: true,
              label: [?b.name, stempel].join(', '),
              excludeSemantics: true,
              child: SizedBox(
                width: b.name == null ? 44 : 68,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OnlineKopf(look: b.look, groesse: b.name == null ? 44 : 60, farbe: b.farbe, icon: Icons.smart_toy_outlined),
                    const SizedBox(height: 4),
                    if (b.name case final n?) MGanzeWorte(n, textAlign: TextAlign.center, stil: MPapierSchrift.text.copyWith(fontSize: 14, height: 1.2), minimum: 9),
                    MGanzeWorte(stempel, textAlign: TextAlign.center, stil: MPapierSchrift.leise.copyWith(fontSize: 13), minimum: 8),
                  ],
                ),
              ),
            ),
        ],
      );
}

/// Eine Zeile zum Warten mit laufendem Kreis: „Gleich geht es weiter …“.
/// Mit [stempel] steht darunter ein grünes Etikett (z. B. „Abgestimmt“).
class OnlineWarteNotiz extends StatelessWidget {
  const OnlineWarteNotiz({
    super.key,
    required this.text,
    this.textKey,
    this.titel,
    this.stempel,
    this.gross = false,
    this.uhr = true,
  });

  final String text;

  /// Schlüssel des Textes (Tests und Bildschirmleser finden ihn so).
  final Key? textKey;

  /// Überschrift über dem Text.
  final String? titel;
  final String? stempel;

  /// Groß gesetzt: ein Zustand, kein Hinweis.
  final bool gross;

  /// Laufender Kreis neben dem Text (aus, wenn nichts mehr zu warten ist).
  final bool uhr;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final stil = gross ? MPapierSchrift.ueberschrift.copyWith(fontSize: 24) : MPapierSchrift.text;
    final kopf = titel;
    final marke = stempel;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MMass.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (kopf != null) ...[
            Text(kopf, style: MPapierSchrift.zwischentitel.copyWith(color: f.akzentHell)),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              if (uhr) ...[const MOnlineTaschenuhr(groesse: 34), const SizedBox(width: 14)],
              // Schmal und mit großer Schrift wird der Text kleiner, statt ein Wort zu teilen.
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final g = ganzeWorteGroesse(context, text, stil, box.maxWidth, minimum: 12);
                    return Text(text, key: textKey, style: g == stil.fontSize ? stil : stil.copyWith(fontSize: g));
                  },
                ),
              ),
            ],
          ),
          if (marke != null) Padding(padding: const EdgeInsets.only(top: 12), child: Align(alignment: Alignment.centerLeft, child: onlineStempel(marke))),
        ],
      ),
    );
  }
}

/// Hinweis als Tafel: Symbol und Lichtkante in seiner Farbe, der Satz, darunter
/// optional ein Knopf (Fehler, Verbindungszustand, Rückkehr).
class OnlineHinweisKarte extends StatelessWidget {
  const OnlineHinweisKarte({
    super.key,
    required this.icon,
    required this.text,
    this.farbe = MRoh.stempelRot,
    this.aktion,
  });

  final IconData icon;
  final String text;
  final Color farbe;
  final Widget? aktion;

  @override
  Widget build(BuildContext context) {
    final knopf = aktion;
    return MBlatt(
      randFarbe: farbe,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(padding: const EdgeInsets.only(top: 2), child: Icon(icon, color: farbe, size: 22)),
              const SizedBox(width: MMass.s12),
              Expanded(child: Text(text, style: MPapierSchrift.text)),
            ],
          ),
          if (knopf != null) ...[
            const SizedBox(height: MMass.s12),
            Align(alignment: Alignment.centerLeft, child: knopf),
          ],
        ],
      ),
    );
  }
}

/// Rückfrage als Karteikarte ([MKarteikartenDialog], wie [frageKarteikarte]),
/// deren Text bei wenig Höhe oder großer Schrift rollt, statt überzulaufen.
/// Liefert `true` für [ja], sonst `false` (auch beim Wegtippen).
Future<bool> onlineRueckfrage(
  BuildContext context, {
  required String titel,
  required String text,
  required String ja,
  required String nein,
  bool gefaehrlich = false,
}) async {
  final antwort = await showDialog<bool>(
    context: context,
    builder: (context) => MKarteikartenDialog(
      titel: titel,
      // Der Text rollt in der Karteikarte, die Knöpfe stehen fest darunter.
      text: text,
      aktionen: [
        MKnopf(text: nein, art: MKnopfArt.zweit, onPressed: () => Navigator.of(context).pop(false)),
        MKnopf(text: ja, art: gefaehrlich ? MKnopfArt.gefahr : MKnopfArt.haupt, onPressed: () => Navigator.of(context).pop(true)),
      ],
    ),
  );
  return antwort ?? false;
}

