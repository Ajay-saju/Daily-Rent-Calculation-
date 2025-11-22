// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_record_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DailyRecordAdapter extends TypeAdapter<DailyRecord> {
  @override
  final int typeId = 1;

  @override
  DailyRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyRecord(
      id: fields[0] as String,
      mobileNumber: fields[1] as String,
      date: fields[2] as DateTime,
      totalEarnings: fields[3] as double,
      cashCollected: fields[4] as double,
      totalTolls: fields[5] as double,
      totalRides: fields[6] as int,
      ridesRates: fields[7] as double,
      excessCash: fields[8] as double,
      serviceFees: fields[9] as double,
    );
  }

  @override
  void write(BinaryWriter writer, DailyRecord obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.mobileNumber)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.totalEarnings)
      ..writeByte(4)
      ..write(obj.cashCollected)
      ..writeByte(5)
      ..write(obj.totalTolls)
      ..writeByte(6)
      ..write(obj.totalRides)
      ..writeByte(7)
      ..write(obj.ridesRates)
      ..writeByte(8)
      ..write(obj.excessCash)
      ..writeByte(9)
      ..write(obj.serviceFees);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
