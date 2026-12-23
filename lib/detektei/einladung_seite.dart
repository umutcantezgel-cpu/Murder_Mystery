import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/datei_knopf.dart';
import '../party/rechner_datei_web.dart' if (dart.library.io) '../party/rechner_datei.dart';
import '../party/teilen.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import 'akten.dart';
import 'filmplakat.dart';
import 'gastgeber_seite.dart' show Einladungstext, Gastgeberzettel;
import 'schreibtisch.dart' show GanzeWorte;

/// Was die Person einträgt, die einlädt. Leere Felder fehlen auf der Karte und in der Nachricht,
/// nur für Zeit und Ort bleibt auf der Karte eine Linie zum Ausfüllen von Hand.
typedef Einladungsdaten = ({String wann, String wo, String kleidung, String dazu});

/// Dieselbe Einladung als Nachricht, zum Einfügen in jeden Chat.
String einladungAlsText(L l, {required String titel, required Einladungstext text, required Einladungsdaten daten}) => [
  '${text.art}: $titel',
  '',
  text.text,
  text.schluss,
  '',
  if (daten.wann.isNotEmpty) '${l.gastkarte_wann}: ${daten.wann}',
  if (daten.wo.isNotEmpty) '${l.gastkarte_wo}: ${daten.wo}',
  if (daten.kleidung.isNotEmpty) '${l.gastkarte_kleidung}: ${daten.kleidung}',
  if (daten.dazu.isNotEmpty) daten.dazu,
  if ([daten.wann, daten.wo, daten.kleidung, daten.dazu].any((t) => t.isNotEmpty)) '',
  l.gastkarte_worum,
].join('\n');

/// Die Karte an die Gäste, in den Farben der Akte: Bild, Einladung im Ton des Falls, Zeit, Ort und
/// Kleidung. Verrät nichts über den Fall. Feste Größe, damit das Bild überall gleich aussieht.
class EinladungsKarte extends StatelessWidget {
  const EinladungsKarte({super.key, required this.l, required this.akte, required this.text, required this.daten});

  final L l;
  final AkteInfo akte;
  final Einladungstext text;
  final Einladungsdaten daten;

  /// Hochformat, gut für Nachrichten; gedruckt passt es auf eine Postkarte.
  static const groesse = Size(390, 560);

  Widget _zeile(Color akzent, String name, String wert) => Padding(
    padding: const EdgeInsets.only(top: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 78,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: Text(name.toUpperCase(), style: MRohSchrift.knopf.copyWith(fontSize: 15, color: akzent)),
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 24,
            alignment: Alignment.bottomLeft,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.35))),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.bottomLeft,
              child: Text(wert, style: MRohSchrift.fliesstext.copyWith(fontSize: 17, height: 1.2, color: Colors.white)),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final stil = AkteStil.fuer(akte.id);
    final grund = Color.lerp(stil.hintergrund, Colors.black, 0.35)!;
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: groesse.width,
        height: groesse.height,
        child: ColoredBox(
          color: grund,
          child: Stack(
            children: [
              Positioned(left: 0, right: 0, top: 0, height: 262, child: Kulissenbild(akte: akte.id)),
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: 263,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [grund.withValues(alpha: 0.55), grund.withValues(alpha: 0.2), grund],
                      stops: const [0, 0.5, 1],
                    ),
                  ),
                ),
              ),
              Positioned(left: 20, right: 20, top: 10, height: 196, child: Plakatfiguren(akte: akte.id)),
              Positioned(
                left: 0,
                right: 0,
                top: 96,
                height: 167,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [grund.withValues(alpha: 0), grund.withValues(alpha: 0.96), grund], stops: const [0, 0.62, 1]),
                  ),
                ),
              ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 146, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        text.art.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: MRohSchrift.marke.copyWith(color: stil.akzent),
                      ),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: 62,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: SizedBox(
                            width: 342,
                            child: MAktentitel(akte: akte.id, titel: akte.titel, groesse: 44, zentriert: true, fugen: false),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              key: const ValueKey('einladung-text'),
                              width: box.maxWidth,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(text.text, style: MRohSchrift.erzaehler.copyWith(fontSize: 17, height: 1.4, color: Colors.white)),
                                  const SizedBox(height: 7),
                                  Text(
                                    text.schluss,
                                    style: MRohSchrift.erzaehler.copyWith(fontSize: 17, height: 1.35, fontStyle: FontStyle.italic, color: stil.akzent),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      _zeile(stil.akzent, l.gastkarte_wann, daten.wann),
                      _zeile(stil.akzent, l.gastkarte_wo, daten.wo),
                      if (daten.kleidung.isNotEmpty) _zeile(stil.akzent, l.gastkarte_kleidung, daten.kleidung),
                      if (daten.dazu.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SizedBox(
                            height: 22,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(daten.dazu, style: MRohSchrift.fliesstext.copyWith(fontSize: 15, color: Colors.white)),
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        l.gastkarte_worum,
                        textAlign: TextAlign.center,
                        style: MRohSchrift.leise.copyWith(color: Colors.white.withValues(alpha: 0.7), fontSize: 11.5, height: 1.3),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// „Einladungskarte“ (Route `/akte/:id/einladung`): Zeit, Ort und Kleidung eintragen, die Karte
/// gleich sehen und sie als Bild oder als Nachricht verschicken.
class EinladungSeite extends StatefulWidget {
  const EinladungSeite({super.key, required this.akteId});

  final String akteId;

  @override
  State<EinladungSeite> createState() => _EinladungSeiteState();
}

class _EinladungSeiteState extends State<EinladungSeite> {
  final _wann = TextEditingController();
  final _wo = TextEditingController();
  final _kleidung = TextEditingController();
  final _dazu = TextEditingController();

  late final Future<(AkteInfo, Gastgeberzettel)?> _laden = _bereiten();

  Future<(AkteInfo, Gastgeberzettel)?> _bereiten() async {
    final akten = await AktenKatalog.laden().catchError((Object _) => const <AkteInfo>[]);
    final akte = akten.where((a) => a.id == widget.akteId).firstOrNull;
    final zettel = await Gastgeberzettel.laden(widget.akteId);
    if (akte == null || zettel?.einladung == null || !mounted) return null;
    final da = context.read<MetaStore>().einladung(widget.akteId);
    _wann.text = da['wann'] ?? '';
    _wo.text = da['wo'] ?? '';
    // Die Idee zur Kleidung steht schon da; wer sie löscht, hat sie weg.
    _kleidung.text = da['kleidung'] ?? zettel!.teile['kleidung']?.firstOrNull?.name ?? '';
    _dazu.text = da['dazu'] ?? '';
    return (akte, zettel!);
  }

  Einladungsdaten get _daten => (wann: _wann.text.trim(), wo: _wo.text.trim(), kleidung: _kleidung.text.trim(), dazu: _dazu.text.trim());

  void _geaendert() {
    final d = _daten;
    context.read<MetaStore>().setzeEinladung(widget.akteId, {'wann': d.wann, 'wo': d.wo, 'kleidung': d.kleidung, 'dazu': d.dazu});
    setState(() {});
  }

  @override
  void dispose() {
    for (final c in [_wann, _wo, _kleidung, _dazu]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _nachricht(BuildContext knopf, AkteInfo akte, Einladungstext text) async {
    final l = L.of(context);
    final nachricht = einladungAlsText(l, titel: akte.titel, text: text, daten: _daten);
    final box = knopf.findRenderObject() as RenderBox?;
    final ort = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
    if (!amRechner && await nachrichtTeilen(nachricht, betreff: l.gastkarte_betreff(akte.titel), ursprung: ort)) return;
    // Am Rechner und in Browsern ohne Teilen-Menü liegt der Text in der Zwischenablage.
    await Clipboard.setData(ClipboardData(text: nachricht));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.gastkarte_kopiert)));
  }

  Future<FertigeDatei> _bild(AkteInfo akte, Einladungstext text) async {
    final png = await widgetAlsPng(
      context,
      EinladungsKarte(l: L.of(context), akte: akte, text: text, daten: _daten),
      groesse: EinladungsKarte.groesse,
      bilder: plakatBilder(akte.id),
    );
    if (png == null) throw StateError('Karte ohne Bild');
    return (name: 'einladung-${akte.id}.png', bytes: png);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return AkteThema(
      akte: widget.akteId,
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: MFarben.von(context).grund,
          body: FutureBuilder(
            future: _laden,
            builder: (context, snap) {
              final daten = snap.data;
              return MKulisse(
                bild: 2,
                offen: 0.5,
                child: MRahmen(
                  aktionen: [
                    MKnopf(
                      text: l.common_back,
                      art: MKnopfArt.zweit,
                      icon: Icons.arrow_back_rounded,
                      onPressed: () => context.canPop() ? context.pop() : context.go(Routes.akteVon(widget.akteId)),
                    ),
                  ],
                  linkeSpalte: daten == null
                      ? null
                      : Padding(
                          padding: const EdgeInsets.only(top: MMass.s8, bottom: MMass.s24),
                          child: _vorschau(l, daten.$1, daten.$2.einladung!),
                        ),
                  child: daten == null
                      ? Text(snap.connectionState == ConnectionState.done ? l.detektei_akte_unbekannt : l.abend_laedt, style: MSchrift.von(context).leise)
                      : _formular(l, daten.$1, daten.$2.einladung!),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _vorschau(L l, AkteInfo akte, Einladungstext text) => Semantics(
    key: const ValueKey('einladung-vorschau'),
    container: true,
    image: true,
    label: '${l.gastkarte_vorschau}. ${einladungAlsText(l, titel: akte.titel, text: text, daten: _daten)}',
    excludeSemantics: true,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: AspectRatio(
          aspectRatio: EinladungsKarte.groesse.aspectRatio,
          child: FittedBox(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                boxShadow: [BoxShadow(color: Color(0x99000000), blurRadius: 14, offset: Offset(0, 6))],
              ),
              child: EinladungsKarte(l: l, akte: akte, text: text, daten: _daten),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _formular(L l, AkteInfo akte, Einladungstext text) => MBlatt(
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(alignment: Alignment.centerLeft, child: MSignalstrich()),
        const SizedBox(height: MMass.s12),
        Semantics(header: true, child: GanzeWorte(l.gastkarte_titel, style: MPapierSchrift.titel)),
        const SizedBox(height: MMass.s8),
        Text(l.gastkarte_hinweis, style: MPapierSchrift.text),
        _feld('wann', l.gastkarte_wann, _wann, l.gastkarte_wann_beispiel, 60),
        _feld('wo', l.gastkarte_wo, _wo, l.gastkarte_wo_beispiel, 60),
        _feld('kleidung', l.gastkarte_kleidung, _kleidung, l.gastkarte_kleidung_beispiel, 60),
        _feld('dazu', l.gastkarte_dazu, _dazu, l.gastkarte_dazu_beispiel, 70),
        const SizedBox(height: MMass.s24),
        DateiKnopf(
          // Ein geänderter Text braucht ein neues Bild.
          key: ValueKey(_daten),
          text: l.gastkarte_bild,
          datei: l.gastkarte_titel,
          typ: 'image/png',
          icon: Icons.image_outlined,
          haupt: true,
          bauen: () => _bild(akte, text),
        ),
        const SizedBox(height: MMass.s12),
        Align(
          alignment: Alignment.centerLeft,
          child: Builder(
            builder: (knopf) => MKnopf(
              text: amRechner ? l.gastkarte_kopieren : l.gastkarte_nachricht,
              art: MKnopfArt.zweit,
              icon: amRechner ? Icons.copy_rounded : Icons.chat_bubble_outline_rounded,
              ganzeWorte: true,
              onPressed: () => unawaited(_nachricht(knopf, akte, text)),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _feld(String id, String name, TextEditingController c, String beispiel, int laenge) => Padding(
    padding: const EdgeInsets.only(top: MMass.s16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(name, style: MPapierSchrift.maschine.copyWith(fontSize: 14, color: MRoh.tinteLeise)),
        ),
        const SizedBox(height: MMass.s4),
        Semantics(
          label: name,
          child: TextField(
            key: ValueKey('einladung-$id'),
            controller: c,
            textCapitalization: TextCapitalization.sentences,
            cursorColor: MRoh.tinteBlau,
            inputFormatters: [LengthLimitingTextInputFormatter(laenge)],
            style: MPapierSchrift.maschine.copyWith(fontSize: 17),
            decoration: mPapierFeld(beispiel),
            onChanged: (_) => _geaendert(),
          ),
        ),
      ],
    ),
  );
}
