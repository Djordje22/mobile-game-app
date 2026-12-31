/// A newer version of the game, as described by `release/latest.json`.
class UpdateInfo {
  const UpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.url,
    required this.sha256,
    required this.size,
    this.minVersionCode = 0,
    this.notes = const [],
  });

  final int versionCode;
  final String versionName;
  final Uri url;

  /// Lower-case hex digest of the APK.
  final String sha256;

  /// APK size in bytes.
  final int size;

  /// Older versions than this one must update before playing on.
  final int minVersionCode;
  final List<String> notes;

  /// Throws [FormatException] when a field is missing or unsafe.
  static UpdateInfo fromJson(Object? json) {
    if (json case {
      'versionCode': final int versionCode,
      'versionName': final String versionName,
      'url': final String url,
      'sha256': final String sha256,
      'size': final int size,
    }) {
      final uri = Uri.parse(url);
      if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256) || size <= 0) {
        throw const FormatException('Bad update checksum or size');
      }
      final map = json as Map<String, Object?>;
      return UpdateInfo(
        versionCode: versionCode,
        versionName: versionName,
        url: uri,
        sha256: sha256,
        size: size,
        minVersionCode: switch (map['minVersionCode']) {
          final int code => code,
          _ => 0,
        },
        notes: switch (map['notes']) {
          final List<Object?> notes => notes.whereType<String>().toList(),
          _ => const [],
        },
      );
    }
    throw const FormatException('Bad update manifest');
  }
}
