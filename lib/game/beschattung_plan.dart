/// Eine Station, wie sie im Auftrag steht: Orte sind noch Kennungen aus
/// `raeume.json` oder `[x, y]`.
class StationsPlan {
  StationsPlan(Map<String, Object?> j)
    : ort = j['ort'],
      pause = (j['pause'] as num? ?? 0).toDouble(),
      umdrehen = j['umdrehen'] == true,
      blick = j['blick'],
      tut = j['tut'] as String?,
      traegt = j['traegt'] as String?,
      moment = j['moment'] as String?,
      drin = (j['drin'] as num? ?? 0).toDouble(),
      raus = j['raus'],
      ruft = j['ruft'] as String?,
      wartet = j['wartet'] as String?,
      tempo = (j['tempo'] as num?)?.toDouble(),
      merke = j['merke'] == true,
      sagt = j['sagt'] as String?;

  final Object? ort, raus;

  /// Himmelsrichtung (`nord`, `ost`, `sued`, `west`, `kamera`) oder ein Ort, zu dem sie schaut.
  final Object? blick;
  final double pause, drin;
  final bool umdrehen, merke;
  final String? tut, traegt, moment, ruft, wartet, sagt;
  final double? tempo;
}
