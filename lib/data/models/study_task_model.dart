import 'package:hive/hive.dart';

class StudyTask {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;

  StudyTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isExpired =>
      DateTime.now().difference(createdAt).inHours >= 24;
}

class StudyTaskAdapter extends TypeAdapter<StudyTask> {
  @override
  final int typeId = 4;

  @override
  StudyTask read(BinaryReader reader) {
    final n = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < n; i++) reader.readByte(): reader.read(),
    };
    return StudyTask(
      id: fields[0] as String,
      title: fields[1] as String,
      isCompleted: fields[2] as bool? ?? false,
      // Field 3 = createdAt (stored as ISO string). Graceful fallback for old records.
      createdAt: fields[3] != null
          ? DateTime.tryParse(fields[3] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, StudyTask obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)..write(obj.id)
      ..writeByte(1)..write(obj.title)
      ..writeByte(2)..write(obj.isCompleted)
      ..writeByte(3)..write(obj.createdAt.toIso8601String());
  }
}
