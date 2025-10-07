// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scanned_document.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ScannedDocumentAdapter extends TypeAdapter<ScannedDocument> {
  @override
  final int typeId = 0;

  @override
  ScannedDocument read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScannedDocument(
      pdfPath: fields[0] as String,
      fileName: fields[1] as String,
      creationDate: fields[2] as DateTime,
      thumbnailPath: fields[3] as String,
      pageCount: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ScannedDocument obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.pdfPath)
      ..writeByte(1)
      ..write(obj.fileName)
      ..writeByte(2)
      ..write(obj.creationDate)
      ..writeByte(3)
      ..write(obj.thumbnailPath)
      ..writeByte(4)
      ..write(obj.pageCount);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannedDocumentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
