import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mordakte_core/mordakte_core.dart' show Besetzung;
import 'package:provider/provider.dart';

import '../abend/einrichtung/abschnitte.dart' show FesteLoesungHinweis;
import '../abend/online/online_teile.dart' show CodeKacheln;
import '../l10n/lookup.dart';
import '../meta/meta_store.dart';
import '../party/daten.dart';
import '../party/druck_tafel.dart';
import '../party/ermittler_wahl.dart';
import '../party/sitzung.dart';
import '../stil/mappe/assistent_formular.dart';
import '../stil/stil.dart';
import '../ui/widgets/einstellungen.dart' show EinstellungsKopf;
import 'dienstausweis.dart' show detektivAussehen;
import 'druck_teile.dart';

/// Die Druckmappe einer Akte ohne Kammerspiel: Zahl der Rollen, Detektiv oder
/// Detektivin und der Fall, darunter die Dateien der [DruckTafel].
///
/// Anders als beim Kammerspiel ist der Fall nicht fest: Der Fall-Code bestimmt,
/// wer es war (außer in Akten mit fester Lösung). Er bleibt je Akte gemerkt ([MetaStore.druckCode]), damit ein
/// später nachgedrucktes Heft zu den übrigen passt; „Neuen Fall ziehen“ mischt
/// für den nächsten Abend neu. Die Gästeliste der Akte gibt Rollenzahl und Namen
/// vor. Es entsteht kein Abend.
class DruckspielMappe extends StatefulWidget {
  const DruckspielMappe({super.key, required this.akteId});

  final String akteId;

  @override
  State<DruckspielMappe> createState() => _DruckspielMappeState();
}

class _DruckspielMappeState extends State<DruckspielMappe> {
  /// Rollenzahl ohne Gästeliste, wie die Vorgabe des Kammerspiels (10 Personen).
  static const _vorgabe = 8;

  PartyDaten? _daten;
  bool _fehler = false;
  int _rollen = _vorgabe;
  String _detektiv = 'w';
  Map<String, String> _namen = const {};

  /// Der Druckauftrag zu den aktuellen Einstellungen; ändern sie sich, entsteht er neu.
  PartySitzung? _sitzung;

  @override
  void initState() {
    super.initState();
    _laden();
  }

  @override
  void dispose() {
    _sitzung?.dispose();
    super.dispose();
  }

  Future<void> _laden() async {
    if (_fehler) setState(() => _fehler = false);
    try {
      final d = await PartyDaten.laden(rootBundle, fall: widget.akteId);
      if (!mounted) return;
      final gaeste = context.read<MetaStore>().gaesteliste(widget.akteId);
      setState(() {
        _daten = d;
        _namen = gaeste.namenJeFigur;
        _rollen = _grenzen(gaeste.personen ?? _vorgabe);
        _auftrag();
      });
    } catch (e, st) {
      debugPrint('DRUCKSPIEL laden fehler $e\n$st');
      if (mounted) setState(() => _fehler = true);
    }
  }

  Besetzung get _besetzung => Besetzung(_daten!.kanon);

  int _grenzen(int n) => n.clamp(_besetzung.minRollen, _besetzung.maxRollen).toInt();

  /// Setzt den Druckauftrag mit dem gemerkten Fall-Code neu auf.
  void _auftrag({bool neuerFall = false}) {
    final meta = context.read<MetaStore>();
    final sitzung = PartySitzung(_daten!)
      ..einrichten(
        rollen: _rollen,
        detektiv: _detektiv,
        code: neuerFall ? null : meta.druckCode(widget.akteId),
        druck: true,
        namen: _namen,
      );
    meta.setzeDruckCode(widget.akteId, sitzung.fallCode.code);
    _sitzung?.dispose();
    _sitzung = sitzung;
  }

  void _aendern(VoidCallback wahl) => setState(() {
        wahl();
        _auftrag();
      });

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    if (_fehler) return DruckFehler(nochmal: _laden);
    final s = _sitzung;
    if (s == null) return Text(l.abend_laedt, style: MSchrift.von(context).leise);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TischRegler(
          // Zu den Rollen kommen die Person, die ermittelt, und die Spielleitung.
          anzahl: _rollen + 2,
          wert: _rollen,
          min: s.minRollen,
          max: s.maxRollen,
          zeile: l.druckspiel_personen('$_rollen', s.ui('ui.allgemein.detektiv')),
          leute: [
            (id: 'detektiv', look: detektivAussehen(context.watch<MetaStore>()), farbe: null),
            (id: 'erzaehler', look: null, farbe: null),
            for (final r in s.besetzt) (id: r, look: s.figurAussehen(r), farbe: s.figurFarbe(r)),
          ],
          onWahl: (n) => _aendern(() => _rollen = n),
        ),
        EinstellungsKopf(l.detektei_druck_detektiv),
        MAnkreuzWahl<String>(optionen: ermittlerWahl(s.ui), gewaehlt: _detektiv, onWahl: (w) => _aendern(() => _detektiv = w)),
        const SizedBox(height: MMass.s24),
        if (_daten!.kanon.festeLoesung) const FesteLoesungHinweis() else _fall(l, s),
        const SizedBox(height: MMass.s16),
        // Neue Einstellungen, neue Dateien: Kein Knopf bietet noch eine Datei des alten Falls an.
        DruckTafel(key: ValueKey('${s.fallCode.code}-$_rollen-$_detektiv'), sitzung: s),
      ],
    );
  }

  /// Der gezogene Fall und der Knopf für den nächsten.
  Widget _fall(L l, PartySitzung s) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EinstellungsKopf(l.druckspiel_fall),
          ExcludeSemantics(child: CodeKacheln(zeichen: s.fallCode.code, anzahl: s.fallCode.code.length, groesste: 46)),
          const SizedBox(height: MMass.s12),
          Text(l.druckspiel_fall_hinweis(s.fallCode.code), style: MSchrift.von(context).text),
          const SizedBox(height: MMass.s12),
          Align(
            alignment: Alignment.centerLeft,
            child: MKnopf(
              text: l.druckspiel_fall_neu,
              art: MKnopfArt.zweit,
              icon: Icons.shuffle_rounded,
              ganzeWorte: true,
              onPressed: () => setState(() => _auftrag(neuerFall: true)),
            ),
          ),
          const SizedBox(height: MMass.s16),
        ],
      );
}
