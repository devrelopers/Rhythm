import 'package:intl/intl.dart';

class ScheduleBlock {
  final String title;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isClosed;

  ScheduleBlock({
    required this.title,
    required this.startTime,
    this.endTime,
    this.isClosed = false,
  });

  bool get hasEndTime => endTime != null;

  Duration get duration {
    if (endTime == null) return Duration.zero;
    return endTime!.difference(startTime);
  }

  bool containsTime(DateTime time) {
    if (endTime == null) {
      return time.isAtSameMomentAs(startTime);
    }
    return time.isAfter(startTime) && time.isBefore(endTime!) ||
        time.isAtSameMomentAs(startTime) ||
        time.isAtSameMomentAs(endTime!);
  }

  bool isActive(DateTime currentTime) {
    if (isClosed) return false;
    return containsTime(currentTime);
  }

  String get timeRangeString {
    final timeFormat = DateFormat('HH:mm');
    final start = timeFormat.format(startTime);
    if (endTime == null) {
      return 'at $start';
    }
    final end = timeFormat.format(endTime!);
    return '$start–$end';
  }

  @override
  String toString() {
    return '$title ($timeRangeString)';
  }
}