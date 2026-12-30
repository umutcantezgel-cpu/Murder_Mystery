import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../geraet/symbol_menue.dart';
import '../geschichte/abzeichen_meldung.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/sprache.dart';
import '../abend/abend_halter.dart';
import '../abend/online/online_halter.dart';
import '../meta/meta_store.dart';
import '../stil/rollen.dart';
import '../stil/schriften.dart';
import '../stil/thema.dart';
import 'anzeige_skala.dart';
import 'app_state.dart';
import 'aufwaermen.dart';
import 'mausrad.dart';
import 'router.dart';
import 'tastatur.dart';

class MordakteApp extends StatefulWidget {
  const MordakteApp({super.key, required this.app, this.initialLocation = Routes.start});

  final AppState app;
  final String initialLocation;

  @override
  State<MordakteApp> createState() => _MordakteAppState();
}

class _MordakteAppState extends State<MordakteApp> {
  final _abend = AbendHalter();
  final _online = OnlineHalter();
  late final GoRouter _router = buildRouter(widget.app, initialLocation: widget.initialLocation, abend: _abend, online: _online);
  late ThemeData _theme = buildMordakteTheme();

  @override
  void initState() {
    super.initState();
    MKlareSchrift.schalter.addListener(_schriftGewechselt);
  }

  void _schriftGewechselt() => setState(() => _theme = buildMordakteTheme());

  @override
  void dispose() {
    MKlareSchrift.schalter.removeListener(_schriftGewechselt);
    _router.dispose();
    _abend.dispose();
    _online.dispose();
    super.dispose();
  }

  /// iOS vergrößert Schrift auf über 300 %. Dort brächen Wörter mitten durch, deshalb ist bei 200 % Schluss.
  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(maxScaleFactor: 2, child: _app());

  Widget _app() {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: widget.app),
        ChangeNotifierProvider<MetaStore>.value(value: widget.app.meta),
        ChangeNotifierProvider<AbendHalter>.value(value: _abend),
        ChangeNotifierProvider<OnlineHalter>.value(value: _online),
      ],
      // Eine andere Sprache baut die ganze Oberfläche neu; Seiten und Wege bleiben, wo sie sind.
      child: ValueListenableBuilder<String>(
        valueListenable: sprache,
        builder: (context, kuerzel, _) => MaterialApp.router(
          onGenerateTitle: (c) => L.of(c).appTitle,
          debugShowCheckedModeBanner: false,
          scrollBehavior: const MRollen(),
          theme: _theme,
          darkTheme: _theme,
          themeMode: ThemeMode.dark,
          locale: Locale(kuerzel),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: const [
            L.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          // Beendet das Handy die App im Hintergrund, öffnet sie danach wieder dieselbe Seite.
          restorationScopeId: 'mordakte',
          routerConfig: _router,
          builder: (context, child) => Aufwaermen(
            child: SymbolMenue(
              child: AnzeigeSkala(
                child: AbzeichenMeldung(
                  meta: widget.app.meta,
                  child: Mausrad(child: Tastatur(zurueck: _router.routerDelegate.popRoute, child: child ?? const SizedBox.shrink())),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
