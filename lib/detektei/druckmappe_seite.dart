import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_core/party_druck.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../karten/katalog_laden.dart' show KartenFigur, ladeKartenFiguren;
import '../klang/klangpult.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/kammer_laden.dart';
import '../party/kammer_tafel.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import 'akten.dart';
import 'druckspiel_mappe.dart';
import '../ui/widgets/einstellungen.dart' show EinstellungsKopf;
import 'dienstausweis.dart' show detektivAussehen;
import 'druck_teile.dart';

/// Druckmappe einer Akte (Route `/akte/:id/druck`): das Kammerspiel zum
/// Ausdrucken (B1, B3). Es ersetzt hier das alte Druckspiel; der Fall ist fest
/// (U4YRK), darum gibt es keinen Fall-Code, keine Rundendauer und keine Wahl
/// von Fassung oder „Dein Moment“, nur Personen (6 bis 20: Rollen, Detektiv und
/// Erzähler, E6) und Detektiv oder Detektivin. „Druckmappe vorbereiten“ zeigt
/// die Dateien ([KammerTafel]). Eine Erzählerakte bietet die Druckmappe nicht an
/// (E16): Sie verriete dem Erzähler, der die Lösung nicht kennt, die Geheimnisse;
/// sie bleibt am Erzählerplatz eines Abends am Bildschirm. Es entsteht kein
/// Abend. Erreichbar über „PDFs zum Ausdrucken“ auf der Akte, ganz oben in der
/// Detektei und dort unter ihrer Mappe. Eine Akte ohne Kammerspiel zeigt hier
/// ihr Druckspiel mit freiem Fall ([DruckspielMappe]).
///
/// Inhalt und Schriften kommen aus dem Bündel ([kammerGrundlageLaden]), ohne
/// `dart:io`: Die Druckmappe läuft auch im Browser. Die Gästeliste der Akte
/// (Steckbrief-Seite, M5) gibt die Personenzahl vor ([kammerPersonenVorgabe])
/// und die Namen auf den Knöpfen „Senden an …“.
///
/// Mit dem Regler setzen sich die Leute der Akte an den Tisch ([TischRegler]),
/// darunter liegen die Blätter, die gleich aus dem Drucker kommen.
class DruckmappeSeite extends StatefulWidget {
  const DruckmappeSeite({super.key, required this.akteId, this.zurueck});

  final String akteId;

  /// Wohin „Zurück“ führt: dorthin, woher man kam (Detektei oder Akte); ohne Angabe die Akte.
  final String? zurueck;

  @override
  State<DruckmappeSeite> createState() => _DruckmappeSeiteState();
}

class _DruckmappeSeiteState extends State<DruckmappeSeite> {
  KammerGrundlage? _grundlage;
  bool _fehler = false;
  bool _bereit = false;

  /// Personen am Tisch (Rollen, Detektiv und Erzähler); steht nach dem Laden fest.
  int? _personen;
  String _detektiv = 'w';

  /// Spielernamen der Gästeliste je Kanon-Figur, für „Senden an …“.
  Map<String, String> _spieler = const {};

  /// Die Gesichter der Rollen, je Kanon-Figur.
  Map<String, KartenFigur> _figuren = const {};

  /// Der Kontext der aktuellen Einstellungen; ändern sie sich, entsteht er neu.
  KammerKontext? _kontext;

  /// Kammerspiel oder Druckspiel ([DruckspielMappe])?
  late final bool _mitKammerspiel = hatKammerspiel(widget.akteId);

  /// Titel und Platz der Akte für die Mappe; ohne Kampagne bleibt die Mappe schlicht.
  late final Future<List<AkteInfo>> _akten = AktenKatalog.laden().catchError((Object _) => const <AkteInfo>[]);

  @override
  void initState() {
    super.initState();
    if (_mitKammerspiel) _laden();
  }

  Future<void> _laden() async {
    if (_fehler) setState(() => _fehler = false);
    try {
      final g = await kammerGrundlageLaden(rootBundle);
      final figuren = await ladeKartenFiguren(widget.akteId);
      if (!mounted) return;
      final gaeste = context.read<MetaStore>().gaesteliste(widget.akteId);
      setState(() {
        _grundlage = g;
        _figuren = figuren;
        _personen = kammerPersonenVorgabe(g.inhalt.fall, gaeste.personen);
        _spieler = gaeste.namenJeFigur;
      });
    } catch (e, st) {
      debugPrint('DRUCKMAPPE laden fehler $e\n$st');
      if (mounted) setState(() => _fehler = true);
    }
  }

  /// Der Kontext für Personenzahl und Detektiv; `null`, solange der Inhalt lädt.
  KammerKontext? _kontextJetzt() {
    final g = _grundlage, n = _personen;
    if (g == null || n == null) return null;
    final k = _kontext;
    if (k != null && k.personen == n && k.detektiv == _detektiv) return k;
    return _kontext = KammerKontext(g.inhalt, personen: n, stil: g.stil, detektiv: _detektiv, spieler: _spieler);
  }

  void _setzePersonen(int n) {
    final f = _grundlage!.inhalt.fall;
    setState(() => _personen = n.clamp(f.personenMin, f.personenMax).toInt());
  }

  /// Die Dateien; nach „Druckmappe vorbereiten“ rollt die Seite zu ihnen.
  final _tafel = GlobalKey();

  void _vorbereiten() {
    setState(() => _bereit = true);
    // Am kleinen Handy füllt der Deckel mit den Schritten den Bildschirm: Ohne Rollen
    // sähe man keine Datei, obwohl Schritt 3 sie antippen lässt.
    final ruhig = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final tafel = _tafel.currentContext;
      if (!mounted || tafel == null) return;
      Scrollable.ensureVisible(tafel, duration: ruhig ? Duration.zero : const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final k = _kontextJetzt();
    return AkteThema(
      akte: widget.akteId,
      child: MKulisse(
        bild: 3,
        offen: 0.36,
        child: FutureBuilder<List<AkteInfo>>(
          future: _akten,
          builder: (context, snap) {
            final akten = snap.data ?? const <AkteInfo>[];
            final index = akten.indexWhere((a) => a.id == widget.akteId);
            return Scaffold(
              backgroundColor: MFarben.von(context).grund,
              body: MRahmen(
                marke: index < 0 ? null : '${l.start_akte_nummer(akteNummer(index))}  ·  ${akten[index].titel}',
                titel: l.detektei_druck_titel,
                aktionen: [
                  MKnopf(
                    text: l.common_back,
                    art: MKnopfArt.zweit,
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => context.go(widget.zurueck ?? Routes.akteVon(widget.akteId)),
                  ),
                  if (!_bereit && k != null)
                    MKnopf(
                      text: l.detektei_druck_vorbereiten,
                      icon: Icons.print_rounded,
                      // Schritt 2 der Anleitung nennt ihn: auch am kleinen Handy mit großer Schrift ganz.
                      ganzeWorte: true,
                      onPressed: _vorbereiten,
                    ),
                ],
                linkeSpalte: DruckSchritte(_mitKammerspiel ? l.detektei_druck_hinweis : l.druckspiel_hinweis),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_mitKammerspiel)
                      DruckspielMappe(akteId: widget.akteId)
                    else if (_fehler)
                      DruckFehler(nochmal: _laden)
                    else if (k == null)
                      Text(l.abend_laedt, style: MSchrift.von(context).leise)
                    else if (_bereit)
                      KammerTafel(key: _tafel, kontext: k, figuren: _figuren)
                    else ...[
                      TischRegler(
                        anzahl: k.personen,
                        wert: k.personen,
                        min: k.fall.personenMin,
                        max: k.fall.personenMax,
                        zeile: l.detektei_druck_personen_rollen('${k.besetzung.rollen}'),
                        leute: [
                          (id: 'detektiv', look: detektivAussehen(context.watch<MetaStore>()), farbe: null),
                          (id: 'erzaehler', look: null, farbe: null),
                          for (final p in k.besetzung.besetzt) (id: p.id, look: _figuren[p.kanonFigur]?.look ?? const LookDef(), farbe: _figuren[p.kanonFigur]?.farbe),
                        ],
                        onWahl: _setzePersonen,
                      ),
                      EinstellungsKopf(l.detektei_druck_detektiv),
                      MAnkreuzWahl<String>(
                        optionen: [('m', l.detektei_druck_detektiv_m), ('w', l.detektei_druck_detektiv_w)],
                        gewaehlt: _detektiv,
                        onWahl: (w) => setState(() => _detektiv = w),
                      ),
                      const SizedBox(height: MMass.s24),
                      _Inhalt(kontext: k),
                    ],
                    if (_mitKammerspiel && _grundlage != null) ...[
                      const SizedBox(height: MMass.s32),
                      KlangpultBlatt(akte: widget.akteId, heft: _grundlage!.inhalt.erzaehlerheft, detektiv: _detektiv),
                    ],
                    const SizedBox(height: MMass.s16),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Was gleich aus dem Drucker kommt, als kleine Blätter. Die Stapel der Hefte wachsen
/// mit dem Regler für die Personen.
class _Inhalt extends StatelessWidget {
  const _Inhalt({required this.kontext});

  final KammerKontext kontext;

  static const _zeichen = {
    '00': Icons.record_voice_over_outlined,
    '01': Icons.person_search_outlined,
    '02': Icons.map_outlined,
    '10': Icons.menu_book_outlined,
    '11': Icons.mail_lock_outlined,
    '12': Icons.group_add_outlined,
    '20': Icons.style_outlined,
    '90': Icons.lock_outline,
  };

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final zusatz = kontext.besetzung.besetzt.where((p) => p.art == KammerArt.zusatz).length;
    final hefte = {'10': kontext.besetzung.rollen - zusatz, '12': zusatz};
    final teile = [for (final t in kammerDruckteile(kontext)) if (hefte[t.nr] != 0) t];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EinstellungsKopf(l.detektei_druck_inhalt),
        const SizedBox(height: MMass.s8),
        LayoutBuilder(
          builder: (context, box) {
            const abstand = MMass.s16;
            final skala = MediaQuery.textScalerOf(context).scale(1);
            final spalten = (box.maxWidth / (150 * skala)).floor().clamp(1, 6);
            final breite = ((box.maxWidth - abstand * (spalten - 1)) / spalten).clamp(0.0, 190.0 * skala).floorToDouble();
            return Wrap(
              spacing: abstand,
              runSpacing: MMass.s20,
              children: [
                for (final (i, t) in teile.indexed)
                  _Heft(
                    nr: i,
                    breite: breite,
                    zeichen: _zeichen[t.nr] ?? Icons.description_outlined,
                    titel: kammerKlartext(t.titel),
                    zusatz: hefte[t.nr] == null ? null : l.detektei_druck_hefte(hefte[t.nr]!),
                    lagen: hefte[t.nr] ?? 1,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Ein Blatt, wie es gleich aus dem Drucker kommt: weißes Papier, schwarze Schrift. Ab zwei Heften
/// liegen weitere Lagen darunter.
class _Heft extends StatelessWidget {
  const _Heft({required this.nr, required this.breite, required this.zeichen, required this.titel, required this.lagen, this.zusatz});

  final int nr;
  final double breite;
  final IconData zeichen;
  final String titel;
  final String? zusatz;
  final int lagen;

  static const _papier = Color(0xFFEDE6D8), _tinte = Color(0xFF1B1512);

  @override
  Widget build(BuildContext context) {
    final neigung = (nr.isEven ? -1 : 1) * (0.008 + nr % 3 * 0.006);
    Widget lage(double winkel, Color farbe, [Widget? inhalt]) => Transform.rotate(
          angle: winkel,
          child: DecoratedBox(
            decoration: BoxDecoration(color: farbe, boxShadow: const [BoxShadow(color: Color(0x73000000), blurRadius: 6, offset: Offset(1, 3))]),
            child: inhalt,
          ),
        );
    return SizedBox(
      width: breite,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = lagen.clamp(1, 7) - 1; i > 0; i--)
            Positioned.fill(child: Transform.translate(offset: Offset(i * 2.2, i * 2.6), child: lage(neigung + (i.isEven ? 0.014 : -0.01), const Color(0xFFCFC6B4)))),
          lage(
            neigung,
            _papier,
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: breite * 1.18, minWidth: breite),
              child: Padding(
                padding: const EdgeInsets.all(MMass.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(zeichen, size: 30, color: _tinte),
                        const Spacer(),
                        ColoredBox(color: MFarben.von(context).signal, child: const SizedBox(width: 26, height: 6)),
                      ],
                    ),
                    const SizedBox(height: MMass.s12),
                    MGanzeWorte(titel, stil: MPapierSchrift.ueberschrift.copyWith(fontSize: 21, height: 1.1, color: _tinte), minimum: 13),
                    if (zusatz case final z?) Text(z, style: MPapierSchrift.leise.copyWith(color: const Color(0xFF5B4E45))),
                    const SizedBox(height: MMass.s12),
                    // Zeilen, die man aus der Ferne für Text hält.
                    for (final w in const [1.0, 0.86, 0.94])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: w, child: ColoredBox(color: _tinte.withValues(alpha: 0.16), child: const SizedBox(height: 3))),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
