String twoDigits(int value) => value.toString().padLeft(2, '0');

String compactTimestamp(DateTime value) {
  final local = value.toLocal();
  return '${local.year}${twoDigits(local.month)}${twoDigits(local.day)}-'
      '${twoDigits(local.hour)}${twoDigits(local.minute)}${twoDigits(local.second)}';
}

String readableTimestamp(DateTime value) {
  final local = value.toLocal();
  return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
      '${twoDigits(local.hour)}:${twoDigits(local.minute)}:${twoDigits(local.second)}';
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  final mb = kb / 1024;
  if (mb < 1024) return '${mb.toStringAsFixed(2)} MB';
  final gb = mb / 1024;
  return '${gb.toStringAsFixed(2)} GB';
}
