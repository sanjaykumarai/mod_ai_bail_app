// GENERATED - Manually written for compatibility without running build_runner.
// ignore_for_file: type=lint
part of 'prediction_record.dart';

class PredictionRecordAdapter extends TypeAdapter<PredictionRecord> {
  @override
  final int typeId = 0;

  @override
  PredictionRecord read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PredictionRecord(
      id:          fields[0]  as String,
      firNumber:   fields[1]  as String,
      crimeType:   fields[2]  as String,
      severity:    fields[3]  as String,
      age:         fields[4]  as int,
      gender:      fields[5]  as String,
      priorCases:  fields[6]  as int,
      prediction:  fields[7]  as String,
      probability: fields[8]  as double,
      confidence:  fields[9]  as String,
      topFactors:  (fields[10] as List).cast<String>(),
      explanation: fields[11] as String,
      createdAt:   fields[12] as DateTime,
      state:       fields[13] as String,
      riskLevel:   fields[14] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PredictionRecord obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)  ..write(obj.id)
      ..writeByte(1)  ..write(obj.firNumber)
      ..writeByte(2)  ..write(obj.crimeType)
      ..writeByte(3)  ..write(obj.severity)
      ..writeByte(4)  ..write(obj.age)
      ..writeByte(5)  ..write(obj.gender)
      ..writeByte(6)  ..write(obj.priorCases)
      ..writeByte(7)  ..write(obj.prediction)
      ..writeByte(8)  ..write(obj.probability)
      ..writeByte(9)  ..write(obj.confidence)
      ..writeByte(10) ..write(obj.topFactors)
      ..writeByte(11) ..write(obj.explanation)
      ..writeByte(12) ..write(obj.createdAt)
      ..writeByte(13) ..write(obj.state)
      ..writeByte(14) ..write(obj.riskLevel);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PredictionRecordAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
