import 'dart:async';
import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/scheduler.dart';

/// Bestellt ein Bild und wartet, bis es wirklich gezeichnet ist.
///
/// Im Browser zeichnet ein eigener Faden, und `endOfFrame` meldet sich schon, wenn er den Auftrag bekommen hat. Ist er noch
/// beschäftigt, lässt er Aufträge aus: Was gezeichnet werden soll, muss also stehen bleiben, bis diese Zusage kommt.
/// Bleibt die Meldung aus, geht es nach [hoechstens] trotzdem weiter.
Future<void> wirklichGezeichnet({Duration hoechstens = const Duration(seconds: 3)}) async {
  final s = SchedulerBinding.instance, fertig = Completer<void>();
  int? seit;
  void melde(List<FrameTiming> zeiten) {
    if (seit case final ab? when !fertig.isCompleted && zeiten.any((z) => z.timestampInMicroseconds(FramePhase.buildStart) >= ab)) fertig.complete();
  }

  s
    ..addTimingsCallback(melde)
    ..addPostFrameCallback((_) => seit = s.currentSystemFrameTimeStamp.inMicroseconds)
    ..scheduleFrame();
  await fertig.future.timeout(hoechstens, onTimeout: () {});
  s.removeTimingsCallback(melde);
}
