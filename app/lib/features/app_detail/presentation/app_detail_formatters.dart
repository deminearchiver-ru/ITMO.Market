/// Formats a byte count into a human-readable string (B, KB, MB, or GB).
String formatBytes(int bytes) {
  if (bytes <= 0) return "0 B";
  const kb = 1024;
  const mb = 1024 * kb;
  const gb = 1024 * mb;
  if (bytes >= gb) {
    return "${(bytes / gb).toStringAsFixed(2)} GB";
  }
  if (bytes >= mb) {
    return "${(bytes / mb).toStringAsFixed(1)} MB";
  }
  if (bytes >= kb) {
    return "${(bytes / kb).toStringAsFixed(0)} KB";
  }
  return "$bytes B";
}

/// Formats a build release timestamp into a short UTC date (e.g. `Dec 17, 2026`).
String formatReleaseDate(DateTime date) {
  const months = <String>[
    "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec",
  ];
  final utc = date.toUtc();
  return "${months[utc.month - 1]} ${utc.day}, ${utc.year}";
}

/// Stable `Hero` tag shared between screenshot previews and the fullscreen
/// viewer for a specific application screenshot.
Object screenshotHeroTag(String appId, int index) =>
    "app_detail_screenshot:$appId:$index";
