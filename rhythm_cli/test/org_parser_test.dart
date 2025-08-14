import 'package:test/test.dart';
import 'package:rhythm_cli/parsers/org_parser.dart';
import 'package:rhythm_cli/models/schedule_block.dart';

void main() {
  group('OrgParser', () {
    test('parses basic timestamp', () {
      const content = '''
* Morning Focus <2025-08-14 Thu 09:00>
* Lunch Break <2025-08-14 Thu 12:00>
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 2);
      expect(blocks[0].title, 'Morning Focus');
      expect(blocks[0].startTime.hour, 9);
      expect(blocks[0].startTime.minute, 0);
      expect(blocks[0].hasEndTime, false);
    });

    test('parses time ranges', () {
      const content = '''
* Morning Focus <2025-08-14 Thu 09:00-11:00>
* Admin Sweep <2025-08-14 Thu 11:15-11:45>
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 2);
      expect(blocks[0].title, 'Morning Focus');
      expect(blocks[0].startTime.hour, 9);
      expect(blocks[0].endTime?.hour, 11);
      expect(blocks[0].hasEndTime, true);
      
      expect(blocks[1].title, 'Admin Sweep');
      expect(blocks[1].startTime.hour, 11);
      expect(blocks[1].startTime.minute, 15);
      expect(blocks[1].endTime?.hour, 11);
      expect(blocks[1].endTime?.minute, 45);
    });

    test('ignores closed/done items', () {
      const content = '''
* Morning Focus <2025-08-14 Thu 09:00-11:00>
* DONE Review Meeting <2025-08-14 Thu 10:00>
* Admin Sweep <2025-08-14 Thu 11:15> CLOSED: [2025-08-14 Thu 11:30]
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 3);
      expect(blocks[0].isClosed, false);
      expect(blocks[1].isClosed, true);
      expect(blocks[2].isClosed, true);
    });

    test('ignores non-top-level headings', () {
      const content = '''
* Morning Focus <2025-08-14 Thu 09:00>
** Sub-task <2025-08-14 Thu 09:30>
*** Deep nested <2025-08-14 Thu 09:45>
* Lunch <2025-08-14 Thu 12:00>
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 2);
      expect(blocks[0].title, 'Morning Focus');
      expect(blocks[1].title, 'Lunch');
    });

    test('handles overnight spans', () {
      const content = '''
* Late Night Work <2025-08-14 Thu 23:00-02:00>
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 1);
      expect(blocks[0].startTime.day, 14);
      expect(blocks[0].startTime.hour, 23);
      expect(blocks[0].endTime?.day, 15);
      expect(blocks[0].endTime?.hour, 2);
    });

    test('sorts blocks by start time', () {
      const content = '''
* Lunch <2025-08-14 Thu 12:00>
* Morning Focus <2025-08-14 Thu 09:00>
* Evening Review <2025-08-14 Thu 18:00>
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 3);
      expect(blocks[0].title, 'Morning Focus');
      expect(blocks[1].title, 'Lunch');
      expect(blocks[2].title, 'Evening Review');
    });

    test('filters today blocks correctly', () {
      const content = '''
* Yesterday Task <2025-08-13 Wed 10:00>
* Morning Focus <2025-08-14 Thu 09:00>
* Tomorrow Task <2025-08-15 Fri 10:00>
* Another Today Task <2025-08-14 Thu 14:00>
''';
      final blocks = OrgParser.parseContent(content);
      final targetDate = DateTime(2025, 8, 14);
      final todayBlocks = OrgParser.getTodayBlocks(blocks, targetDate);
      
      expect(todayBlocks.length, 2);
      expect(todayBlocks[0].title, 'Morning Focus');
      expect(todayBlocks[1].title, 'Another Today Task');
    });

    test('handles missing end time', () {
      const content = '''
* Meeting <2025-08-14 Thu 14:00>
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 1);
      expect(blocks[0].hasEndTime, false);
      expect(blocks[0].timeRangeString, 'at 14:00');
    });

    test('handles overlapping blocks', () {
      const content = '''
* Block A <2025-08-14 Thu 09:00-11:00>
* Block B <2025-08-14 Thu 10:00-12:00>
''';
      final blocks = OrgParser.parseContent(content);
      
      expect(blocks.length, 2);
      
      final time = DateTime(2025, 8, 14, 10, 30);
      expect(blocks[0].containsTime(time), true);
      expect(blocks[1].containsTime(time), true);
    });
  });
}