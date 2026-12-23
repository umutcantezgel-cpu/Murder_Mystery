part of 'portrait.dart';

/// Eine Büste, die lebt: Sie blinzelt, atmet, blickt manchmal zur Seite und
/// bewegt beim Sprechen den Mund. Eine neue [stimmung] geht weich ein.
///
/// Kleidung und Haare werden einmal gerastert, je Bild entsteht nur das
/// Gesicht neu. Steht die Bewegung im System aus, bleibt das Bild ruhig.
///
/// Im Browser ([Schonung]) taktet sich die Büste selbst mit zwanzig Bildern in der Sekunde
/// und atmet nicht: So steht die Seite still, solange niemand blinzelt oder spricht.
class LebendesPortrait extends StatefulWidget {
  const LebendesPortrait({
    super.key,
    required this.look,
    this.size = 320,
    this.stimmung = PortraitStimmung.ruhig,
    this.spricht = false,
    this.background = false,
    this.accent = Noir.brass,
    this.kante,
    this.zucken = 0,
    this.schaut,
  });

  final LookDef look;
  final double size;
  final PortraitStimmung stimmung;
  final bool spricht, background;
  final Color accent;
  final Color? kante;

  /// Jede neue Zahl ist ein nervöser Moment: Der Blick weicht aus, die Lider flattern.
  final int zucken;

  /// Wohin die Augen gehen, je Achse etwa −1 bis 1; ohne Wert wandern sie von selbst.
  final ValueListenable<Offset?>? schaut;

  @override
  State<LebendesPortrait> createState() => _LebendesPortraitState();
}

/// Was sich von Bild zu Bild ändert.
typedef _Regung = ({Miene miene, double lid, double mund});

class _LebendesPortraitState extends State<LebendesPortrait> with SingleTickerProviderStateMixin {
  late final _uhr = createTicker(_lebe);

  /// Der Takt im Browser. Ein laufender `Ticker` ließe dort jedes Bild des Monitors die ganze Seite neu zeichnen.
  Timer? _takt;
  late ValueListenable<TickerModeData> _sichtbar;
  late final _z = math.Random(widget.look.hashCode ^ identityHashCode(this));
  late final _regung = ValueNotifier<_Regung>((miene: Miene.fuer(widget.stimmung), lid: 0, mund: 0));
  final _atem = ValueNotifier<double>(0);

  late Miene _von = _regung.value.miene, _nach = _von;
  double _zeit = 0, _seit = 1, _lidschlag = 1.2, _silbe = 0, _silbenlaenge = 0.15, _laut = 0, _mund = 0, _blickwechsel = 3;
  Offset _blick = Offset.zero, _blickZiel = Offset.zero;
  bool _zweimal = false, _ruhig = false;

  /// Sekunden seit dem letzten nervösen Moment.
  double _nervoes = 9;
  _Tafel? _tafel;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ruhig = MediaQuery.disableAnimationsOf(context);
    _sichtbar = TickerMode.getValuesNotifier(context);
    if (_ruhig) {
      _uhr.stop();
      _takt?.cancel();
      _takt = null;
      _nach = Miene.fuer(widget.stimmung);
      _regung.value = (miene: _nach, lid: 0, mund: 0);
      _atem.value = 0;
    } else if (Schonung.an) {
      var schlaege = 0;
      _takt ??= Timer.periodic(const Duration(milliseconds: 50), (uhr) {
        final vergangen = (uhr.tick - schlaege) * 50000;
        schlaege = uhr.tick;
        if (_sichtbar.value.enabled) _lebe(Duration(microseconds: (_zeit * 1e6).round() + vergangen));
      });
    } else if (!_uhr.isActive) {
      _uhr.start();
    }
  }

  @override
  void didUpdateWidget(LebendesPortrait alt) {
    super.didUpdateWidget(alt);
    if (alt.zucken != widget.zucken) _nervoes = 0;
    if (alt.stimmung == widget.stimmung) return;
    _von = _regung.value.miene;
    _nach = Miene.fuer(widget.stimmung);
    _seit = 0;
    if (_ruhig) _regung.value = (miene: _nach, lid: 0, mund: 0);
  }

  @override
  void dispose() {
    _uhr.dispose();
    _takt?.cancel();
    _regung.dispose();
    _atem.dispose();
    _tafel?.dispose();
    super.dispose();
  }

  void _lebe(Duration seit) {
    final jetzt = seit.inMicroseconds / 1e6, dt = (jetzt - _zeit).clamp(0.0, Schonung.an ? 0.12 : 0.05);
    _zeit = jetzt;
    if (!Schonung.an) _atem.value = math.sin(jetzt * 1.5);
    _seit = math.min(1, _seit + dt / 0.38);
    // Lidschlag: 0,07 s zu, 0,11 s auf, ab und zu doppelt.
    var lid = 0.0;
    final t = jetzt - _lidschlag;
    if (t > 0) {
      lid = t < 0.07 ? t / 0.07 : 1 - (t - 0.07) / 0.11;
      if (t > 0.18) {
        lid = 0;
        _lidschlag = jetzt + (_zweimal ? 0.12 : 2.0 + _z.nextDouble() * 3.6);
        _zweimal = !_zweimal && _z.nextDouble() < 0.18;
      }
    }
    // Silben mit wechselnder Öffnung und kleinen Pausen.
    if (widget.spricht) {
      _silbe += dt;
      if (_silbe > _silbenlaenge) {
        _silbe = 0;
        final pause = _z.nextDouble() < 0.13;
        _silbenlaenge = pause ? 0.22 + _z.nextDouble() * 0.25 : 0.11 + _z.nextDouble() * 0.09;
        _laut = pause ? 0 : 0.18 + _z.nextDouble() * 0.5;
      }
    } else {
      _laut = 0;
    }
    final ziel = _laut * math.sin(math.pi * (_silbe / _silbenlaenge).clamp(0, 1));
    _mund += (ziel - _mund) * (1 - math.exp(-dt * 26));
    if (_mund < 0.004) _mund = 0;
    if (jetzt > _blickwechsel) {
      _blickZiel = _blickZiel == Offset.zero && _z.nextDouble() < 0.6 ? Offset(_z.nextDouble() * 1.1 - 0.55, _z.nextDouble() * 0.4 - 0.15) : Offset.zero;
      _blickwechsel = jetzt + (_blickZiel == Offset.zero ? 2.5 + _z.nextDouble() * 4 : 0.5 + _z.nextDouble() * 0.9);
    }
    if (widget.schaut?.value case final ziel?) {
      _blickZiel = ziel;
      _blickwechsel = jetzt + 0.4;
    }
    _blick += (_blickZiel - _blick) * (1 - math.exp(-dt * 30));
    if ((_blickZiel - _blick).distance < 0.01) _blick = _blickZiel;
    var m = Miene.mische(_von, _nach, Curves.easeInOutCubic.transform(_seit));
    var blick = m.blick + _blick;
    _nervoes += dt;
    if (_nervoes < 1.1) {
      // Zur Seite und zurück, dabei zwei schnelle Lidschläge und die Brauen kurz hoch.
      final weg = (math.sin(math.pi * (_nervoes / 1.1)) * 1.5).clamp(0.0, 1.0);
      m = Miene.mische(m, Miene.fuer(PortraitStimmung.erschrocken), 0.34 * weg);
      blick = Offset.lerp(blick, const Offset(-1.05, 0.42), weg)!;
      for (final beginn in const [0.12, 0.36]) {
        final s = (_nervoes - beginn) / 0.17;
        if (s > 0 && s < 1) lid = math.max(lid, math.sin(math.pi * s));
      }
    }
    // Gleiche Werte lösen kein neues Bild aus.
    _regung.value = (miene: m.mit(blick: blick), lid: lid, mund: _mund);
  }

  PortraitPainter _maler([_Regung? r]) => PortraitPainter(look: widget.look, background: widget.background, accent: widget.accent, kante: widget.kante, miene: r?.miene, lid: r?.lid ?? 0, mund: r?.mund ?? 0);

  @override
  Widget build(BuildContext context) {
    final dichte = MediaQuery.devicePixelRatioOf(context), ruhe = _maler();
    if (_tafel == null || _tafel!.dichte != dichte || _tafel!.groesse != widget.size || ruhe.shouldRepaint(_tafel!.maler)) {
      _tafel?.dispose();
      _tafel = _Tafel(ruhe, widget.size, dichte);
    }
    return SizedBox.square(
      dimension: widget.size,
      child: RepaintBoundary(
        child: ValueListenableBuilder(
          valueListenable: _atem,
          child: RepaintBoundary(child: CustomPaint(painter: _Lebensmaler(this, _tafel!))),
          // Atmen: Der Brustkorb hebt sich um weniger als ein Hundertstel.
          builder: (_, a, kind) => Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.diagonal3Values(1 + a * 0.0016, 1 + a * 0.0042, 1),
            child: kind,
          ),
        ),
      ),
    );
  }
}

/// Die ruhenden Ebenen einer Büste als Bilder.
class _Tafel {
  _Tafel(this.maler, this.groesse, this.dichte) {
    final size = Size.square(groesse);
    final (a, m) = maler._bereit(size);
    ui.Image bild(void Function(Canvas) male) {
      final r = ui.PictureRecorder(), c = Canvas(r)..scale(dichte);
      male(c);
      final p = r.endRecording(), i = p.toImageSync((groesse * dichte).ceil(), (groesse * dichte).ceil());
      p.dispose();
      return i;
    }

    ui.Image ebene(_Teil t) => bild((c) {
      if (t == _Teil.hinten && maler.background) maler._hintergrund(c, size);
      c.scale(groesse / 100);
      maler._imLicht(c, size, (c) => maler._bueste(c, a, m, size, {t}), mitKante: false);
    });
    hinten = ebene(_Teil.hinten);
    vorn = ebene(_Teil.vorn);
    kante = maler.kante == null
        ? null
        : bild((c) {
            c.scale(groesse / 100);
            final r = ui.PictureRecorder();
            maler._bueste(Canvas(r), a, m, size);
            maler._kantenlicht(c, const Rect.fromLTWH(0, 0, 100, 100), r.endRecording());
          });
  }

  final PortraitPainter maler;
  final double groesse, dichte;
  late final ui.Image hinten, vorn;
  late final ui.Image? kante;

  void dispose() {
    hinten.dispose();
    vorn.dispose();
    kante?.dispose();
  }
}

class _Lebensmaler extends CustomPainter {
  _Lebensmaler(this.z, this.tafel) : super(repaint: z._regung);

  final _LebendesPortraitState z;
  final _Tafel tafel;

  @override
  void paint(Canvas c, Size size) {
    void bild(ui.Image i) => c.drawImageRect(i, Offset.zero & Size(i.width.toDouble(), i.height.toDouble()), Offset.zero & Size(i.width / tafel.dichte, i.height / tafel.dichte), Paint()..filterQuality = FilterQuality.medium);
    final m = z._maler(z._regung.value);
    final (a, masse) = m._bereit(size);
    c
      ..save()
      ..clipRect(Offset.zero & size);
    bild(tafel.hinten);
    c
      ..save()
      ..scale(size.width / 100);
    m._imLicht(c, size, (c) => m._bueste(c, a, masse, size, const {_Teil.kopf}), mitKante: false);
    c.restore();
    bild(tafel.vorn);
    if (tafel.kante case final k?) bild(k);
    c.restore();
  }

  @override
  bool shouldRepaint(_Lebensmaler alt) => alt.tafel != tafel;
}
