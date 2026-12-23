import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte_netz/mordakte_netz.dart' show AbendFehler, RaumCode;
import 'package:provider/provider.dart';

import '../../app/router.dart';
import '../../detektei/dienstausweis.dart' show detektivAussehen;
import '../../geraet/in_der_app.dart';
import '../../l10n/lookup.dart';
import '../../meta/meta_store.dart';
import '../../stil/stil.dart';
import 'gast_dienst.dart';
import 'nacht_seite.dart';
import 'online_fehler.dart';
import 'online_halter.dart';
import 'online_teile.dart';

/// Einem Online-Abend beitreten (Route `/beitreten`, auch als Link
/// `#/beitreten?raum=ABC-DEF` aus dem QR-Code): Raumcode und Name eingeben,
/// „Beitreten“ tritt dem Raum bei und führt zur Gastseite (`/gast`).
class BeitretenSeite extends StatefulWidget {
  const BeitretenSeite({super.key, this.raum});

  /// Vorgegebener Raumcode (aus dem Link), in beliebiger Schreibweise.
  final String? raum;

  @override
  State<BeitretenSeite> createState() => _BeitretenSeiteState();
}

class _BeitretenSeiteState extends State<BeitretenSeite> {
  late final OnlineHalter _halter = context.read<OnlineHalter>();
  late final TextEditingController _code = TextEditingController(
    text: _schoen(widget.raum ?? ''),
  );
  late final TextEditingController _name = TextEditingController(
    text: context.read<MetaStore>().name ?? '',
  );
  final _nameFokus = FocusNode();
  bool _laeuft = false;
  String? _fehler;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _nameFokus.dispose();
    super.dispose();
  }

  Future<void> _beitreten() async {
    if (_laeuft) return;
    final l = L.of(context);
    final code = RaumCode.lesen(_code.text);
    // Der Gastgeber nimmt höchstens 40 Zeichen (Runen) als Namen an.
    final name = String.fromCharCodes(_name.text.trim().runes.take(40));
    if (code == null) {
      setState(() => _fehler = l.online_fehler_code);
      return;
    }
    if (name.isEmpty) {
      setState(() => _fehler = l.online_fehler_name);
      return;
    }
    setState(() {
      _laeuft = true;
      _fehler = null;
    });
    try {
      final g = await GastDienst.beitreten(code: code, name: name);
      _halter.uebernehmeGast(g);
      if (mounted) context.go(Routes.gast);
    } on AbendFehler catch (e) {
      if (mounted) setState(() => _fehler = beitrittsFehlerText(l, e.key));
    } catch (e) {
      debugPrint('ONLINE beitreten fehler $e');
      if (mounted) setState(() => _fehler = beitrittsFehlerText(l, 'relay'));
    } finally {
      if (mounted) setState(() => _laeuft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final f = MFarben.von(context);
    final fehler = _fehler;
    final marke = MPapierSchrift.marke.copyWith(color: f.akzentHell);
    // Solange niemand die Akte kennt, steht der eigene Detektiv in einem stillen Raum.
    return MKulisse(
      bild: 4,
      offen: 0.6,
      child: Scaffold(
        backgroundColor: f.grund,
        body: NachtSeite(
          figur: Buesten([detektivAussehen(context.watch<MetaStore>())], tiefe: true),
          marke: l.online_beitreten_marke,
          titel: l.online_beitreten_titel,
          untertitel: l.online_beitreten_untertitel,
          aktionen: [
            MKnopf(
              text: l.common_back,
              art: MKnopfArt.zweit,
              onPressed: _laeuft ? null : () => context.go(Routes.start),
            ),
            MKnopf(
              text: l.online_beitreten_los,
              icon: Icons.login_rounded,
              onPressed: _laeuft ? null : _beitreten,
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(child: Text(l.online_code_feld, style: marke)),
              const SizedBox(height: MMass.s8),
              _CodeFeld(controller: _code, enabled: !_laeuft, semantik: l.online_code_feld, onVoll: () => _name.text.trim().isEmpty ? _nameFokus.requestFocus() : FocusScope.of(context).unfocus()),
              const SizedBox(height: MMass.s24),
              ExcludeSemantics(child: Text(l.online_name_feld, style: marke)),
              const SizedBox(height: MMass.s8),
              Semantics(
                label: l.online_name_feld,
                child: TextField(
                  key: const ValueKey('beitreten-name'),
                  controller: _name,
                  focusNode: _nameFokus,
                  enabled: !_laeuft,
                  maxLength: 40,
                  maxLengthEnforcement: MaxLengthEnforcement.enforced,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _beitreten(),
                  style: _nameStil(f.papier),
                  cursorColor: f.akzent,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: l.online_name_platzhalter,
                    hintStyle: _nameStil(f.papierLeise.withValues(alpha: 0.6)),
                    filled: true,
                    fillColor: f.flaeche.withValues(alpha: 0.8),
                    contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                    border: _linie(f.linieStark, 2),
                    enabledBorder: _linie(f.linieStark, 2),
                    disabledBorder: _linie(f.linie, 2),
                    focusedBorder: _linie(f.akzent, 3),
                  ),
                ),
              ),
              const SizedBox(height: MMass.s24),
              InDerAppOeffnen(route: widget.raum == null ? Routes.beitreten : Routes.beitretenMit(widget.raum!)),
              if (_laeuft)
                OnlineWarteNotiz(
                  text: l.online_beitreten_laeuft,
                  textKey: const ValueKey('beitreten-laeuft'),
                ),
              if (fehler != null)
                Semantics(
                  liveRegion: true,
                  child: OnlineHinweisKarte(
                    key: const ValueKey('beitreten-fehler'),
                    icon: Icons.error_outline,
                    text: fehler,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static TextStyle _nameStil(Color farbe) => MPapierSchrift.text.copyWith(fontSize: 24, height: 1.3, color: farbe);

  static UnderlineInputBorder _linie(Color farbe, double breite) =>
      UnderlineInputBorder(borderRadius: BorderRadius.zero, borderSide: BorderSide(color: farbe, width: breite));
}

/// Der Raumcode als sechs große Kacheln, dazwischen der Trennstrich. Darüber liegt ein
/// gewöhnliches Textfeld ohne eigene Schrift: Tippen, Einfügen und Bildschirmleser gehen wie überall.
class _CodeFeld extends StatefulWidget {
  const _CodeFeld({required this.controller, required this.enabled, required this.semantik, required this.onVoll});

  final TextEditingController controller;
  final bool enabled;
  final String semantik;

  /// Das sechste Zeichen ist getippt.
  final VoidCallback onVoll;

  @override
  State<_CodeFeld> createState() => _CodeFeldState();
}

class _CodeFeldState extends State<_CodeFeld> {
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
          const luecke = 6.0, strich = 22.0;
          final breite = ((box.maxWidth - luecke * 4 - strich) / 6).clamp(30.0, 84.0);
          final hoehe = breite * 1.28;
          return SizedBox(
            height: hoehe,
            child: Stack(
              children: [
                ListenableBuilder(
                  listenable: Listenable.merge([widget.controller, _fokus]),
                  builder: (context, _) {
                    final zeichen = widget.controller.text.replaceAll('-', '');
                    return ExcludeSemantics(
                      child: Row(
                        children: [
                          for (var i = 0; i < 6; i++) ...[
                            if (i == 3) SizedBox(width: strich, child: Center(child: Container(width: 10, height: 3, color: MFarben.von(context).papierLeise))) else if (i > 0) const SizedBox(width: luecke),
                            _Kachel(breite: breite, hoehe: hoehe, zeichen: i < zeichen.length ? zeichen[i] : '', dran: _fokus.hasFocus && i == zeichen.length.clamp(0, 5)),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                Positioned.fill(
                  child: Semantics(
                    label: widget.semantik,
                    child: TextField(
                      key: const ValueKey('beitreten-code'),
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
                      textInputAction: TextInputAction.next,
                      onChanged: _getippt,
                      inputFormatters: const [_RaumCodeFormat()],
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

class _Kachel extends StatelessWidget {
  const _Kachel({required this.breite, required this.hoehe, required this.zeichen, required this.dran});

  final double breite, hoehe;
  final String zeichen;

  /// Hier landet das nächste Zeichen.
  final bool dran;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    final voll = zeichen.isNotEmpty;
    return AnimatedContainer(
      duration: MBewegung.schnell(context),
      width: breite,
      height: hoehe,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: voll ? f.akzent : f.flaeche.withValues(alpha: 0.85),
        shape: MSchraege(schraege: breite * 0.14, side: BorderSide(color: dran ? f.akzentHell : (voll ? f.akzent : f.linieStark), width: dran ? 3 : 1.4)),
      ),
      child: MediaQuery.withNoTextScaling(
        child: Text(zeichen, style: MRohSchrift.titel.copyWith(fontSize: breite * 0.82, height: 1, color: f.akzentAuf)),
      ),
    );
  }
}

/// Raumcode so, wie er angezeigt wird (`ABC-DEF`); alles Ungültige fällt weg.
String _schoen(String eingabe) {
  final roh = eingabe.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  final gekuerzt = roh.length > 6 ? roh.substring(0, 6) : roh;
  return gekuerzt.length > 3
      ? '${gekuerzt.substring(0, 3)}-${gekuerzt.substring(3)}'
      : gekuerzt;
}

/// Beim Tippen: Großbuchstaben, Trennstrich nach drei Zeichen, höchstens sechs Zeichen.
class _RaumCodeFormat extends TextInputFormatter {
  const _RaumCodeFormat();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue alt,
    TextEditingValue neu,
  ) {
    final text = _schoen(neu.text);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
