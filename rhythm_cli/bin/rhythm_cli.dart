import 'dart:io';
import 'dart:convert';
import 'package:args/args.dart';
import 'package:path/path.dart' as path;
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:rhythm_cli/models/schedule_block.dart';
import 'package:rhythm_cli/parsers/org_parser.dart';
import 'package:rhythm_cli/services/schedule_service.dart';

const exitSuccess = 0;
const exitNoSchedule = 1;
const exitParseError = 2;

void main(List<String> arguments) {
  tz.initializeTimeZones();
  
  final parser = ArgParser()
    ..addOption('file', 
        abbr: 'f',
        help: 'Path to the org-mode schedule file',
        defaultsTo: path.join(
          Platform.environment['HOME'] ?? '',
          '.config',
          'rhythm',
          'schedule.org'
        ))
    ..addOption('tz',
        help: 'Timezone (e.g., America/New_York)',
        defaultsTo: 'system')
    ..addOption('now',
        help: 'Override current time for testing (HH:MM format)')
    ..addFlag('json',
        help: 'Output in JSON format',
        negatable: false)
    ..addFlag('help',
        abbr: 'h',
        help: 'Show this help message',
        negatable: false);

  try {
    final results = parser.parse(arguments);

    if (results['help'] as bool) {
      print('rhythm_cli - Read daily schedule from org-mode files\n');
      print(parser.usage);
      exit(exitSuccess);
    }

    final filePath = results['file'] as String;
    final timezone = results['tz'] as String;
    final nowOverride = results['now'] as String?;
    final jsonOutput = results['json'] as bool;

    DateTime currentTime;
    if (timezone != 'system') {
      final location = tz.getLocation(timezone);
      currentTime = tz.TZDateTime.now(location);
    } else {
      currentTime = DateTime.now();
    }

    if (nowOverride != null) {
      final parts = nowOverride.split(':');
      if (parts.length != 2) {
        stderr.writeln('Error: Invalid time format. Use HH:MM');
        exit(exitParseError);
      }
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
        stderr.writeln('Error: Invalid time values. Use HH:MM with valid hours (0-23) and minutes (0-59)');
        exit(exitParseError);
      }
      currentTime = DateTime(
        currentTime.year,
        currentTime.month,
        currentTime.day,
        hour,
        minute,
      );
    }

    List<ScheduleBlock> allBlocks;
    try {
      allBlocks = OrgParser.parseFile(filePath);
    } catch (e) {
      if (e is FileSystemException) {
        stderr.writeln('Error: Schedule file not found at $filePath');
        exit(exitNoSchedule);
      }
      stderr.writeln('Error parsing file: $e');
      exit(exitParseError);
    }

    final todayBlocks = OrgParser.getTodayBlocks(allBlocks, currentTime);
    
    if (todayBlocks.isEmpty) {
      if (jsonOutput) {
        print(json.encode({'error': 'No schedule for today'}));
      } else {
        print('No schedule for today');
      }
      exit(exitNoSchedule);
    }

    final status = ScheduleService.getStatus(todayBlocks, currentTime);

    if (jsonOutput) {
      print(json.encode(status.toJson()));
    } else {
      print(status.toHumanReadable());
    }

    exit(exitSuccess);
  } on FormatException catch (e) {
    stderr.writeln('Error: ${e.message}');
    stderr.writeln('\nUse --help for usage information');
    exit(exitParseError);
  } catch (e) {
    stderr.writeln('Unexpected error: $e');
    exit(exitParseError);
  }
}
