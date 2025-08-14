import 'dart:convert';
import '../models/schedule_block.dart';

class ScheduleStatus {
  final ScheduleBlock? current;
  final ScheduleBlock? next;
  final double? progress;

  ScheduleStatus({this.current, this.next, this.progress});

  String toHumanReadable() {
    if (current != null) {
      final nextInfo = next != null 
          ? ' • Next: ${next!.title} ${next!.timeRangeString}'
          : '';
      return 'Now: ${current!.title} (${current!.timeRangeString})$nextInfo';
    }
    
    if (next != null) {
      return 'Between phases • Next: ${next!.title} ${next!.timeRangeString}';
    }
    
    return 'Day complete';
  }

  Map<String, dynamic> toJson() {
    return {
      'current': current != null ? {
        'title': current!.title,
        'timeRange': current!.timeRangeString,
      } : null,
      'next': next != null ? {
        'title': next!.title,
        'timeRange': next!.timeRangeString,
      } : null,
      'progress': progress,
    };
  }
}

class ScheduleService {
  static ScheduleStatus getStatus(List<ScheduleBlock> blocks, DateTime currentTime) {
    if (blocks.isEmpty) {
      return ScheduleStatus();
    }

    blocks = blocks.where((b) => !b.isClosed).toList();
    blocks.sort((a, b) => a.startTime.compareTo(b.startTime));

    ScheduleBlock? currentBlock;
    ScheduleBlock? nextBlock;
    double? progress;

    for (final block in blocks) {
      if (block.isActive(currentTime)) {
        currentBlock = block;
        
        if (block.hasEndTime) {
          final totalMinutes = block.duration.inMinutes;
          final elapsedMinutes = currentTime.difference(block.startTime).inMinutes;
          progress = elapsedMinutes / totalMinutes;
        }
        
        final nextIndex = blocks.indexOf(block) + 1;
        if (nextIndex < blocks.length) {
          nextBlock = blocks[nextIndex];
        }
        break;
      }
    }

    if (currentBlock == null) {
      for (final block in blocks) {
        if (block.startTime.isAfter(currentTime)) {
          nextBlock = block;
          break;
        }
      }
    }

    return ScheduleStatus(
      current: currentBlock,
      next: nextBlock,
      progress: progress,
    );
  }
}