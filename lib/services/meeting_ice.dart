/// A second browser on the same computer often only receives a hidden
/// ".local" address. Copying that note to 127.0.0.1 lets the two browsers meet.
String? loopbackCandidate(String value) {
  final match = RegExp(
    r'^candidate:(\S+) (\d+) (\S+) (\d+) (\S+) (\d+) typ host\b(.*)$',
  ).firstMatch(value);
  if (match == null) {
    return null;
  }
  final address = match.group(5)!;
  if (address == '127.0.0.1' || address == '::1') {
    return null;
  }
  return 'candidate:${match.group(1)} ${match.group(2)} ${match.group(3)} '
      '2130706431 127.0.0.1 ${match.group(6)} typ host${match.group(7)}';
}
