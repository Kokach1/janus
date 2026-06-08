class Period {
  final int id;
  final String startTime;
  final String endTime;

  const Period({
    required this.id,
    required this.startTime,
    required this.endTime,
  });

  String get label => '$startTime - $endTime';

  static const List<Period> defaultPeriods = [
    Period(id: 1, startTime: '09:00', endTime: '10:00'),
    Period(id: 2, startTime: '10:00', endTime: '11:00'),
    Period(id: 3, startTime: '11:05', endTime: '12:00'),
    Period(id: 4, startTime: '13:00', endTime: '14:00'),
    Period(id: 5, startTime: '14:00', endTime: '15:00'),
    Period(id: 6, startTime: '15:05', endTime: '16:00'),
  ];

  /// Returns the period index (0-based) that is currently active, or -1 if none.
  static int currentActivePeriodIndex() {
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    for (int i = 0; i < defaultPeriods.length; i++) {
      final p = defaultPeriods[i];
      final startParts = p.startTime.split(':');
      final endParts = p.endTime.split(':');
      final startMin = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
      final endMin = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

      if (currentMinutes >= startMin && currentMinutes < endMin) {
        return i;
      }
    }
    return -1;
  }

  /// Returns the index of the next upcoming period, or -1 if no more today.
  static int nextPeriodIndex() {
    final now = DateTime.now();
    final currentMinutes = now.hour * 60 + now.minute;

    for (int i = 0; i < defaultPeriods.length; i++) {
      final p = defaultPeriods[i];
      final startParts = p.startTime.split(':');
      final startMin = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);

      if (currentMinutes < startMin) {
        return i;
      }
    }
    return -1;
  }
}
