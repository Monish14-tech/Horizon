import 'package:hive/hive.dart';

@HiveType(typeId: 0)
enum RepeatType {
  @HiveField(0) once,
  @HiveField(1) daily,
  @HiveField(2) weekdays,
  @HiveField(3) weekly,
}

@HiveType(typeId: 1)
class Reminder extends HiveObject {
  @HiveField(0) String id;
  @HiveField(1) String title;
  @HiveField(2) String emoji;
  @HiveField(3) String note;
  @HiveField(4) int    hour;    // 0–23
  @HiveField(5) int    minute;  // 0–59
  @HiveField(6) RepeatType repeat;
  @HiveField(7) bool   active;
  @HiveField(8) DateTime createdAt;
  @HiveField(9) DateTime? lastFired;

  Reminder({
    required this.id,
    required this.title,
    required this.emoji,
    this.note = '',
    required this.hour,
    required this.minute,
    this.repeat = RepeatType.daily,
    this.active = true,
    required this.createdAt,
    this.lastFired,
  });

  String get formattedTime {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final ampm = hour < 12 ? 'AM' : 'PM';
    return '$h:$m $ampm';
  }

  String get repeatLabel {
    switch (repeat) {
      case RepeatType.once:     return 'Once';
      case RepeatType.daily:    return 'Daily';
      case RepeatType.weekdays: return 'Weekdays';
      case RepeatType.weekly:   return 'Weekly';
    }
  }

  DateTime get nextFireTime {
    final now = DateTime.now();
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);
    if (!candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    if (repeat == RepeatType.weekdays) {
      while (candidate.weekday == DateTime.saturday ||
             candidate.weekday == DateTime.sunday) {
        candidate = candidate.add(const Duration(days: 1));
      }
    }
    return candidate;
  }

  String get nextFireLabel {
    final diff = nextFireTime.difference(DateTime.now());
    final mins = diff.inMinutes;
    final hrs  = diff.inHours;
    final days = diff.inDays;
    if (mins < 60) return 'in $mins min${mins != 1 ? 's' : ''}';
    if (hrs  < 24) return 'in $hrs hr${hrs != 1 ? 's' : ''}';
    return 'in $days day${days != 1 ? 's' : ''}';
  }

  Reminder copyWith({
    String? title, String? emoji, String? note,
    int? hour, int? minute, RepeatType? repeat, bool? active,
  }) {
    return Reminder(
      id: id, createdAt: createdAt,
      title:    title    ?? this.title,
      emoji:    emoji    ?? this.emoji,
      note:     note     ?? this.note,
      hour:     hour     ?? this.hour,
      minute:   minute   ?? this.minute,
      repeat:   repeat   ?? this.repeat,
      active:   active   ?? this.active,
    );
  }
}

class RepeatTypeAdapter extends TypeAdapter<RepeatType> {
  @override
  final int typeId = 0;

  @override
  RepeatType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0: return RepeatType.once;
      case 1: return RepeatType.daily;
      case 2: return RepeatType.weekdays;
      case 3: return RepeatType.weekly;
      default: return RepeatType.daily;
    }
  }

  @override
  void write(BinaryWriter writer, RepeatType obj) {
    switch (obj) {
      case RepeatType.once: writer.writeByte(0); break;
      case RepeatType.daily: writer.writeByte(1); break;
      case RepeatType.weekdays: writer.writeByte(2); break;
      case RepeatType.weekly: writer.writeByte(3); break;
    }
  }
}

class ReminderAdapter extends TypeAdapter<Reminder> {
  @override
  final int typeId = 1;

  @override
  Reminder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Reminder(
      id: fields[0] as String,
      title: fields[1] as String,
      emoji: fields[2] as String,
      note: fields[3] as String,
      hour: fields[4] as int,
      minute: fields[5] as int,
      repeat: fields[6] as RepeatType,
      active: fields[7] as bool,
      createdAt: fields[8] as DateTime,
      lastFired: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Reminder obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.title)
      ..writeByte(2)..write(obj.emoji)
      ..writeByte(3)..write(obj.note)
      ..writeByte(4)..write(obj.hour)
      ..writeByte(5)..write(obj.minute)
      ..writeByte(6)..write(obj.repeat)
      ..writeByte(7)..write(obj.active)
      ..writeByte(8)..write(obj.createdAt)
      ..writeByte(9)..write(obj.lastFired);
  }
}

