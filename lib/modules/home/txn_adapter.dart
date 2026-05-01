import 'package:hive/hive.dart';
import 'txn_model.dart';

class TxnAdapter extends TypeAdapter<TxnModel> {
  @override
  final int typeId = 1;

  @override
  TxnModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (int i = 0; i < numOfFields; i++) {
      fields[reader.readByte()] = reader.read();
    }

    return TxnModel(
      id: fields[0] as String,
      title: fields[1] as String,
      subtitle: fields[2] as String,
      amount: fields[3] as double,
      type: TxnType.values[fields[4] as int],
      iconCodePoint: fields[5] as int,
      colorValue: fields[6] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[7] as int),

      category: (fields[8] as String?) ?? 'General',
    );
  }

  @override
  void write(BinaryWriter writer, TxnModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.subtitle)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.type.index)
      ..writeByte(5)
      ..write(obj.iconCodePoint)
      ..writeByte(6)
      ..write(obj.colorValue)
      ..writeByte(7)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(8)
      ..write(obj.category);
  }
}
