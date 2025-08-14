import 'package:test/test.dart';
import 'package:rhythm_cli/models/schedule_block.dart';
import 'package:rhythm_cli/services/schedule_service.dart';

void main() {
  group('ScheduleService', () {
    test('identifies current block', () {
      final blocks = [
        ScheduleBlock(
          title: 'Morning Focus',
          startTime: DateTime(2025, 8, 14, 9, 0),
          endTime: DateTime(2025, 8, 14, 11, 0),
        ),
        ScheduleBlock(
          title: 'Lunch',
          startTime: DateTime(2025, 8, 14, 12, 0),
          endTime: DateTime(2025, 8, 14, 13, 0),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 10, 0);
      final status = ScheduleService.getStatus(blocks, currentTime);
      
      expect(status.current?.title, 'Morning Focus');
      expect(status.next?.title, 'Lunch');
      expect(status.progress, isNotNull);
      expect(status.progress! > 0.4 && status.progress! < 0.6, true);
    });

    test('identifies between phases', () {
      final blocks = [
        ScheduleBlock(
          title: 'Morning Focus',
          startTime: DateTime(2025, 8, 14, 9, 0),
          endTime: DateTime(2025, 8, 14, 11, 0),
        ),
        ScheduleBlock(
          title: 'Lunch',
          startTime: DateTime(2025, 8, 14, 12, 0),
          endTime: DateTime(2025, 8, 14, 13, 0),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 11, 30);
      final status = ScheduleService.getStatus(blocks, currentTime);
      
      expect(status.current, isNull);
      expect(status.next?.title, 'Lunch');
      expect(status.progress, isNull);
    });

    test('identifies day complete', () {
      final blocks = [
        ScheduleBlock(
          title: 'Morning Focus',
          startTime: DateTime(2025, 8, 14, 9, 0),
          endTime: DateTime(2025, 8, 14, 11, 0),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 18, 0);
      final status = ScheduleService.getStatus(blocks, currentTime);
      
      expect(status.current, isNull);
      expect(status.next, isNull);
      expect(status.toHumanReadable(), 'Day complete');
    });

    test('calculates progress correctly', () {
      final blocks = [
        ScheduleBlock(
          title: 'Two Hour Block',
          startTime: DateTime(2025, 8, 14, 10, 0),
          endTime: DateTime(2025, 8, 14, 12, 0),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 11, 0);
      final status = ScheduleService.getStatus(blocks, currentTime);
      
      expect(status.progress, 0.5);
    });

    test('handles blocks without end time', () {
      final blocks = [
        ScheduleBlock(
          title: 'Meeting',
          startTime: DateTime(2025, 8, 14, 14, 0),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 14, 0);
      final status = ScheduleService.getStatus(blocks, currentTime);
      
      expect(status.current?.title, 'Meeting');
      expect(status.progress, isNull);
    });

    test('formats human readable output correctly', () {
      final blocks = [
        ScheduleBlock(
          title: 'Morning Focus',
          startTime: DateTime(2025, 8, 14, 9, 0),
          endTime: DateTime(2025, 8, 14, 11, 0),
        ),
        ScheduleBlock(
          title: 'Admin Sweep',
          startTime: DateTime(2025, 8, 14, 11, 15),
          endTime: DateTime(2025, 8, 14, 11, 45),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 10, 0);
      final status = ScheduleService.getStatus(blocks, currentTime);
      
      expect(status.toHumanReadable(), 
        'Now: Morning Focus (09:00–11:00) • Next: Admin Sweep 11:15–11:45');
    });

    test('formats JSON output correctly', () {
      final blocks = [
        ScheduleBlock(
          title: 'Morning Focus',
          startTime: DateTime(2025, 8, 14, 9, 0),
          endTime: DateTime(2025, 8, 14, 11, 0),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 10, 0);
      final status = ScheduleService.getStatus(blocks, currentTime);
      final json = status.toJson();
      
      expect(json['current'], isNotNull);
      expect(json['current']['title'], 'Morning Focus');
      expect(json['current']['timeRange'], '09:00–11:00');
      expect(json['progress'], 0.5);
    });

    test('skips closed blocks', () {
      final blocks = [
        ScheduleBlock(
          title: 'Closed Task',
          startTime: DateTime(2025, 8, 14, 9, 0),
          endTime: DateTime(2025, 8, 14, 11, 0),
          isClosed: true,
        ),
        ScheduleBlock(
          title: 'Open Task',
          startTime: DateTime(2025, 8, 14, 10, 0),
          endTime: DateTime(2025, 8, 14, 12, 0),
        ),
      ];
      
      final currentTime = DateTime(2025, 8, 14, 10, 30);
      final status = ScheduleService.getStatus(blocks, currentTime);
      
      expect(status.current?.title, 'Open Task');
    });
  });
}