// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProgressModelAdapter extends TypeAdapter<ProgressModel> {
  @override
  final int typeId = 0;

  @override
  ProgressModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProgressModel(
      totalStars: fields[0] as int? ?? 0,
      completedLessons: (fields[1] as List?)?.cast<String>(),
      unlockedLessons: (fields[2] as List?)?.cast<String>(),
      accuracyMap: (fields[3] as Map?)?.cast<String, double>(),
      totalPracticeSeconds: fields[4] as int? ?? 0,
      badgesEarned: fields[5] as int? ?? 0,
      soundEnabled: fields[6] as bool? ?? true,
      animationsEnabled: fields[7] as bool? ?? true,
      largeFontEnabled: fields[8] as bool? ?? false,
      attemptMap: (fields[9] as Map?)?.cast<String, int>(),
    );
  }

  @override
  void write(BinaryWriter writer, ProgressModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.totalStars)
      ..writeByte(1)
      ..write(obj.completedLessons)
      ..writeByte(2)
      ..write(obj.unlockedLessons)
      ..writeByte(3)
      ..write(obj.accuracyMap)
      ..writeByte(4)
      ..write(obj.totalPracticeSeconds)
      ..writeByte(5)
      ..write(obj.badgesEarned)
      ..writeByte(6)
      ..write(obj.soundEnabled)
      ..writeByte(7)
      ..write(obj.animationsEnabled)
      ..writeByte(8)
      ..write(obj.largeFontEnabled)
      ..writeByte(9)
      ..write(obj.attemptMap);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
