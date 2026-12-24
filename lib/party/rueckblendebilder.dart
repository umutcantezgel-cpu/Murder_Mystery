import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../stil/schonung.dart';
import '../stil/stil.dart';
import 'daten.dart';
import 'diashow_ansicht.dart';
import 'runden_texte.dart';

/// Die Rückblende im Finale als Bilder, für Akten ohne Simulation (der
/// Schlosskeller zeigt den Zeitraffer der Tat): je Täter drei bis sechs Bilder
/// aus der Spielwelt, in der Reihenfolge des Textes `rueckblende.<pfad>`.
///
/// Die Regie steht hier und nicht bei den Inhalten der Akte: Sie trägt keinen
/// Text und gehört nicht in deren Prüfsumme. Sie verrät den Täter, also erst
/// nach der Anklage zeigen. Die Tat selbst ist nie im Bild, nur davor und danach.
/// Wächter: `test/party_widgets/rueckblendebilder_test.dart`.

/// Was früher geschah, sepiagetönt wie eine Erinnerung.
Dia _frueher(String ort, List<String> wer, [double zoom = 1.9]) => _dia(ort, wer, zoom, DiaStimmung.rueckblick);

/// Mit Licht: am selben Abend, vor oder nach der Tat.
Dia _hell(String ort, List<String> wer, [double zoom = 1.9]) => _dia(ort, wer, zoom, DiaStimmung.feier);

/// Draußen in der Nacht oder in einem dunklen Raum, die Figuren gut zu sehen.
Dia _nacht(String ort, List<String> wer, [double zoom = 1.9]) => _dia(ort, wer, zoom, DiaStimmung.notlicht);

/// Unterwegs im Dunkeln.
Dia _dunkel(String ort, List<String> wer, [double zoom = 1.9]) => _dia(ort, wer, zoom, DiaStimmung.stromausfall);

/// Danach: [opfer] liegt still, [wer] steht daneben.
Dia _still(String ort, String opfer, String wer) => Dia(
      baustein: 'rueckblende',
      kamera: DiaKamera(ort: ort, zoom: 1.75, fahrt: DiaFahrt.zurueck),
      figuren: [opfer, wer],
      liegt: [opfer],
      stimmung: DiaStimmung.notlicht,
    );

Dia _dia(String ort, List<String> wer, double zoom, DiaStimmung stimmung) =>
    Dia(baustein: 'rueckblende', kamera: DiaKamera(ort: ort, zoom: zoom, fahrt: DiaFahrt.heran), figuren: wer, stimmung: stimmung);

/// Je Akte und Täter die Bilder.
final Map<String, Map<String, List<Dia>>> _akten = {
  'gewoelbe': {
    'merle': [
      _frueher('an_der_vitrine', ['merle', 'burgwart']),
      _dunkel('am_sicherungskasten', ['rojda', 'merle']),
      _nacht('an_der_dose', ['merle', 'burgwart']),
      _still('am_kerzenstaender', 'burgwart', 'merle'),
      _dunkel('an_kunibert', ['merle']),
      _dunkel('am_kamin', ['merle', 'adnan']),
    ],
  },
  'ravensmoor': {
    'aerztin': [
      _hell('am_schreibtisch', ['aerztin', 'edmund']),
      _still('bei_edmund', 'edmund', 'aerztin'),
      _nacht('an_der_geraetekiste', ['aerztin']),
      _dunkel('am_lesesessel', ['aerztin']),
    ],
    'butler': [
      _frueher('am_sekretaer', ['butler']),
      _still('bei_edmund', 'edmund', 'butler'),
      _dunkel('am_geschirrschrank', ['butler']),
      _dunkel('am_treppenaufgang', ['butler']),
    ],
    'neffe': [
      _frueher('an_der_anrichte', ['edmund', 'neffe']),
      _hell('am_kartentisch', ['neffe']),
      _dunkel('an_den_leuchtern', ['neffe']),
      _still('bei_edmund', 'edmund', 'neffe'),
      _nacht('an_der_hecke', ['neffe']),
    ],
    'witwe': [
      _hell('am_treppenaufgang', ['witwe']),
      _hell('am_arbeitskamin', ['edmund', 'witwe']),
      _still('bei_edmund', 'edmund', 'witwe'),
      _dunkel('an_der_standuhr', ['witwe']),
    ],
  },
  'nachtexpress': {
    'countess': [
      _hell('am_salonofen', ['countess']),
      _hell('vor_abteil_8', ['countess', 'singer']),
      _dunkel('vor_abteil_7', ['countess']),
      _still('beim_toten', 'lindqvist', 'countess'),
      _dunkel('am_kleiderschrank_8', ['countess']),
    ],
    'secretary': [
      _hell('an_der_schreibmaschine', ['secretary']),
      _hell('bordkueche', ['secretary']),
      _dunkel('vor_abteil_7', ['secretary']),
      _still('beim_toten', 'lindqvist', 'secretary'),
      _dunkel('neben_der_schreibmaschine', ['secretary']),
    ],
    'singer': [
      _hell('am_klavier', ['singer']),
      _hell('vor_abteil_8', ['singer', 'countess']),
      _dunkel('im_gang', ['singer']),
      _still('beim_toten', 'lindqvist', 'singer'),
      _hell('neben_dem_klavier', ['singer']),
    ],
    'watchmaker': [
      _hell('am_klapptisch_brandli', ['watchmaker']),
      _hell('bordkueche', ['watchmaker']),
      _dunkel('im_uebergang', ['watchmaker']),
      _still('beim_toten', 'lindqvist', 'watchmaker'),
      _dunkel('am_kuechenherd', ['watchmaker']),
    ],
  },
  'blue_palm': {
    'dale': [
      _nacht('unter_fenster_7', ['dale']),
      _hell('am_fenster_7', ['lucky', 'dale']),
      _still('am_toten', 'lucky', 'dale'),
      _nacht('an_der_telefonzelle', ['dale']),
    ],
    'frank': [
      _nacht('am_franks_wagen', ['frank']),
      _hell('am_fenster_7', ['lucky', 'frank']),
      _still('am_toten', 'lucky', 'frank'),
      _nacht('am_beckenrand', ['frank']),
      _dunkel('am_kleiderschrank_6', ['frank']),
    ],
    'sol': [
      _hell('am_lounge_tisch', ['sol', 'gus']),
      _hell('hinter_der_theke', ['sol']),
      _hell('am_fenster_7', ['lucky', 'sol']),
      _still('am_toten', 'lucky', 'sol'),
      _dunkel('am_waescheschrank', ['sol']),
    ],
    'viv': [
      _hell('an_der_buehne', ['viv']),
      _nacht('unter_fenster_7', ['viv']),
      _hell('am_fenster_7', ['lucky', 'viv']),
      _still('am_toten', 'lucky', 'viv'),
      _nacht('am_muellcontainer', ['viv']),
      _hell('an_der_buehne', ['viv'], 1.35),
    ],
  },
  'sendeschluss': {
    'bruno': [
      _frueher('am_schreibtisch_quast', ['bruno']),
      _dunkel('an_kamera_2', ['bruno']),
      _still('am_ohrensessel', 'quast', 'bruno'),
      _hell('an_kamera_2', ['bruno']),
      _hell('im_archiv_mitte', ['bruno']),
    ],
    'thea': [
      _frueher('am_schreibtisch_quast', ['thea']),
      _dunkel('am_schminktisch', ['thea']),
      _still('am_ohrensessel', 'quast', 'thea'),
      _hell('am_frisierstuhl', ['thea']),
      _hell('am_perueckenregal', ['thea']),
    ],
    'vera': [
      _frueher('am_schreibtisch_quast', ['quast', 'vera']),
      _hell('am_sesseltischchen', ['vera']),
      _still('am_ohrensessel', 'quast', 'vera'),
      _hell('am_geraeuschetisch', ['vera']),
    ],
    'voss': [
      _frueher('am_schreibtisch_quast', ['voss']),
      _dunkel('am_regiepult', ['voss']),
      _dunkel('studio_mitte', ['voss']),
      _still('am_ohrensessel', 'quast', 'voss'),
      _hell('am_regiepult', ['voss']),
      _hell('im_archiv_mitte', ['voss']),
    ],
  },
  'abendfrieden': {
    'gisela': [
      _frueher('am_birnbaum', ['gisela']),
      _hell('am_pokalschrank', ['gisela']),
      _hell('auf_der_rosenbank', ['gisela']),
      _still('bei_halm', 'halm', 'gisela'),
      _nacht('vor_dem_gewaechshaus', ['gisela']),
    ],
    'hannes': [
      _frueher('am_lehmofen', ['hannes']),
      _hell('am_pokalschrank', ['hannes']),
      _still('bei_halm', 'halm', 'hannes'),
      _hell('am_suppentopf', ['hannes']),
      _nacht('am_lehmofen', ['hannes']),
    ],
    'jutta': [
      _frueher('am_zaehltisch', ['jutta']),
      _hell('am_zaehltisch', ['jutta', 'swantje']),
      _still('bei_halm', 'halm', 'jutta'),
      _nacht('auf_der_festwiese', ['jutta']),
      _dunkel('an_der_belegkiste', ['jutta']),
    ],
    'ruediger': [
      _hell('am_pokalschrank', ['ruediger']),
      _hell('an_den_bienenkaesten', ['ruediger']),
      _still('bei_halm', 'halm', 'ruediger'),
      _nacht('an_der_haengematte', ['ruediger']),
      _dunkel('am_zwergenregal', ['ruediger']),
    ],
  },
  'siegel': {
    'adelheid': [
      _frueher('am_teetisch', ['adelheid']),
      _dunkel('auf_der_zeltgasse', ['adelheid']),
      _frueher('am_siegel', ['morgenroth']),
      _still('bei_morgenroth', 'morgenroth', 'adelheid'),
      _nacht('am_siegel', ['adelheid']),
      _hell('an_den_koffern', ['adelheid']),
    ],
    'clara': [
      _frueher('an_claras_heften', ['clara']),
      _dunkel('auf_der_zeltgasse', ['clara']),
      _frueher('am_siegel', ['morgenroth']),
      _still('bei_morgenroth', 'morgenroth', 'clara'),
      _nacht('am_siegel', ['clara']),
      _hell('am_grammophon', ['clara']),
    ],
    'idris': [
      _frueher('am_sieb', ['idris']),
      _dunkel('vor_dem_grab', ['idris']),
      _frueher('am_siegel', ['morgenroth']),
      _still('bei_morgenroth', 'morgenroth', 'idris'),
      _nacht('am_siegel', ['idris']),
      _hell('am_schachbrett', ['idris']),
    ],
    'konrad': [
      _frueher('am_werkzeugkorb', ['konrad']),
      _dunkel('an_der_kurbel', ['konrad']),
      _frueher('am_siegel', ['morgenroth']),
      _still('bei_morgenroth', 'morgenroth', 'konrad'),
      _nacht('am_siegel', ['konrad']),
      _hell('am_grauen_kasten', ['konrad']),
    ],
  },
};

/// Je Akte und Täter der Satz, mit dem jedes Bild beginnt (ab 0 gezählt). Deutsch und Englisch
/// haben gleich viele Sätze.
const Map<String, Map<String, List<int>>> _saetze = {
  'gewoelbe': {
    'merle': [0, 3, 5, 9, 12, 14],
  },
  'ravensmoor': {
    'aerztin': [0, 5, 9, 10],
    'butler': [0, 4, 6, 9],
    'neffe': [0, 1, 2, 5, 8],
    'witwe': [0, 3, 5, 7],
  },
  'nachtexpress': {
    'countess': [0, 3, 4, 6, 9],
    'secretary': [0, 2, 4, 6, 8],
    'singer': [0, 1, 2, 5, 7],
    'watchmaker': [0, 1, 3, 6, 7],
  },
  'blue_palm': {
    'dale': [0, 2, 5, 7],
    'frank': [0, 2, 5, 6, 7],
    'sol': [0, 2, 3, 4, 5],
    'viv': [0, 2, 3, 7, 8, 9],
  },
  'sendeschluss': {
    'bruno': [0, 1, 5, 7, 9],
    'thea': [0, 1, 6, 8, 9],
    'vera': [0, 2, 7, 9],
    'voss': [0, 1, 4, 6, 8, 9],
  },
  'abendfrieden': {
    'gisela': [0, 2, 4, 7, 11],
    'hannes': [0, 3, 6, 9, 11],
    'jutta': [0, 2, 6, 10, 11],
    'ruediger': [0, 3, 6, 9, 10],
  },
  'siegel': {
    'adelheid': [0, 3, 5, 8, 9, 11],
    'clara': [0, 3, 5, 8, 9, 10],
    'idris': [0, 4, 6, 9, 10, 12],
    'konrad': [0, 4, 6, 9, 10, 12],
  },
};

/// Der Text der Rückblende, geteilt nach den Bildern: Absatz n erzählt, was Bild n zeigt.
/// `null` ohne Regie.
List<String>? rueckblendeAbsaetze(PartyDaten daten, String pfad, String text) {
  final ab = _saetze[daten.fall]?[pfad];
  if (ab == null) return null;
  final beginn = [0, for (final m in RegExp('[.!?][“”"’]?\\s+(?=[A-ZÄÖÜ„“"])').allMatches(text)) m.end];
  if (ab.last >= beginn.length) return null;
  return [for (var i = 0; i < ab.length; i++) text.substring(beginn[ab[i]], i + 1 < ab.length ? beginn[ab[i + 1]] : null).trim()];
}

/// Die Bilder der Rückblende, wenn [pfad] es war; `null` bei Akten mit
/// Simulation und ohne Regie.
Diashow? rueckblendebilder(PartyDaten daten, String pfad) {
  if (daten.kanon.hatSimulation) return null;
  final dias = _akten[daten.fall]?[pfad];
  return dias == null ? null : Diashow.ausBildern(daten.fall, dias);
}

/// Die Rückblende als ablaufende Bilder: Sie wechseln von selbst, das letzte
/// bleibt stehen. Antippen oder der Knopf oben zeigt das nächste, am Ende
/// beginnt es von vorn. Mit „Bewegung reduzieren“ wechselt nichts von selbst.
/// So setzt ein Bildschirm die Rückblende selbst zusammen: das laufende Bild und seine Bedienung.
typedef RueckblendeRahmen = Widget Function(BuildContext context, Widget bild, Widget bedienung);

class RueckblendeBilder extends StatefulWidget {
  const RueckblendeBilder({super.key, required this.daten, required this.show, this.absaetze, this.onBild, this.rahmen});

  final PartyDaten daten;
  final Diashow show;

  /// Der Text zu jedem Bild ([rueckblendeAbsaetze]): Ein Bild steht so lange, wie man zum Lesen oder Vorlesen braucht.
  final List<String>? absaetze;

  /// Dieses Bild ist jetzt zu sehen.
  final ValueChanged<int>? onBild;

  /// Ohne Angabe steht die Bedienung über dem Bild.
  final RueckblendeRahmen? rahmen;

  /// So lange steht ein Bild, zu dem kein Text gehört.
  static const dauer = Duration(seconds: 9);

  /// So lange liest die Stimme an einem Absatz: gut sechzehn Zeichen je Sekunde.
  static Duration lesezeit(String absatz) => Duration(milliseconds: (absatz.length * 61).clamp(4500, 26000));

  @override
  State<RueckblendeBilder> createState() => _RueckblendeBilderState();
}

class _RueckblendeBilderState extends State<RueckblendeBilder> {
  int _nr = 0;
  Timer? _uhr;
  bool _ruhig = true;

  /// Im Browser entsteht jeder Ort erst nach und nach: Die Zeit eines Bildes zählt, wenn es zu sehen ist.
  bool _da = !Schonung.an;

  bool get _letztes => _nr >= widget.show.dias.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ruhig = MBewegung.ruhig(context);
    if (ruhig == _ruhig && _uhr != null) return;
    _ruhig = ruhig;
    _stellen();
  }

  void _stellen() {
    _uhr?.cancel();
    _uhr = _ruhig || _letztes || !_da ? null : Timer(widget.absaetze == null ? RueckblendeBilder.dauer : RueckblendeBilder.lesezeit(widget.absaetze![_nr]), _weiter);
  }

  void _bereit(bool da) {
    _da = da;
    if (mounted) _stellen();
  }

  void _weiter() {
    if (!mounted) return;
    setState(() => _nr = _letztes ? 0 : _nr + 1);
    widget.onBild?.call(_nr);
    _stellen();
  }

  @override
  void dispose() {
    _uhr?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dias = widget.show.dias;
    String ui(String kennung) => rundenTexte[kennung] ?? widget.daten.texte.baustein(kennung);
    final graph = widget.daten.kanon.graph;
    final raum = graph.raeume[graph.orte[dias[_nr].kamera.ort]?.raum]?.anzeigename ?? '';
    final zaehler = ui('ui.intro.bild').replaceAll('{nr}', '${_nr + 1}').replaceAll('{anzahl}', '${dias.length}');
    final bedienung = Row(
      children: [
        Expanded(
          // Die Zeile liegt im festen Bildkasten und wächst mit der Schrift nur begrenzt.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.4,
            child: Text(
              raum.isEmpty ? zaehler : '$raum · $zaehler',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MRohSchrift.knopf.copyWith(fontSize: 18, color: MRoh.papier, shadows: const [Shadow(color: Color(0xCC000000), blurRadius: 10)]),
            ),
          ),
        ),
        FilmTaste(
          key: const ValueKey('rueckblende-naechstes'),
          text: ui(_letztes ? 'ui.rueckblende.nochmal' : 'ui.intro.naechstes'),
          icon: _letztes ? Icons.replay_rounded : Icons.skip_next_rounded,
          onTap: _weiter,
        ),
      ],
    );
    final bild = GestureDetector(
      excludeFromSemantics: true,
      onTap: _weiter,
      child: DiashowAnsicht(daten: widget.daten, show: widget.show, nr: _nr, abzug: false, beschriftung: zaehler, onBereit: _bereit),
    );
    if (widget.rahmen case final r?) return r(context, bild, bedienung);
    return ColoredBox(
      color: const Color(0xFF0B0A0E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Padding(padding: const EdgeInsets.fromLTRB(12, 2, 6, 2), child: bedienung), Expanded(child: bild)],
      ),
    );
  }
}

/// Runde Taste über einem Film: nächstes Bild, noch einmal.
class FilmTaste extends StatelessWidget {
  const FilmTaste({super.key, required this.text, required this.icon, required this.onTap});

  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: text,
        onPressed: onTap,
        style: IconButton.styleFrom(
          backgroundColor: MFarben.von(context).grund.withValues(alpha: 0.7),
          foregroundColor: MFarben.von(context).akzent,
          side: BorderSide(color: MFarben.von(context).akzent, width: 1.5),
          minimumSize: const Size.square(MMass.tippflaeche),
        ),
        icon: Icon(icon),
      );
}

/// Die Rückblende als Pressefoto: schmaler schwarzer Rand, darunter die
/// Bildunterschrift. Fester Kasten, mindestens 240 px, sonst ein Teil der
/// Höhe; so beginnt der Text darunter noch über der Fußleiste (B7).
class RueckblendeFoto extends StatelessWidget {
  const RueckblendeFoto({super.key, required this.unterschrift, required this.child});

  final String unterschrift;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF15120F),
              border: Border.all(color: MRoh.tinte.withValues(alpha: 0.6), width: 1.2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: SizedBox(
                height: math.max(MediaQuery.textScalerOf(context).scale(170).clamp(240.0, 340.0), MediaQuery.sizeOf(context).height * (MRahmen.doppelseite(context) ? 0.45 : 0.38)),
                // Eigene Ebene: Die Szene malt in jedem Bild neu, das Papier nicht.
                child: RepaintBoundary(child: child),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(unterschrift, style: MPapierSchrift.maschine.copyWith(fontSize: 13, color: MRoh.tinteLeise)),
        ],
      );
}
