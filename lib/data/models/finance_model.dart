import 'package:hive/hive.dart';

class FinanceModel {
  final String id;
  final String title;
  final double amount;
  final DateTime date;

  FinanceModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
  });
}

class FinanceModelAdapter extends TypeAdapter<FinanceModel> {
  @override
  final int typeId = 2;

  @override
  FinanceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FinanceModel(
      id: fields[0] as String,
      title: fields[1] as String,
      amount: fields[2] as double,
      date: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, FinanceModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.date);
  }
}
