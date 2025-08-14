import 'dart:io';
import '../models/schedule_block.dart';

class OrgParser {
  static final RegExp _headingPattern = RegExp(r'^\*+\s+(.+)');
  static final RegExp _timestampPattern = RegExp(
      r'<(\d{4})-(\d{2})-(\d{2})\s+\w+\s+(\d{2}):(\d{2})(?:-(\d{2}):(\d{2}))?>'
  );
  static final RegExp _closedPattern = RegExp(r'CLOSED:|DONE');
  
  static List<ScheduleBlock> parseFile(String filePath) {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('File not found', filePath);
    }
    
    final content = file.readAsStringSync();
    return parseContent(content);
  }

  static List<ScheduleBlock> parseContent(String content) {
    final blocks = <ScheduleBlock>[];
    final lines = content.split('\n');
    
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      
      final headingMatch = _headingPattern.firstMatch(line);
      if (headingMatch == null || !headingMatch.group(0)!.startsWith('*')) {
        continue;
      }
      
      if (!headingMatch.group(0)!.startsWith('* ')) {
        continue;
      }
      
      final isClosed = _closedPattern.hasMatch(line);
      
      final timestampMatch = _timestampPattern.firstMatch(line);
      if (timestampMatch == null) {
        continue;
      }
      
      final titleEnd = line.indexOf('<');
      final title = titleEnd > 0 
          ? line.substring(headingMatch.group(0)!.indexOf(' ') + 1, titleEnd).trim()
          : headingMatch.group(1)!.replaceAll(_timestampPattern, '').trim();
      
      final year = int.parse(timestampMatch.group(1)!);
      final month = int.parse(timestampMatch.group(2)!);
      final day = int.parse(timestampMatch.group(3)!);
      final startHour = int.parse(timestampMatch.group(4)!);
      final startMinute = int.parse(timestampMatch.group(5)!);
      
      final startTime = DateTime(year, month, day, startHour, startMinute);
      
      DateTime? endTime;
      if (timestampMatch.group(6) != null && timestampMatch.group(7) != null) {
        final endHour = int.parse(timestampMatch.group(6)!);
        final endMinute = int.parse(timestampMatch.group(7)!);
        endTime = DateTime(year, month, day, endHour, endMinute);
        
        if (endTime.isBefore(startTime)) {
          endTime = endTime.add(const Duration(days: 1));
        }
      }
      
      blocks.add(ScheduleBlock(
        title: title,
        startTime: startTime,
        endTime: endTime,
        isClosed: isClosed,
      ));
    }
    
    blocks.sort((a, b) => a.startTime.compareTo(b.startTime));
    
    return blocks;
  }

  static List<ScheduleBlock> getTodayBlocks(List<ScheduleBlock> allBlocks, DateTime targetDate) {
    final todayBlocks = <ScheduleBlock>[];
    
    for (final block in allBlocks) {
      if (block.isClosed) continue;
      
      final blockDate = DateTime(
        block.startTime.year,
        block.startTime.month,
        block.startTime.day,
      );
      final target = DateTime(
        targetDate.year,
        targetDate.month,
        targetDate.day,
      );
      
      if (blockDate.isAtSameMomentAs(target)) {
        todayBlocks.add(block);
      }
      
      if (block.endTime != null) {
        final endDate = DateTime(
          block.endTime!.year,
          block.endTime!.month,
          block.endTime!.day,
        );
        if (endDate.isAfter(blockDate) && endDate.isAtSameMomentAs(target)) {
          todayBlocks.add(block);
        }
      }
    }
    
    return todayBlocks;
  }
}