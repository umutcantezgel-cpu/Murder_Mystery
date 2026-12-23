import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;
import 'package:mordakte_core/party_druck.dart' show KammerErzaehlerheft;
import 'package:mordakte_core/runden.dart' show RundenUhr;

import '../abend/online/gast_uhr.dart' show gastUhrTexte;
import '../l10n/lookup.dart';
import '../party/runden_uhr.dart';
import '../party/stimme.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import 'aufnahmen.dart';
import 'klang.dart';
import 'regie.dart';

/// Blatt auf der Druckmappe: öffnet das [KlangpultSeite] zum Abend auf Papier.
class KlangpultBlatt extends StatelessWidget {
  const KlangpultBlatt({super.key, required this.akte, required this.heft, required this.detektiv});

  final String akte;
  final KammerErzaehlerheft heft;

  /// `m` oder `w`: Der Auftrag spricht den Detektiv oder die Detektivin an.
  final String detektiv;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return MBlatt(
      art: PapierArt.notiz,
      neigung: 0.004,
      samen: 61,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.pult_titel, style: MPapierSchrift.ueberschrift),
          const SizedBox(height: MMass.s8),
          Text(l.pult_werbung, style: MPapierSchrift.text),
          const SizedBox(height: MMass.s12),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(
              key: const ValueKey('klangpult-oeffnen'),
              text: l.pult_oeffnen,
              art: MKnopfArt.zweit,
              icon: Icons.graphic_eq_rounded,
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AkteThema(akte: akte, child: KlangpultSeite(akte: akte, heft: heft, detektiv: detektiv)))),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ein Text, den die App vorlesen kann: Knopf, Kennung der Aufnahme, Wortlaut.
typedef Vortrag = ({String knopf, String kennung, String text});

/// Ein Schritt des Abends auf Papier: was dazu läuft und was sich vorlesen lässt.
class PultSchritt {
  const PultSchritt(this.titel, this.bild, {this.stich, this.hinweis, this.vortraege = const [], this.runde});

  final String titel;
  final Klangbild bild;
  final String? stich, hinweis;
  final List<Vortrag> vortraege;

  /// Nummer der Spielrunde, zu der die Rundenuhr gehört.
  final int? runde;
}

/// Die Schritte des Kammerspiels, wie sie das Erzählerheft vorgibt. Die Musik
/// folgt denselben Regeln wie im Abend am Bildschirm ([klangbildFuer]).
List<PultSchritt> pultSchritte(L l, String akte, KammerErzaehlerheft h, String detektiv) {
  Klangbild bild(PartyPhase p, [int runde = 0]) => klangbildFuer(AbendLage(akte: akte, phase: p, runde: runde));
  Vortrag v(String knopf, String kennung, String text) => (knopf: knopf, kennung: 'kammer.$kennung', text: text);
  final gespraech = bild(PartyPhase.gespraeche);
  final ruhig = Klangbild(musik: gespraech.musik, pegel: 0.75, atmosphaere: gespraech.atmosphaere, pausen: true);
  // Die letzte Runde drängt, aber eine halbe Stunde lang reden alle dabei: leiser und mit Pausen.
  final akteMusik = bild(PartyPhase.gruppenwahl, 3);
  final letzte = Klangbild(musik: akteMusik.musik, zweispurig: akteMusik.zweispurig, pegel: 0.55, spannung: 0.6, atmosphaere: akteMusik.atmosphaere, pausen: true);
  final karte = [for (final (i, x) in h.lageplanFuehrung.indexed) if (x.vorlesen) (i, x)];
  return [
    PultSchritt(l.pult_ankommen, ruhig),
    PultSchritt(l.pult_ablauf, bild(PartyPhase.rollen), vortraege: [v(l.vorleser_titel, 'ablauf', h.soLaeuftDerAbend)]),
    PultSchritt(l.pult_vorgeschichte, bild(PartyPhase.intro), stich: 'stich_auftakt', vortraege: [v(l.vorleser_titel, 'vorgeschichte', h.vorgeschichte)]),
    PultSchritt(l.pult_vorstellung, bild(PartyPhase.rollen), vortraege: [
      v(l.pult_lesen_beginn, 'vorstellung.start', h.vorstellung.start),
      v(l.pult_lesen_schluss, 'vorstellung.schluss', h.vorstellung.abschluss),
    ]),
    // Nur der Keller: Den Knall hört man in die Stille hinein.
    PultSchritt(l.pult_tat, Klangbild(musik: null, atmosphaere: ruhig.atmosphaere), hinweis: l.pult_tat_hinweis, vortraege: [v(l.pult_lesen_hoerspiel, 'tatmoment', h.tatMoment)]),
    PultSchritt(l.pult_auftrag, bild(PartyPhase.intro), vortraege: [
      v(l.vorleser_titel, 'auftrag.$detektiv', auftragFuer(h.auftrag, detektiv)),
      for (final (n, (i, x)) in karte.indexed) v([l.pult_lesen_lageplan, l.pult_lesen_marker, l.pult_lesen_streifen][n.clamp(0, 2)], 'lageplan.$i', x.text),
    ]),
    for (final r in h.runden) ...[
      if (r.nr == h.runden.length) PultSchritt(l.pult_pause, ruhig),
      PultSchritt(l.pult_runde('${r.nr}'), r.nr == h.runden.length ? letzte : bild(PartyPhase.gespraeche, r.nr), stich: 'stich_runde', runde: r.nr, vortraege: [
        v(l.pult_lesen_beginn, 'runde.${r.nr}.start', r.start),
        if (r.schluss case final s?) v(l.pult_lesen_schluss, 'runde.${r.nr}.schluss', s),
      ]),
    ],
    PultSchritt(l.pult_tipp, bild(PartyPhase.gruppenwahl, 3), vortraege: [v(l.vorleser_titel, 'tipp', h.tippRunde.vorlesen)]),
    PultSchritt(l.pult_anklage, bild(PartyPhase.anklage), stich: 'stich_anklage', vortraege: [v(l.vorleser_titel, 'anklage', h.anklage.vorlesen)]),
    PultSchritt(l.pult_aufloesung, bild(PartyPhase.finale), stich: 'stich_enthuellung'),
    PultSchritt(l.pult_ausklang, bild(PartyPhase.aufloesung)),
  ];
}

/// Der Auftrag mit der Anrede für [detektiv]: „{detektiv:der Detektiv|die Detektivin}“.
String auftragFuer(String text, String detektiv) => text.replaceAllMapped(RegExp(r'\{detektiv:([^|}]*)\|([^}]*)\}'), (m) => detektiv == 'm' ? m[1]! : m[2]!);

/// Klangpult: begleitet das Kammerspiel auf Papier. Ein Tipp auf einen Schritt
/// stellt Musik und Atmosphäre um, der Erzähler liest auf Wunsch vor, und
/// Geräusche liegen als Knöpfe bereit.
class KlangpultSeite extends StatefulWidget {
  const KlangpultSeite({super.key, required this.akte, required this.heft, required this.detektiv});

  final String akte;
  final KammerErzaehlerheft heft;
  final String detektiv;

  @override
  State<KlangpultSeite> createState() => _KlangpultSeiteState();
}

class _KlangpultSeiteState extends State<KlangpultSeite> {
  late final Stimme _stimme = Stimme.erzeugen();
  int? _schritt;

  /// Kennung, die gerade gelesen wird.
  String? _liest;

  /// Die Rundenuhr: eine halbe Stunde je Runde, wie im Erzählerheft.
  RundenUhr _uhr = RundenUhr.minuten(30);
  int? _uhrRunde;

  /// Der Erzähler sagt die letzten fünf Minuten, die letzte und das Ende an.
  bool _zeitansage = true;

  static int _jetzt() => DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    // Am Tisch hört die ganze Runde zu.
    Klang.instanz.trotzStumm(this, true);
    Musikregie.instanz.zeitansage = _zeitansage;
  }

  @override
  void dispose() {
    if (_liest != null) _stimme.stopp();
    Klang.instanz.trotzStumm(this, false);
    Musikregie.instanz
      ..zeitansage = false
      ..verlassen(this);
    super.dispose();
  }

  void _waehle(int i, PultSchritt s) {
    if (_liest != null) _stimme.stopp();
    final neu = _schritt != i;
    setState(() {
      _schritt = i;
      if (s.runde != null && s.runde != _uhrRunde) {
        _uhrRunde = s.runde;
        _uhr = RundenUhr.minuten(30);
      }
    });
    Musikregie.instanz.pult(this, s.bild, stich: neu ? s.stich : null);
  }

  Future<void> _lies(Vortrag v) async {
    if (_liest == v.kennung) return _stimme.stopp();
    if (_liest != null) _stimme.stopp();
    setState(() => _liest = v.kennung);
    await _stimme.sprichAussage(widget.akte, v.kennung, v.text);
    if (mounted && _liest == v.kennung) setState(() => _liest = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final schritte = pultSchritte(l, widget.akte, widget.heft, widget.detektiv);
    return Scaffold(
      backgroundColor: MFarben.von(context).grund,
      body: MRahmen(
        aktionen: [MKnopf(text: l.common_back, art: MKnopfArt.zweit, icon: Icons.arrow_back_rounded, onPressed: () => Navigator.of(context).maybePop())],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: MMass.s8),
            MBlatt(
              klammer: true,
              samen: 71,
              neigung: -0.002,
              padding: const EdgeInsets.fromLTRB(16, 26, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(header: true, child: Text(l.pult_titel, style: MPapierSchrift.titel)),
                  const SizedBox(height: MMass.s8),
                  Text(l.pult_hinweis, style: MPapierSchrift.text),
                  const SizedBox(height: MMass.s8),
                  const _Musikregler(),
                  const SizedBox(height: MMass.s8),
                  for (final (i, s) in schritte.indexed)
                    _Zeile(
                      key: ValueKey('pult-schritt-$i'),
                      nr: i + 1,
                      schritt: s,
                      an: i == _schritt,
                      liest: _liest,
                      aufnahme: (v) => Aufnahmen.instanz.datei(widget.akte, v.kennung, v.text) != null,
                      onTap: () => _waehle(i, s),
                      onLesen: (v) {
                        if (_schritt != i) _waehle(i, s);
                        unawaited(_lies(v));
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: MMass.s16),
            // Eine laufende Uhr bleibt stehen, auch wenn schon der nächste Schritt gewählt ist.
            if (_uhr.laeuft || _schritt != null && schritte[_schritt!].runde != null) ...[
              RundenUhrAnzeige(
                uhr: _uhr,
                jetzt: _jetzt,
                texte: gastUhrTexte(l),
                groesse: 220,
                steuern: (aktion, {minuten}) => setState(() => _uhr = _uhr.aktion(aktion, zeit: _jetzt(), minuten: minuten)),
              ),
              if (Aufnahmen.instanz.ansage('um1') != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(child: ExcludeSemantics(child: Text(l.pult_zeitansage, style: MSchrift.von(context).text))),
                    const SizedBox(width: MMass.s12),
                    MSchalter(
                      wert: _zeitansage,
                      onChanged: (w) => setState(() => Musikregie.instanz.zeitansage = _zeitansage = w),
                      semantik: l.pult_zeitansage,
                      symbolAn: Icons.record_voice_over_rounded,
                      symbolAus: Icons.voice_over_off_rounded,
                    ),
                  ],
                ),
              const SizedBox(height: MMass.s16),
            ],
            const _Geraeusche(),
          ],
        ),
      ),
    );
  }
}

/// Ton an und aus und die Musik lauter oder leiser, ohne den Weg über das Profil.
class _Musikregler extends StatelessWidget {
  const _Musikregler();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final k = Klang.instanz;
    return ListenableBuilder(
      listenable: Listenable.merge([k.an, k.musikLautstaerke]),
      builder: (context, _) {
        final an = k.an.value;
        return Row(
          children: [
            MSchalter(
              wert: an,
              onChanged: (w) => unawaited(k.schalten(w)),
              semantik: an ? l.ton_an : l.ton_aus,
              symbolAn: Icons.volume_up_rounded,
              symbolAus: Icons.volume_off_rounded,
            ),
            const SizedBox(width: MMass.s12),
            Text(l.ton_musik, style: MPapierSchrift.text.copyWith(color: an ? MRoh.tinte : MRoh.tinteLeise)),
            Expanded(
              child: Semantics(
                label: l.ton_musik,
                child: MPapierRegler(
                  child: Slider(
                    value: k.musikLautstaerke.value,
                    onChanged: an ? (v) => k.setzeLautstaerke(musik: v) : null,
                    onChangeEnd: an ? (_) => k.setzeLautstaerke(speichern: true) : null,
                    semanticFormatterCallback: (v) => '${(v * 100).round()} %',
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Ein Schritt: Nummer und Titel; angewählt mit Marke, Hinweis und Knöpfen zum Vorlesen.
class _Zeile extends StatelessWidget {
  const _Zeile({super.key, required this.nr, required this.schritt, required this.an, required this.liest, required this.aufnahme, required this.onTap, required this.onLesen});

  final int nr;
  final PultSchritt schritt;
  final bool an;
  final String? liest;
  final bool Function(Vortrag v) aufnahme;
  final VoidCallback onTap;
  final ValueChanged<Vortrag> onLesen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final vortraege = [for (final v in schritt.vortraege) if (aufnahme(v)) v];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: an ? MRoh.stempelRot.withValues(alpha: 0.07) : null,
        border: Border(top: BorderSide(color: MRoh.tinte.withValues(alpha: 0.18))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            selected: an,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(width: 34, child: Text('$nr', style: MPapierSchrift.maschine.copyWith(color: an ? MRoh.stempelRot : MRoh.tinteLeise))),
                      Expanded(child: Text(schritt.titel, style: MPapierSchrift.text.copyWith(fontWeight: an ? FontWeight.w700 : null))),
                      if (an)
                        const Icon(Icons.graphic_eq_rounded, size: 22, color: MRoh.stempelRot)
                      else if (vortraege.isNotEmpty)
                        const Icon(Icons.volume_up_rounded, size: 18, color: MRoh.tinteLeise),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (an && (schritt.hinweis != null || vortraege.isNotEmpty))
            Padding(
              padding: const EdgeInsets.fromLTRB(38, 0, 4, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (schritt.hinweis case final h?) Text(h, style: MPapierSchrift.leise),
                  for (final v in vortraege)
                    TextButton.icon(
                      key: ValueKey('pult-${v.kennung}'),
                      onPressed: () => onLesen(v),
                      style: TextButton.styleFrom(foregroundColor: MRoh.stempelRot, padding: const EdgeInsets.symmetric(horizontal: MMass.s8), minimumSize: const Size(48, 48)),
                      icon: Icon(liest == v.kennung ? Icons.stop_rounded : Icons.play_arrow_rounded),
                      label: Text(liest == v.kennung ? l.aussage_halt : v.knopf, style: MPapierSchrift.maschine.copyWith(color: MRoh.stempelRot)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Geräusche zum Dazwischenwerfen, jedes ein Knopf.
class _Geraeusche extends StatelessWidget {
  const _Geraeusche();

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final k = Klang.instanz;
    void uhr() {
      for (var i = 0; i < 12; i++) {
        k.spiele('turmglocke', laut: 0.8, streuung: 0, nach: Duration(milliseconds: 2100 * i));
      }
    }

    final knoepfe = <(IconData, String, VoidCallback)>[
      (Icons.bolt_rounded, l.pult_g_donner, () => k.spiele('donner')),
      (Icons.sensor_door_outlined, l.pult_g_tuer, () => k.spiele('tuer')),
      (Icons.back_hand_outlined, l.pult_g_klopfen, () => k.spiele('klopfen')),
      (Icons.directions_walk_rounded, l.pult_g_schritte, () => k.spieleFern('schritte')),
      (Icons.link_rounded, l.pult_g_kette, () => k.spieleFern('kette')),
      (Icons.nightlight_outlined, l.pult_g_kauz, () => k.spieleFern('kauz')),
      (Icons.flash_off_rounded, l.pult_g_knall, () => k.spiele('knall', streuung: 0)),
      (Icons.campaign_outlined, l.pult_g_scheppern, () => k.spiele('scheppern', streuung: 0)),
      (Icons.schedule_rounded, l.pult_g_uhr, uhr),
      (Icons.call_outlined, l.pult_g_telefon, () => k.spiele('telefon', streuung: 0)),
      (Icons.local_fire_department_outlined, l.pult_g_streichholz, () => k.spiele('streichholz')),
      (Icons.search_rounded, l.pult_g_fund, () => k.stich('stich_fund')),
    ];
    return MBlatt(
      art: PapierArt.karteikarte,
      kopfLinie: 7,
      linien: false,
      samen: 72,
      neigung: 0.003,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(l.pult_geraeusche, style: MPapierSchrift.ueberschrift)),
          const SizedBox(height: MMass.s12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (bild, text, tun) in knoepfe)
                OutlinedButton.icon(
                  onPressed: tun,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MRoh.tinte,
                    side: BorderSide(color: MRoh.tinte.withValues(alpha: 0.55), width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    minimumSize: const Size(48, 48),
                  ),
                  icon: Icon(bild, size: 20),
                  label: Text(text, style: MPapierSchrift.maschine),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
