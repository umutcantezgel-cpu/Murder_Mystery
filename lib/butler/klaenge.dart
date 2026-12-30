import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show butlerGaenge;

import '../klang/durchsage.dart';
import '../klang/klang.dart';
import '../klang/regie.dart';
import '../klang/spielmusik.dart';
import 'spielwerk.dart';

/// Welches Geräusch hinter welchem Augenblick steckt. Links steht, was passiert, rechts ein Name aus `geraeuschNamen`.
/// Alles, was hier nicht steht, ruft die Aufgabe gleich beim richtigen Namen.
const butlerKlaenge = <String, String>{
  'brett_gong': 'butler_gong',
  'brett_schneller': 'butler_schneller',
  'befehl': 'butler_befehl',
  'gelungen': 'butler_gelungen',
  'daneben': 'butler_daneben',
  'klirren': 'butler_klirr',
  'poltern': 'butler_torte',
  'einschenken': 'butler_tee',
  'ruehren': 'butler_loeffel',
  'wind': 'butler_boe',
  'teppich': 'butler_teppich',
  'gong': 'butler_gong',
  'kette': 'butler_kette',
};

String butlerklang(String name) => butlerKlaenge[name] ?? name;

/// Die Klingel eines Zimmers. Jede hat ihren eigenen Ton, am Brett im Keller wie im Spiel, in dem man sie sich merkt.
String zimmerklingel(int zimmer) => 'butler_zimmer_$zimmer';

/// Was einen bestimmten Ton hat, wird nicht verstimmt.
bool gestimmt(String name) => name.startsWith(_ton);
final _ton = RegExp('butler_(zimmer|gericht|tanz|lied|gelungen|schneller)');

/// Die Polonaise: je Takt ein Akkord, je Schlag ein Ton. Drei Takte sind acht Noten, die letzte gilt doppelt.
/// Den Ton hört nur, wer den Schritt trifft; die Kapelle spielt ohnehin weiter.
abstract final class Tanzkapelle {
  static const _akkorde = ['g', 'd', 'g', 'c', 'g', 'd', 'e', 'a', 'd', 'g', 'c', 'd'];
  static const _lied = [67, 71, 74, 72, 69, 66, 67, 71, 71, 76, 79, 76, 74, 71, 67, 69, 74, 74, 79, 78, 76, 76, 72, 69, 78, 81, 81, 83, 79, 74, 76, 79, 72, 69, 74, 74];

  static String begleitung(int schlag) => 'butler_tanz_${_akkorde[(schlag ~/ 3) % _akkorde.length]}_${schlag % 3 == 0 ? 1 : 2}';
  static String ton(int schlag) => 'butler_lied_${_lied[schlag % _lied.length]}';
  static const schluss = ['butler_tanz_g_1', 'butler_lied_79'];
}

/// Welche Musik zu einem Tempo gehört: einer von vier Gängen, dazu ein kleiner Dreh. So zieht sie bei jedem
/// „Schneller!“ an, auch wenn der Gang derselbe bleibt.
typedef Dienstmusik = ({String ort, double dreht});

Dienstmusik dienstmusik(double tempo) {
  final schlaege = 120 * math.pow(tempo, 0.72);
  var gang = 0;
  for (var g = 1; g < butlerGaenge.length; g++) {
    if ((math.log(schlaege / butlerGaenge[g])).abs() < (math.log(schlaege / butlerGaenge[gang])).abs()) gang = g;
  }
  return (ort: butlerImDienst[gang], dreht: (schlaege / butlerGaenge[gang]).clamp(0.88, 1.12).toDouble());
}

/// Bei der Polonaise spielt die Kapelle, und beim Menü muss man sich vier Töne merken: Da schweigt die Musik.
const Dienstmusik dienststille = (ort: butlerStille, dreht: 1);

/// Was man auf der Bühne hört, solange [child] zu sehen ist: die Musik des Dienstes und die Stimmen im Haus.
class Dienstton extends StatefulWidget {
  const Dienstton({super.key, required this.werk, required this.child});
  final Spielwerk werk;
  final Widget child;

  @override
  State<Dienstton> createState() => _DiensttonState();
}

class _DiensttonState extends State<Dienstton> {
  @override
  void initState() {
    super.initState();
    _nimm();
  }

  @override
  void didUpdateWidget(Dienstton alt) {
    super.didUpdateWidget(alt);
    if (identical(alt.werk, widget.werk)) return;
    _lass(alt.werk);
    _nimm();
  }

  void _nimm() {
    widget.werk
      ..musik.addListener(_neu)
      ..onStimme = _stimme;
    _dreh();
  }

  void _lass(Spielwerk w) => w
    ..musik.removeListener(_neu)
    ..onStimme = null;

  void _stimme(String wer, String? text) {
    final daten = text == null ? null : Sprechbaender.von(context)?.daten(wer, text);
    daten == null ? Klang.instanz.rufStopp() : unawaited(Klang.instanz.ruf('butler/$wer/${text.hashCode}', daten));
  }

  void _neu() {
    setState(() {});
    _dreh();
  }

  /// Erst liegt das Stück auf, dann bekommt es sein Tempo. Das nächstschnellere wird schon geholt.
  void _dreh() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final m = widget.werk.musik.value, g = butlerImDienst.indexOf(m.ort);
    Musikregie.instanz.spieltempo(m.dreht);
    if (g >= 0 && g + 1 < butlerImDienst.length) legeVor(butlerImDienst[g + 1]);
  });

  @override
  void dispose() {
    _lass(widget.werk);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SpielMusik(ort: widget.werk.musik.value.ort, child: widget.child);
}
