import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app/router.dart';
import '../detektei/dienstausweis.dart' show detektivAussehen;
import '../einsatz/dahinter.dart';
import '../klang/geschichte.dart';
import '../klang/szenenstimmen.dart';
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../party/gespraechsbuehne.dart' show Antwortbalken;
import '../stil/schonung.dart';
import '../stil/stil.dart';
import '../ui/widgets/portrait.dart';
import 'auftrag.dart';
import 'gespraech.dart';
import 'karte.dart';
import 'strasse.dart';
import 'wand.dart';

/// Ein Beschattungsauftrag (Route `/beschattung/<id>`): zuhören, folgen,
/// fotografieren, die Bilder deuten, entscheiden, was man sagt.
class BeschattungSeite extends StatefulWidget {
  const BeschattungSeite({super.key, required this.id});
  final String id;

  @override
  State<BeschattungSeite> createState() => _BeschattungSeiteState();
}

enum _Teil { anfang, bereit, strasse, wand, wahl, folge, ergebnis }

class _BeschattungSeiteState extends State<BeschattungSeite> {
  late final Future<(List<Beschattungsauftrag>, List<PartyDaten>)> _geladen = () async {
    final alle = await Beschattungen.laden();
    final a = alle.where((a) => a.id == widget.id).firstOrNull;
    return (
      alle,
      [
        if (a != null)
          for (final x in a.abschnitte) await Beschattungen.stadt(wetter: x.wetter ?? a.wetter, zeit: x.zeit ?? a.zeit),
      ],
    );
  }();

  _Teil _teil = _Teil.anfang;
  int _versuch = 0;
  Strassenbilanz? _bilanz;
  bool _anhieb = false;
  Beschluss? _beschluss;
  BeschattungsErgebnis? _ergebnis;
  Aufnahme? _album;
  int? _gruen;

  void _raus() => context.canPop() ? context.pop() : context.go(Routes.beschattungen);
  void _geh(_Teil t) => setState(() => _teil = t);

  /// Vorgespräch und Auftrag: Dahinter entsteht im Browser schon die Straße.
  bool get _davor => _teil == _Teil.anfang || _teil == _Teil.bereit;

  void _los() => setState(() {
    if (!_davor) _versuch++;
    _wirfWeg();
    _teil = _Teil.strasse;
  });

  void _wirfWeg() {
    for (final a in _bilanz?.aufnahmen ?? const <Aufnahme>[]) {
      a.bild?.dispose();
      a.bild = null;
    }
    _bilanz = null;
    _album = null;
  }

  final _stimmen = Szenenstimmen(const ['beschattung']);

  @override
  void dispose() {
    _wirfWeg();
    _stimmen.dispose();
    super.dispose();
  }

  void _beschliesse(Beschattungsauftrag a, Beschluss b) {
    context.read<MetaStore>().merkeBeschattung(b.id, a.wahl.map((w) => w.id));
    _beschluss = b;
    _geh(_Teil.folge);
  }

  bool _gilt(String? wenn) {
    final merker = context.read<MetaStore>().beschattungMerker;
    return wenn == null || (wenn.startsWith('!') ? !merker.contains(wenn.substring(1)) : merker.contains(wenn));
  }

  List<Zeile> _gesagt(List<Zeile> alle) => [for (final z in alle) if (_gilt(z.wenn)) z];

  List<Zeile> _schluss(Beschattungsauftrag a) => _gesagt([
    ...?_beschluss?.folge,
    for (final n in a.nachspiel)
      if (_gilt(n.wenn)) ...n.zeilen,
  ]);

  void _fertig(Beschattungsauftrag a) {
    final b = _bilanz!, meta = context.read<MetaStore>();
    final da = {for (final x in b.aufnahmen) ...x.augenblicke.keys};
    final e = BeschattungsErgebnis(bilder: a.wichtige.every((w) => da.contains(w.id)), unauffaellig: b.stutzer == 0 && b.fehler == 0, richtig: _anhieb);
    // Wer hinten in Grün steht, fällt erst mit der Zeit auf.
    if (b.aufnahmen.any((x) => x.leute.containsKey('loden'))) {
      meta.merkeBeschattung('gruen_${a.id}', const []);
      _gruen = meta.beschattungMerker.where((m) => m.startsWith('gruen_')).length;
    }
    meta.bucheBeschattung(a.id, sterne: e.sterne);
    setState(() {
      _ergebnis = e;
      _teil = _Teil.ergebnis;
    });
    if (b.aufnahmen.isNotEmpty) unawaited(_insAlbum(a, b.aufnahmen.reduce((x, y) => y.guete > x.guete ? y : x)));
  }

  /// Hebt ein Bild klein auf, als Titelbild des Auftrags.
  Future<void> _insAlbum(Beschattungsauftrag a, Aufnahme x) async {
    final bild = x.bild, meta = context.read<MetaStore>();
    setState(() => _album = x);
    if (bild == null) return;
    const ziel = Rect.fromLTWH(0, 0, 280, 210);
    final auf = ui.PictureRecorder();
    Canvas(auf).drawImageRect(bild, Rect.fromLTWH(0, 0, bild.width.toDouble(), bild.height.toDouble()), ziel, Paint()..filterQuality = FilterQuality.medium);
    final klein = await auf.endRecording().toImage(280, 210);
    final png = await klein.toByteData(format: ui.ImageByteFormat.png);
    klein.dispose();
    if (png != null) meta.beschattungsbild(a.id, base64Encode(png.buffer.asUint8List()));
  }

  @override
  Widget build(BuildContext context) => AkteThema(
    akte: 'strasse',
    child: Builder(
      builder: (context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          // Auf der Straße und an der Wand fragen die Seiten selbst nach.
          if (!didPop && _teil != _Teil.strasse) _raus();
        },
        child: FutureBuilder(
          future: _geladen,
          builder: (context, snap) {
            final l = L.of(context);
            final alle = snap.data?.$1 ?? const <Beschattungsauftrag>[];
            final a = alle.where((a) => a.id == widget.id).firstOrNull;
            if (a == null) {
              return Scaffold(
                backgroundColor: MFarben.von(context).grund,
                body: MRahmen(
                  aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _raus)],
                  child: Text(snap.hasError || snap.hasData ? l.beschattung_fehler : l.beschattung_laedt, style: MSchrift.von(context).leise),
                ),
              );
            }
            Widget strasse({required bool wartet}) => StrassenSpiel(
              key: ValueKey(_versuch),
              auftrag: a,
              daten: (i) => snap.data!.$2[i],
              wartet: wartet,
              stimmen: _stimmen,
              onFertig: (b) => setState(() {
                _bilanz = b;
                _teil = _Teil.wand;
              }),
              onRaus: () => setState(() {
                _versuch++;
                _teil = _Teil.bereit;
              }),
            );
            if (_teil == _Teil.strasse) return Dahinter(welt: strasse(wartet: false));
            final seite = KapitelMusik(
              akte: 'haelfte',
              szene: _teil == _Teil.wand ? Kapitelszene.raetsel : Kapitelszene.gespraech,
              child: MKulisse(
                akte: 'strasse',
                bild: (a.nr - 1) % 4 + 1,
                offen: _teil == _Teil.wand ? 0.15 : 0.5,
                child: Scaffold(backgroundColor: MFarben.von(context).grund, body: _seite(context, a, alle)),
              ),
            );
            return Schonung.an && _davor ? Dahinter(welt: strasse(wartet: true), davor: seite) : seite;
          },
        ),
      ),
    ),
  );

  Widget _seite(BuildContext context, Beschattungsauftrag a, List<Beschattungsauftrag> alle) {
    final l = L.of(context), marke = '${l.beschattung_nr(a.nr)}  ·  ${a.titel}';
    return switch (_teil) {
      _Teil.anfang => Szenengespraech(key: const ValueKey('anfang'), zeilen: _gesagt(a.anfang), leute: a.leute, ich: detektivAussehen(context.read<MetaStore>()), marke: marke, stimmen: _stimmen, onFertig: () => _geh(_Teil.bereit), onZurueck: _raus),
      _Teil.bereit || _Teil.strasse => _bereit(context, a),
      _Teil.wand => Fotowand(
        auftrag: a,
        aufnahmen: _bilanz!.aufnahmen,
        onFertig: (anhieb) {
          _anhieb = anhieb;
          a.wahl.isEmpty ? _geh(_Teil.folge) : _geh(_Teil.wahl);
        },
      ),
      _Teil.wahl => MFilmszene(
        marke: marke,
        textBreite: 940,
        figuren: _auftraggeber(context, a),
        text: Text(a.wahlFrage!, style: MRohSchrift.erzaehler.copyWith(color: MFarben.von(context).papier, fontSize: MRahmen.doppelseite(context) ? 28 : 22, height: 1.35)),
        aktionen: [
          for (final (i, w) in a.wahl.indexed) Antwortbalken(key: ValueKey('wahl-$i'), nummer: i + 1, text: w.text, onTap: () => _beschliesse(a, w)),
        ],
      ),
      _Teil.folge => switch (_schluss(a)) {
        [] => _ErgebnisSprung(() => _fertig(a)),
        final zeilen => Szenengespraech(key: const ValueKey('folge'), zeilen: zeilen, leute: a.leute, ich: detektivAussehen(context.read<MetaStore>()), marke: marke, stimmen: _stimmen, onFertig: () => _fertig(a)),
      },
      _Teil.ergebnis => _danach(context, a, alle.where((x) => x.nr == a.nr + 1).firstOrNull),
    };
  }

  Widget? _auftraggeber(BuildContext context, Beschattungsauftrag a) {
    final wer = a.anfang.map((z) => z.wer).where((w) => w != 'marlies' && a.leute.containsKey(w)).firstOrNull;
    if (wer == null) return null;
    return Filmpaar(gegenueber: a.leute[wer]!.look, wer: wer, ich: detektivAussehen(context.read<MetaStore>()), ersterHell: true, zweiterHell: true);
  }

  Widget _bereit(BuildContext context, Beschattungsauftrag a) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    final stand = context.watch<MetaStore>().beschattung(a.id);
    final ziel = a.abschnitte.first.ziel;
    return MLaufstart(
      onLos: _los,
      pfeile: false,
      child: MRahmen(
        marke: '${l.beschattung_titel}  ·  ${l.beschattung_nr(a.nr)}',
        titel: a.titel,
        untertitel: a.untertitel,
        aktionen: [
          MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _raus),
          MKnopf(key: const ValueKey('los'), text: l.beschattung_los, icon: Icons.directions_walk_rounded, ganzeWorte: true, taste: 'E', onPressed: _los),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ExcludeSemantics(child: LebendesPortrait(look: ziel.look, size: 132, kante: f.akzent, accent: f.akzent)),
                const SizedBox(width: MMass.s16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ziel.name, style: t.zwischentitel.copyWith(color: f.akzentHell)),
                      const SizedBox(height: MMass.s4),
                      Text(a.woran, style: t.text.copyWith(fontSize: 18, height: 1.45)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: MMass.s16),
            BeschattungsSterne([for (final s in const [1, 2, 4]) stand & s != 0]),
            const SizedBox(height: MMass.s24),
            Text(l.beschattung_hilfe_titel, style: t.zwischentitel),
            const SizedBox(height: MMass.s8),
            for (final (icon, text) in [
              (Icons.social_distance_rounded, l.beschattung_hilfe_abstand),
              (Icons.newspaper_rounded, l.beschattung_hilfe_tarnung),
              (Icons.photo_camera_rounded, l.beschattung_hilfe_kamera),
              (Icons.checkroom_rounded, l.beschattung_hilfe_mantel),
              (Icons.contact_support_rounded, l.beschattung_hilfe_fragen),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: MMass.s8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 22, color: f.akzentHell),
                    const SizedBox(width: MMass.s12),
                    Expanded(child: Text(text, style: t.text)),
                  ],
                ),
              ),
            const SizedBox(height: MMass.s16),
          ],
        ),
      ),
    );
  }

  Widget _danach(BuildContext context, Beschattungsauftrag a, Beschattungsauftrag? naechster) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context), e = _ergebnis!, bilder = _bilanz!.aufnahmen;
    return MRahmen(
      marke: '${l.beschattung_titel}  ·  ${l.beschattung_nr(a.nr)}',
      titel: l.beschattung_ergebnis,
      untertitel: a.titel,
      aktionen: [
        MKnopf(text: l.beschattung_alle, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: _raus),
        MKnopf(text: l.beschattung_nochmal, art: naechster == null ? MKnopfArt.haupt : MKnopfArt.leise, icon: Icons.replay_rounded, onPressed: _los),
        if (naechster != null) MKnopf(text: l.beschattung_naechster, icon: Icons.directions_walk_rounded, ganzeWorte: true, onPressed: () => context.pushReplacement(Routes.beschattungVon(naechster.id))),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BeschattungsSterne(
            [e.bilder, e.unauffaellig, e.richtig],
            naeher: [
              l.beschattung_stern_fehlt([for (final w in a.wichtige) if (!bilder.any((x) => x.augenblicke.containsKey(w.id))) l.common_zitat(w.name)].join(', ')),
              l.beschattung_stern_gestutzt(_bilanz!.stutzer, _bilanz!.fehler),
              null,
            ],
          ),
          if (_gruen case final n?) ...[
            const SizedBox(height: MMass.s16),
            Text(n == 1 ? l.beschattung_gruen_eins : l.beschattung_gruen(n), style: t.text.copyWith(color: f.akzentHell, fontSize: 18, height: 1.45)),
          ],
          if (bilder.isNotEmpty) ...[
            const SizedBox(height: MMass.s24),
            Text(l.beschattung_album, style: t.zwischentitel),
            const SizedBox(height: MMass.s12),
            Wrap(
              spacing: MMass.s12,
              runSpacing: MMass.s12,
              children: [
                for (final x in bilder)
                  Semantics(
                    button: true,
                    selected: identical(x, _album),
                    child: InkWell(
                      key: ValueKey('album-${x.nr}'),
                      onTap: () => unawaited(_insAlbum(a, x)),
                      child: Abzug(x, breite: !MRahmen.doppelseite(context) ? 150 : (bilder.length <= 3 ? 270 : 200), gewaehlt: identical(x, _album)),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: MMass.s16),
        ],
      ),
    );
  }
}

/// Ohne Schlussszene geht es gleich zum Ergebnis.
class _ErgebnisSprung extends StatefulWidget {
  const _ErgebnisSprung(this.weiter);
  final VoidCallback weiter;

  @override
  State<_ErgebnisSprung> createState() => _ErgebnisSprungState();
}

class _ErgebnisSprungState extends State<_ErgebnisSprung> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.weiter());
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Wofür es die drei Sterne gibt.
class BeschattungsSterne extends StatelessWidget {
  const BeschattungsSterne(this.da, {super.key, this.naeher = const [null, null, null]});
  final List<bool> da;

  /// Was zu einem Stern noch gefehlt hat.
  final List<String?> naeher;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context), t = MSchrift.von(context), f = MFarben.von(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, text) in [l.beschattung_stern_bilder, l.beschattung_stern_unauffaellig, l.beschattung_stern_richtig].indexed)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(da[i] ? Icons.star_rounded : Icons.star_outline_rounded, color: da[i] ? f.akzentHell : f.papierLeise, size: 26),
                const SizedBox(width: MMass.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(text, style: da[i] ? t.text : t.text.copyWith(color: f.papierLeise)),
                      if (!da[i]) if (naeher[i] case final n?) Text(n, style: t.leise.copyWith(color: f.akzentHell)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
