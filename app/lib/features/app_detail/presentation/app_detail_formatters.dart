/// Formats a byte count into a human-readable Russian string (Б, КБ, МБ, ГБ).
String formatBytes(int bytes) {
  if (bytes <= 0) return "0 Б";
  const kb = 1024;
  const mb = 1024 * kb;
  const gb = 1024 * mb;
  if (bytes >= gb) {
    return "${(bytes / gb).toStringAsFixed(2)} ГБ";
  }
  if (bytes >= mb) {
    return "${(bytes / mb).toStringAsFixed(1)} МБ";
  }
  if (bytes >= kb) {
    return "${(bytes / kb).toStringAsFixed(0)} КБ";
  }
  return "$bytes Б";
}

/// Formats a build release timestamp into a short UTC date in Russian
/// (e.g. `17 дек. 2026`).
String formatReleaseDate(DateTime date) {
  const months = <String>[
    "янв.",
    "февр.",
    "мар.",
    "апр.",
    "мая",
    "июн.",
    "июл.",
    "авг.",
    "сент.",
    "окт.",
    "нояб.",
    "дек.",
  ];
  final utc = date.toUtc();
  return "${utc.day} ${months[utc.month - 1]} ${utc.year}";
}

/// Stable `Hero` tag shared between screenshot previews and the fullscreen
/// viewer for a specific application screenshot.
Object screenshotHeroTag(String appId, int index) =>
    "app_detail_screenshot:$appId:$index";
