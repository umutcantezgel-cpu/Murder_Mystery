import 'dart:math' as math;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../game/detektiv_look.dart';
import '../klang/klang.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/sprache.dart';
import '../stil/mappe/online_bausteine.dart' show MOnlineSilhouette;
import '../stil/stil.dart';
import 'daten.dart';
import 'datei_knopf.dart';
import 'erzaehlerakte_druck.dart';
import 'party_stil.dart';
import 'personenkachel.dart';
import 'sitzung.dart';

/// Wie die übrigen Partybildschirme deutsch, auch ohne Lokalisierung im Baum.
L get _de => oberflaeche;

/// Erzählerakte (Finale Schlosskeller, A-063): Hintergründe aller Figuren und
/// ihr Beziehungsnetz, nur für die Person, die erzählt. Pfadgleich; die Akte
/// kommt lokal aus der Akte des Geräts ([PartyDaten.erzaehlerakteFuer]), online
/// garantiert die Inhaltskennung dieselbe Fassung. Nie übertragen.
///
/// Sichtbar nur dem Erzähler-Platz: reihum über die Rollenphase
/// ([ErzaehlerakteEintrag], „Gib das Gerät an …“) und das offene Erzählerpult,
/// am Erzähler-Handy und online auf dem Erzähler-Sitz. Nie im Solo, nie dem
/// Detektiv, einer Rolle oder der Assistenz, nie ab dem Finale
/// ([PartySitzung.erzaehlerakteSichtbar]). Nur in der offenen Akte
/// ([ErzaehlerakteSeite]) gibt es sie auch „Als PDF“, in derselben Fassung.
///
/// Zwei Reiter:
/// - „Figuren“: erst die besetzten, dann die ohne Spieler, danach Herr
///   Schneider und der Detektiv. Je Figur aufklappbar Hintergrund, Bindungen
///   (öffentlich und heimlich als Chips), Verhältnis zu Herrn Schneider, Motiv,
///   Geheimnis, Nebendelikt, Loyalität, Ziele und Stimme.
/// - „Netz“: ein Ring mit Herrn Schneider in der Mitte; öffentliche Kanten
///   durchgezogen, heimliche gestrichelt. Ein Tipp auf eine Figur hebt ihre
///   Bindungen hervor.
class ErzaehlerakteAnsicht extends StatefulWidget {
  const ErzaehlerakteAnsicht({super.key, required this.daten, required this.besetzt, required this.einfluss, this.spieler, this.reiter = 0, this.aktionen = const []});

  final PartyDaten daten;

  /// Spielt der Abend „Dein Moment“? Dann stehen die Sterne als Ziele, sonst die
  /// Ziele des Kanons ([PartyDaten.erzaehlerakteFuer]).
  final bool einfluss;

  /// Besetzte Figuren des Abends in Besetzungsreihenfolge.
  final List<String> besetzt;

  /// Name dessen, der eine Figur spielt (`null` oder leer: keiner bekannt).
  final String? Function(String figur)? spieler;

  /// Reiter zu Beginn: 0 Figuren, 1 Netz.
  final int reiter;

  /// Knöpfe der Seite.
  final List<Widget> aktionen;

  @override
  State<ErzaehlerakteAnsicht> createState() => _ErzaehlerakteAnsichtState();
}

class _ErzaehlerakteAnsichtState extends State<ErzaehlerakteAnsicht> {
  late int _reiter = widget.reiter;

  /// Schmal: welche Figuren aufgeklappt sind.
  final Set<String> _offen = {};

  /// Breit: wessen Blatt rechts liegt.
  String? _gewaehlt;

  /// Im Netz hervorgehoben.
  String? _knoten;

  void _waehle(String? id) => setState(() => _knoten = id == _knoten ? null : id);

  @override
  Widget build(BuildContext context) {
    final d = widget.daten;
    final akte = d.erzaehlerakteFuer(einfluss: widget.einfluss);
    if (akte == null) return const SizedBox.shrink();
    final breit = MRahmen.doppelseite(context);
    final leiste = MReiterleiste(
      key: const ValueKey('erzaehlerakte-reiter'),
      reiter: [_de.erzaehlerakte_reiter_figuren, _de.erzaehlerakte_reiter_netz],
      gewaehlt: _reiter,
      onWahl: (i) => setState(() => _reiter = i),
    );
    final figuren = _reiter == 0;
    final liste = figuren ? _figuren(context, d, akte, breit) : _netz(context, d, akte);
    final ring = _NetzRing(daten: d, akte: akte, besetzt: widget.besetzt.toSet(), wahl: _knoten, onWahl: _waehle);
    return MRahmen(
      marke: _ui(d, 'ui.druck.akte.nur'),
      titel: _de.erzaehlerakte_titel,
      aktionen: widget.aktionen,
      scroll: breit && figuren,
      linkeSpalte: breit
          ? Column(
              key: ValueKey(figuren ? 'erzaehlerakte-figuren' : 'erzaehlerakte-netz'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [leiste, const SizedBox(height: MMass.s24), ...liste],
            )
          : null,
      child: breit
          ? (figuren ? _lesen(context, d, akte) : ring)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                leiste,
                const SizedBox(height: MMass.s16),
                Expanded(
                  child: ListView(
                    key: ValueKey(figuren ? 'erzaehlerakte-figuren' : 'erzaehlerakte-netz'),
                    padding: const EdgeInsets.only(bottom: MMass.s24),
                    children: [
                      if (!figuren) ...[
                        LayoutBuilder(builder: (context, box) => SizedBox(height: math.min(box.maxWidth, 620), child: ring)),
                        const SizedBox(height: MMass.s16),
                      ],
                      ...liste,
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  /// Alle Personen der Akte, erst wer heute am Tisch sitzt.
  List<Widget> _figuren(BuildContext context, PartyDaten d, Erzaehlerakte akte, bool breit) {
    final besetzt = widget.besetzt.toSet();
    final reihe = _reihe(d, akte);
    final wahl = _gewaehlt ?? _erste(d, akte);
    Widget figur(ErzaehlerakteFigur f) => _FigurZeile(
          key: ValueKey('akte-figur-${f.figur}'),
          look: _look(d, f.figur),
          farbe: _farbe(d, f.figur),
          nr: reihe.indexOf(f.figur) + 1,
          name: f.name,
          rolle: f.rolle,
          spieler: widget.spieler?.call(f.figur),
          gewaehlt: breit && f.figur == wahl,
          offen: breit ? null : _offen.contains(f.figur),
          inhalt: () => _figurInhalt(d, akte, f),
          onTap: () => setState(() {
            if (breit) {
              _gewaehlt = f.figur;
            } else if (!_offen.remove(f.figur)) {
              _offen.add(f.figur);
            }
          }),
        );
    Widget person(ErzaehlerakteBlatt blatt, {required String name, String? rolle, LookDef? look}) => breit
        ? _FigurZeile(
            key: ValueKey('akte-blatt-${blatt.person}'),
            look: look,
            name: name,
            rolle: rolle ?? '',
            gewaehlt: blatt.person == wahl,
            onTap: () => setState(() => _gewaehlt = blatt.person),
          )
        : _Blatt(key: ValueKey('akte-blatt-${blatt.person}'), titel: rolle, kinder: _blattInhalt(d, akte, blatt));
    final mit = [for (final id in reihe) if (besetzt.contains(id)) akte.figur(id)!];
    final ohne = [for (final id in reihe) if (!besetzt.contains(id)) akte.figur(id)!];
    return [
      if (akte.einleitung.isNotEmpty)
        Padding(padding: const EdgeInsets.only(bottom: MMass.s24), child: Text(akte.einleitung, style: breit ? context.schrift.leise : context.schrift.text)),
      if (mit.isNotEmpty) ...[
        _Kopf(_ui(d, 'ui.druck.akte.besetzt'), key: const ValueKey('akte-besetzt')),
        for (final f in mit) figur(f),
      ],
      if (ohne.isNotEmpty) ...[
        _Kopf(_ui(d, 'ui.druck.akte.ohne'), key: const ValueKey('akte-ohne')),
        for (final f in ohne) figur(f),
      ],
      _Kopf(akte.schneider.name ?? ''),
      person(akte.schneider, name: akte.schneider.name ?? '', rolle: akte.schneider.rolle, look: _look(d, akte.schneider.person)),
      _Kopf(_ui(d, 'ui.druck.akte.detektiv')),
      person(akte.detektiv, name: _ui(d, 'ui.druck.akte.detektiv'), look: _detektiv(d, akte)),
    ];
  }

  /// Das Blatt der gewählten Person, breit rechts neben der Liste.
  Widget _lesen(BuildContext context, PartyDaten d, Erzaehlerakte akte) {
    final wahl = _gewaehlt ?? _erste(d, akte) ?? '';
    final f = akte.figur(wahl);
    final blatt = wahl == akte.schneider.person ? akte.schneider : akte.detektiv;
    final look = f != null || blatt == akte.schneider ? _look(d, wahl) : _detektiv(d, akte);
    final name = f?.name ?? (blatt == akte.schneider ? blatt.name ?? '' : _ui(d, 'ui.druck.akte.detektiv'));
    final kinder = f != null ? _figurInhalt(d, akte, f) : _blattInhalt(d, akte, blatt);
    return KeyedSubtree(
      key: ValueKey('akte-lesen-$wahl'),
      child: look == null
          ? _Blatt(titel: name, kinder: kinder)
          : Personentafel(
              look: look,
              farbe: _farbe(d, wahl),
              name: name,
              dazu: f?.rolle ?? blatt.rolle,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: kinder),
            ),
    );
  }

  String? _erste(PartyDaten d, Erzaehlerakte akte) {
    final reihe = _reihe(d, akte);
    return reihe.where(widget.besetzt.contains).firstOrNull ?? reihe.firstOrNull;
  }

  /// Was zum Ring gehört: Legende, Bindungen der gewählten Person, alle Namen mit Nummer.
  List<Widget> _netz(BuildContext context, PartyDaten d, Erzaehlerakte akte) {
    final besetzt = widget.besetzt.toSet();
    final wahl = _knoten;
    final kanten = wahl == null ? const <NetzKante>[] : akte.kantenVon(wahl);
    return [
      Text(_ui(d, 'ui.druck.akte.netz.hinweis', {'opfer': akte.schneider.name ?? ''}), style: context.schrift.leise),
      const SizedBox(height: MMass.s12),
      _Legende(daten: d),
      const SizedBox(height: MMass.s16),
      if (wahl == null) ...[Text(_de.erzaehlerakte_netz_tipp, style: context.schrift.text), const SizedBox(height: MMass.s12)],
      if (wahl != null) ...[
        Row(
          children: [
            Expanded(child: MGanzeWorte(_knotenName(d, akte, wahl), stil: context.schrift.titel.copyWith(fontSize: 30, height: 1.08))),
            MKnopf(key: const ValueKey('netz-alle'), text: _de.erzaehlerakte_netz_alle, art: MKnopfArt.leise, onPressed: () => _waehle(null)),
          ],
        ),
        const SizedBox(height: MMass.s8),
        if (kanten.isNotEmpty) _Bindungen(daten: d, akte: akte, figur: wahl, legende: false),
        const SizedBox(height: MMass.s16),
      ],
      // Die Nummern des Rings: je Figur eine Zeile, antippbar wie der Ring.
      for (final (i, id) in _reihe(d, akte).indexed)
        InkWell(
          key: ValueKey('netz-zeile-$id'),
          onTap: () => _waehle(id),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: MMass.tippflaeche),
            child: Row(
              children: [
                SizedBox(width: 32, child: Text('${i + 1}', style: context.schrift.zwischentitel.copyWith(color: context.farben.akzent))),
                Expanded(
                  child: Text(
                    _knotenName(d, akte, id),
                    style: (besetzt.contains(id) ? context.schrift.text : context.schrift.leise).copyWith(color: id == wahl ? context.farben.akzentHell : null),
                  ),
                ),
                Text('${akte.kantenVon(id).length}', style: context.schrift.leise),
              ],
            ),
          ),
        ),
    ];
  }
}

/// Alle Figuren der Akte in Besetzungsreihenfolge; ihr Platz ist ihre Nummer.
List<String> _reihe(PartyDaten d, Erzaehlerakte akte) => [for (final r in d.texte.besetzung.reihenfolge) if (akte.figur(r) != null) r];

LookDef? _detektiv(PartyDaten d, Erzaehlerakte akte) {
  final f = d.kanon.figur(akte.detektiv.person);
  return f == null ? null : detektivLook(f, 'w');
}

/// Text der Oberfläche aus den Bausteinen der Akte (`ui.druck.akte.*`, wie im Druck).
String _ui(PartyDaten d, String kennung, [Map<String, String> werte = const {}]) {
  var t = d.texte.baustein(kennung);
  for (final e in werte.entries) {
    t = t.replaceAll('{${e.key}}', e.value);
  }
  return t;
}

/// Anzeigename eines Knotens im Netz (Figur oder Herr Schneider).
String _knotenName(PartyDaten d, Erzaehlerakte akte, String id) =>
    id == akte.schneider.person ? (akte.schneider.name ?? id) : (d.kanon.figur(id)?['name'] as String? ?? id);

Color? _farbe(PartyDaten d, String id) {
  final code = d.kanon.figur(id)?['colorCode'];
  if (code is String && RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(code)) return Color(int.parse(code.substring(1), radix: 16) | 0xFF000000);
  return null;
}

LookDef? _look(PartyDaten d, String id) {
  try {
    final f = d.kanon.figur(id);
    return f == null ? null : LookDef.fromJson(renderLook(f));
  } catch (_) {
    return null;
  }
}

// ------------------------------------------------------------------- Figuren

class _Kopf extends StatelessWidget {
  const _Kopf(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(top: MMass.s8), child: Abschnittstitel(text));
}

/// Eine Figur der Akte: Büste, Nummer, Name, Rolle und wer sie spielt. Schmal klappt sie auf
/// ([offen]) und zeigt [inhalt] darunter; breit steht er rechts daneben.
class _FigurZeile extends StatelessWidget {
  const _FigurZeile({
    super.key,
    required this.look,
    required this.name,
    this.farbe,
    this.nr,
    this.rolle = '',
    this.spieler,
    this.gewaehlt = false,
    this.offen,
    this.inhalt,
    required this.onTap,
  });

  final LookDef? look;
  final String name;
  final Color? farbe;
  final int? nr;
  final String rolle;
  final String? spieler;
  final bool gewaehlt;
  final bool? offen;
  final List<Widget> Function()? inhalt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    final licht = farbe ?? f.akzent;
    final wer = spieler?.trim() ?? '';
    final auf = offen ?? false;
    return Padding(
      padding: const EdgeInsets.only(bottom: MMass.s8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: gewaehlt ? Color.lerp(f.flaeche, licht, 0.35) : f.flaeche.withValues(alpha: 0.88),
          border: Border(left: BorderSide(color: gewaehlt || auf ? f.signal : licht.withValues(alpha: 0.7), width: 5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              button: true,
              selected: gewaehlt,
              expanded: offen,
              child: MTipp(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: switch (look) {
                          final l? => MPortrait(look: l, groesse: 58, akzent: licht),
                          null => MOnlineSilhouette(groesse: 58, samen: nr ?? 3),
                        },
                      ),
                      const SizedBox(width: MMass.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            MGanzeWorte(nr == null ? name : '$nr · $name', stil: context.schrift.ueberschrift.copyWith(fontSize: 20, height: 1.1)),
                            if (rolle.isNotEmpty) Text(rolle, style: context.schrift.leise),
                            if (wer.isNotEmpty && wer != name) Text(_de.einstimmung_gespielt_von(wer), style: context.schrift.leise.copyWith(color: f.akzentHell)),
                          ],
                        ),
                      ),
                      if (offen != null) Icon(auf ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: f.akzent),
                    ],
                  ),
                ),
              ),
            ),
            if (auf)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: inhalt?.call() ?? const []),
              ),
          ],
        ),
      ),
    );
  }
}

/// Eine Tafel ohne Büste: Herr Schneider und schmal auch der Detektiv.
class _Blatt extends StatelessWidget {
  const _Blatt({super.key, this.titel, required this.kinder});

  final String? titel;
  final List<Widget> kinder;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: MMass.s12),
        child: MBlatt(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [if (titel case final t? when t.isNotEmpty) Text(t, style: context.schrift.leise), ...kinder],
          ),
        ),
      );
}

/// Alle Abschnitte einer Figur.
List<Widget> _figurInhalt(PartyDaten d, Erzaehlerakte akte, ErzaehlerakteFigur f) => [
      if (f.alltag.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.alltag'), [_text(f.alltag)]),
      _abschnitt(_ui(d, 'ui.druck.akte.hintergrund'), [_text(f.hintergrund)]),
      _abschnitt(_ui(d, 'ui.druck.akte.bindungen'), [_Bindungen(daten: d, akte: akte, figur: f.figur)]),
      if (f.zuSchneider.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.zu_schneider'), [_text(f.zuSchneider)]),
      if (f.motiv case final m? when m.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.motiv'), [_text(m)]),
      if (f.geheimnis case final g? when g.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.geheimnis'), [_text(g)]),
      if (f.nebendelikt case final n? when n.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.nebendelikt'), [_text(n)]),
      if (f.loyalitaet case final l?)
        _abschnitt(_ui(d, 'ui.druck.akte.loyalitaet'), [
          Text(_ui(d, 'ui.druck.akte.loyalitaet.zu', {'name': _knotenName(d, akte, l.zu)}), style: MPapierSchrift.ueberschrift.copyWith(fontSize: 18)),
          if (l.grund.isNotEmpty) _text(l.grund),
        ]),
      if (f.ziele.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.ziele'), [for (final z in f.ziele) Strichpunkt(z.text)]),
      if (f.stimme.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.stimme'), [for (final p in f.stimme) Strichpunkt(p)]),
    ];

/// Herr Schneider oder der Detektiv: Hintergrund, Bindungen und Stimme.
List<Widget> _blattInhalt(PartyDaten d, Erzaehlerakte akte, ErzaehlerakteBlatt blatt) => [
      _abschnitt(_ui(d, 'ui.druck.akte.hintergrund'), [_text(blatt.hintergrund)]),
      if (akte.kantenVon(blatt.person).isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.bindungen'), [_Bindungen(daten: d, akte: akte, figur: blatt.person)]),
      if (blatt.stimme.isNotEmpty) _abschnitt(_ui(d, 'ui.druck.akte.stimme'), [for (final p in blatt.stimme) Strichpunkt(p)]),
    ];

Widget _abschnitt(String titel, List<Widget> kinder) => Padding(
      padding: const EdgeInsets.only(top: MMass.s12, bottom: MMass.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [Text(titel, style: MPapierSchrift.marke), const SizedBox(height: 2), ...kinder],
      ),
    );

Widget _text(String t) => Text(t, style: MPapierSchrift.text);

/// Die Bindungen eines Knotens als Chips: öffentlich im Akzent, heimlich in
/// Rot mit Schloss; der Text der Kante steht im Tooltip und darunter.
class _Bindungen extends StatelessWidget {
  const _Bindungen({required this.daten, required this.akte, required this.figur, this.legende = true});

  final PartyDaten daten;
  final Erzaehlerakte akte;
  final String figur;
  final bool legende;

  @override
  Widget build(BuildContext context) {
    final d = daten;
    final kanten = akte.kantenVon(figur);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final k in kanten)
          Padding(
            padding: const EdgeInsets.only(bottom: MMass.s8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Tooltip(
                  message: k.oeffentlich ? _ui(d, 'ui.druck.akte.netz.oeffentlich') : _ui(d, 'ui.druck.akte.netz.heimlich'),
                  child: MChip(
                    _ui(d, 'ui.druck.akte.legende.mitte', {'name': _knotenName(d, akte, k.anderer(figur)), 'art': _ui(d, 'ui.druck.akte.art.${k.art}')}),
                    key: ValueKey('bindung-$figur-${k.anderer(figur)}-${k.sichtbar}'),
                    icon: k.oeffentlich ? Icons.people_outline_rounded : Icons.lock_outline_rounded,
                    farbe: k.oeffentlich ? MRoh.tinteBlau : MRoh.stempelRot,
                    gefuellt: !k.oeffentlich,
                  ),
                ),
                if (k.text.isNotEmpty)
                  Padding(padding: const EdgeInsets.only(top: 2, left: 4), child: Text(k.text, style: MPapierSchrift.leise)),
              ],
            ),
          ),
        if (legende) _Legende(daten: d),
      ],
    );
  }
}

// ---------------------------------------------------------------------- Netz

/// Der Ring aller Figuren um Herrn Schneider mit ihren Bindungen.
class _NetzRing extends StatelessWidget {
  const _NetzRing({required this.daten, required this.akte, required this.besetzt, required this.wahl, required this.onWahl});

  final PartyDaten daten;
  final Erzaehlerakte akte;
  final Set<String> besetzt;
  final String? wahl;
  final ValueChanged<String> onWahl;

  @override
  Widget build(BuildContext context) {
    final d = daten;
    final reihe = _reihe(d, akte);
    final mitte = akte.schneider.person;
    final kanten = wahl == null ? const <NetzKante>[] : akte.kantenVon(wahl!);
    return LayoutBuilder(
      builder: (context, box) {
        final seite = math.min(math.min(box.maxWidth, box.maxHeight), 760.0);
        final knoten = (seite * 0.135).clamp(40.0, 84.0);
        final radius = seite / 2 - knoten / 2 - 4;
        final zentrum = Offset(seite / 2, seite / 2);
        final orte = <String, Offset>{
          mitte: zentrum,
          for (final (i, id) in reihe.indexed) id: zentrum + Offset.fromDirection(-math.pi / 2 + 2 * math.pi * i / reihe.length, radius),
        };
        return Center(
          child: SizedBox(
            key: const ValueKey('netz-ring'),
            width: seite,
            height: seite,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: NetzMaler(kanten: akte.netz, orte: orte, wahl: wahl)),
                ),
                for (final MapEntry(key: id, value: o) in orte.entries)
                  Positioned(
                    left: o.dx - (id == mitte ? knoten * 0.6 : knoten / 2),
                    top: o.dy - (id == mitte ? knoten * 0.6 : knoten / 2),
                    width: id == mitte ? knoten * 1.2 : knoten,
                    height: id == mitte ? knoten * 1.2 : knoten,
                    child: _Knoten(
                      key: ValueKey('netz-knoten-$id'),
                      nr: id == mitte ? null : reihe.indexOf(id) + 1,
                      look: _look(d, id),
                      semantik: _de.erzaehlerakte_figur_semantik(_knotenName(d, akte, id), akte.kantenVon(id).length),
                      farbe: id == mitte ? MRoh.papier : (_farbe(d, id) ?? context.farben.akzent),
                      besetzt: id == mitte || besetzt.contains(id),
                      matt: wahl != null && id != wahl && !kanten.any((k) => k.beruehrt(id)),
                      gewaehlt: id == wahl,
                      onTap: () => onWahl(id),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Ein Knoten im Ring: die Büste im Licht ihrer Farbe mit ihrer Nummer; wer heute nicht am
/// Tisch sitzt, ist blasser. In der Mitte Herr Schneider.
class _Knoten extends StatelessWidget {
  const _Knoten({
    super.key,
    required this.nr,
    required this.look,
    required this.semantik,
    required this.farbe,
    required this.besetzt,
    required this.gewaehlt,
    required this.matt,
    required this.onTap,
  });

  final int? nr;
  final LookDef? look;
  final String semantik;
  final Color farbe;
  final bool besetzt, gewaehlt, matt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = context.farben;
    return Semantics(
      button: true,
      selected: gewaehlt,
      label: semantik,
      excludeSemantics: true,
      onTap: onTap,
      child: MTipp(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: f.flaeche,
                  border: Border.all(color: gewaehlt ? f.signal : farbe, width: gewaehlt ? 4 : 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: AnimatedOpacity(
                    duration: MBewegung.schnell(context),
                    opacity: matt ? 0.35 : (besetzt ? 1 : 0.6),
                    child: switch (look) {
                      final l? => MPortrait(look: l, groesse: box.maxWidth - 8, kreis: true, rahmen: false, akzent: farbe),
                      null => Icon(Icons.person_rounded, color: farbe, size: box.maxWidth * 0.62),
                    },
                  ),
                ),
              ),
              if (nr case final n?)
                Positioned(
                  right: -4,
                  bottom: -2,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    color: gewaehlt ? f.signal : f.grund,
                    child: Text('$n', textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: context.schrift.zwischentitel.copyWith(fontSize: 13, height: 1.15)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Legende unter dem Ring: durchgezogen am Tisch bekannt, gestrichelt nur dem Erzähler.
class _Legende extends StatelessWidget {
  const _Legende({required this.daten});

  final PartyDaten daten;

  @override
  Widget build(BuildContext context) {
    Widget zeile(bool oeffentlich, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 36,
              height: 12,
              child: CustomPaint(painter: _LinienProbe(oeffentlich: oeffentlich)),
            ),
            const SizedBox(width: MMass.s8),
            Flexible(child: Text(text, style: MPapierSchrift.leise)),
          ],
        );
    return Wrap(
      spacing: MMass.s16,
      runSpacing: MMass.s4,
      children: [
        zeile(true, _ui(daten, 'ui.druck.akte.netz.oeffentlich')),
        zeile(false, _ui(daten, 'ui.druck.akte.netz.heimlich')),
      ],
    );
  }
}

class _LinienProbe extends CustomPainter {
  const _LinienProbe({required this.oeffentlich});

  final bool oeffentlich;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    NetzMaler.linie(canvas, Offset(0, y), Offset(size.width, y), NetzMaler.stift(oeffentlich, 1), gestrichelt: !oeffentlich);
  }

  @override
  bool shouldRepaint(covariant _LinienProbe alt) => alt.oeffentlich != oeffentlich;
}

/// Die Kanten des Netzes zwischen den Orten der Knoten: öffentlich
/// durchgezogen im Akzent, heimlich gestrichelt in Rot. Mit [wahl] treten
/// die Kanten dieses Knotens hervor, die übrigen verblassen.
class NetzMaler extends CustomPainter {
  const NetzMaler({required this.kanten, required this.orte, this.wahl});

  final List<NetzKante> kanten;
  final Map<String, Offset> orte;
  final String? wahl;

  /// Stift einer Kante: Farbe nach Sichtbarkeit, [deckkraft] für verblasste.
  static Paint stift(bool oeffentlich, double deckkraft) => Paint()
    ..color = (oeffentlich ? MRoh.tinteBlau : MRoh.stempelRot).withValues(alpha: deckkraft)
    ..strokeWidth = oeffentlich ? 1.6 : 1.8
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  /// Eine Linie, auf Wunsch gestrichelt (6 Punkte Strich, 5 Lücke).
  static void linie(Canvas canvas, Offset a, Offset b, Paint stift, {bool gestrichelt = false}) {
    if (!gestrichelt) {
      canvas.drawLine(a, b, stift);
      return;
    }
    final laenge = (b - a).distance;
    if (laenge == 0) return;
    final richtung = (b - a) / laenge;
    for (var t = 0.0; t < laenge; t += 11) {
      canvas.drawLine(a + richtung * t, a + richtung * math.min(t + 6, laenge), stift);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = wahl;
    void zeichne(NetzKante k, double deckkraft, {double dicker = 0}) {
      final a = orte[k.a], b = orte[k.b];
      if (a == null || b == null) return;
      final s = stift(k.oeffentlich, deckkraft)..strokeWidth += dicker;
      linie(canvas, a, b, s, gestrichelt: !k.oeffentlich);
    }

    if (w == null) {
      for (final k in kanten) {
        zeichne(k, 0.55);
      }
      return;
    }
    // Erst die verblassten, dann die Kanten der gewählten Figur obenauf.
    for (final k in kanten) {
      if (!k.beruehrt(w)) zeichne(k, 0.12);
    }
    for (final k in kanten) {
      if (k.beruehrt(w)) zeichne(k, 0.95, dicker: 1.2);
    }
  }

  @override
  bool shouldRepaint(covariant NetzMaler alt) => alt.wahl != wahl || !identical(alt.kanten, kanten) || !mapEquals(alt.orte, orte);
}

// ------------------------------------------------------------------ Zugang

/// Öffnet die Erzählerakte als ganze Seite über dem Abend. [wache] und
/// [erlaubt]: Ändert sich der Abend so, dass sie nicht mehr gilt (Finale, Sitz
/// gewechselt), schließt sie sich selbst. [einfluss]: Spielt der Abend „Dein
/// Moment“ (Sterne als Ziele)? [rollen]: Personenzahl des Abends für „Als PDF“.
Future<void> zeigeErzaehlerakte(
  BuildContext context, {
  required PartyDaten daten,
  required List<String> besetzt,
  required bool einfluss,
  int? rollen,
  String? Function(String figur)? spieler,
  Listenable? wache,
  bool Function()? erlaubt,
}) {
  Klang.instanz.spiele('blatt', laut: 0.7);
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => ErzaehlerakteSeite(daten: daten, besetzt: besetzt, einfluss: einfluss, rollen: rollen, spieler: spieler, wache: wache, erlaubt: erlaubt),
    ),
  );
}

/// Die Erzählerakte als eigene Seite mit „Schließen“. Mit der Personenzahl
/// [rollen] liegt daneben „Als PDF“: dieselbe Fassung wie angezeigt
/// ([einfluss]), für diese Personenzahl, ohne Fall-Code. Die Seite ist nur dem
/// Erzähler-Platz zugänglich ([erlaubt]); so auch die Datei.
class ErzaehlerakteSeite extends StatefulWidget {
  const ErzaehlerakteSeite({
    super.key,
    required this.daten,
    required this.besetzt,
    required this.einfluss,
    this.rollen,
    this.spieler,
    this.wache,
    this.erlaubt,
  });

  final PartyDaten daten;
  final List<String> besetzt;
  final bool einfluss;

  /// Personenzahl des Abends für „Als PDF“; ohne Angabe (oder außerhalb der
  /// Besetzung) gibt es den Knopf nicht.
  final int? rollen;
  final String? Function(String figur)? spieler;
  final Listenable? wache;
  final bool Function()? erlaubt;

  @override
  State<ErzaehlerakteSeite> createState() => _ErzaehlerakteSeiteState();
}

class _ErzaehlerakteSeiteState extends State<ErzaehlerakteSeite> {
  bool _zu = false;

  @override
  void initState() {
    super.initState();
    widget.wache?.addListener(_pruefe);
  }

  @override
  void dispose() {
    widget.wache?.removeListener(_pruefe);
    super.dispose();
  }

  void _pruefe() {
    if (_zu || !mounted || (widget.erlaubt?.call() ?? true)) return;
    _zu = true;
    Navigator.of(context).maybePop();
  }

  /// Personenzahl für „Als PDF“, wenn es die Akte gibt und die Zahl zur Besetzung passt.
  int? get _pdfRollen {
    final n = widget.rollen;
    final b = widget.daten.texte.besetzung;
    if (n == null || n < b.minRollen || n > b.maxRollen) return null;
    return widget.daten.erzaehlerakteFuer(einfluss: widget.einfluss) == null ? null : n;
  }

  /// Die Akte wie angezeigt als PDF; nur, solange die Seite gilt.
  Future<FertigeDatei> _pdf(int rollen) async {
    if (!(widget.erlaubt?.call() ?? true)) throw StateError('Die Erzählerakte gilt hier nicht mehr.');
    final k = await erzaehlerakteKontext(widget.daten, einfluss: widget.einfluss, rollen: rollen);
    return erzaehlerakteDatei(k ?? (throw StateError('Diese Akte hat keine Erzählerakte.')));
  }

  @override
  Widget build(BuildContext context) {
    final rollen = _pdfRollen;
    return Scaffold(
      key: const ValueKey('erzaehlerakte-seite'),
      backgroundColor: MFarben.von(context).grund,
      body: ErzaehlerakteAnsicht(
        daten: widget.daten,
        besetzt: widget.besetzt,
        einfluss: widget.einfluss,
        spieler: widget.spieler,
        aktionen: [
          MKnopf(
            key: const ValueKey('erzaehlerakte-schliessen'),
            text: _de.common_close,
            art: MKnopfArt.zweit,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          // Dieselbe Fassung als Datei, nur hier in der offenen Akte. Im Browser und in
          // der Android-App im engen Fuß nur „Herunterladen“/„Teilen“, damit die
          // Figurenliste bei 320 px bleibt.
          if (rollen != null)
            DateiKnopf(
              key: ValueKey('erzaehlerakte-pdf-${widget.einfluss}-$rollen'),
              text: _de.erzaehlerakte_pdf,
              datei: _ui(widget.daten, 'ui.druck.akte.titel'),
              kurz: true,
              icon: Icons.picture_as_pdf_rounded,
              bauen: () => _pdf(rollen),
            ),
        ],
      ),
    );
  }
}

/// Knopf „Erzählerakte“ für den Erzähler-Platz eines Abends an diesem Gerät
/// ([PartySitzung.erzaehlerakteSichtbar]); sonst nichts.
class ErzaehlerakteKnopf extends StatelessWidget {
  const ErzaehlerakteKnopf({super.key, required this.sitzung, this.art = MKnopfArt.zweit});

  final PartySitzung sitzung;
  final MKnopfArt art;

  @override
  Widget build(BuildContext context) {
    final s = sitzung;
    if (!s.erzaehlerakteSichtbar) return const SizedBox.shrink();
    return MKnopf(
      key: const ValueKey('erzaehlerakte-knopf'),
      text: _de.erzaehlerakte_titel,
      art: art,
      icon: Icons.folder_shared_outlined,
      onPressed: () => erzaehlerakteZeigen(context, s),
    );
  }
}

/// Öffnet die Erzählerakte des Abends [s]: besetzte Figuren und Namen am Tisch
/// aus der Sitzung; sie schließt sich, sobald sie nicht mehr gilt.
Future<void> erzaehlerakteZeigen(BuildContext context, PartySitzung s) => zeigeErzaehlerakte(
      context,
      daten: s.daten,
      besetzt: s.besetzt,
      einfluss: s.einfluss,
      rollen: s.einstellungen.rollen,
      spieler: (f) => s.solo ? null : s.namen[f],
      wache: s,
      erlaubt: () => s.erzaehlerakteSichtbar,
    );

/// Eintrag der Erzählerakte in der Rollenphase, wenn reihum ein Erzähler mit am
/// Tisch sitzt: wie bei den Dossiers erst „Gib das Gerät an …“, dann öffnet
/// „Ich bin …, zeig her“ die Akte. Danach ist der Bildschirm wieder neutral.
class ErzaehlerakteEintrag extends StatefulWidget {
  const ErzaehlerakteEintrag({super.key, required this.sitzung});

  final PartySitzung sitzung;

  @override
  State<ErzaehlerakteEintrag> createState() => _ErzaehlerakteEintragState();
}

class _ErzaehlerakteEintragState extends State<ErzaehlerakteEintrag> {
  bool _vorbereitet = false;

  PartySitzung get s => widget.sitzung;

  Future<void> _zeigen() async {
    Klang.instanz.spiele('siegel');
    setState(() => _vorbereitet = false);
    await erzaehlerakteZeigen(context, s);
  }

  @override
  Widget build(BuildContext context) {
    if (!s.erzaehlerakteSichtbar) return const SizedBox.shrink();
    final name = s.erzaehlerName;
    if (_vorbereitet) {
      return MBlatt(
        key: const ValueKey('erzaehlerakte-zwischenstufe'),
        art: PapierArt.telegramm,
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
        neigung: -0.006,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(child: MSiegel(kuerzel: AkteStil.fuer(s.daten.fall).sigel, farbe: context.farben.gefahr, groesse: 54)),
            const SizedBox(height: 16),
            Text(s.ui('ui.verdeckt.weitergeben', {'name': name}), style: MPapierSchrift.ueberschrift, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            MKnopf(key: const ValueKey('erzaehlerakte-zeigen'), text: s.ui('ui.verdeckt.frage', {'name': name}), onPressed: _zeigen),
            const SizedBox(height: 10),
            MKnopf(text: s.ui('ui.allgemein.zurueck'), art: MKnopfArt.zweit, onPressed: () => setState(() => _vorbereitet = false)),
          ],
        ),
      );
    }
    return Semantics(
      button: true,
      label: _de.erzaehlerakte_titel,
      hint: _de.erzaehlerakte_fuer(name),
      excludeSemantics: true,
      onTap: () => setState(() => _vorbereitet = true),
      child: MBlatt(
        key: const ValueKey('erzaehlerakte-eintrag'),
        art: PapierArt.notiz,
        klebestreifen: true,
        neigung: 0.004,
        samen: 31,
        onTap: () => setState(() => _vorbereitet = true),
        padding: const EdgeInsets.fromLTRB(40, 14, 16, 14),
        child: Row(
          children: [
            const Icon(Icons.folder_shared_outlined, color: MRoh.tinteBlau),
            const SizedBox(width: MMass.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_de.erzaehlerakte_titel, style: MPapierSchrift.ueberschrift.copyWith(fontSize: 18)),
                  Text(_de.erzaehlerakte_fuer(name), style: MPapierSchrift.leise),
                  Text(_de.erzaehlerakte_eintrag, style: MPapierSchrift.leise),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: MRoh.tinteLeise),
          ],
        ),
      ),
    );
  }
}
