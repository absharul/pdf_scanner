import 'package:hive/hive.dart';

part 'scanned_document.g.dart';

@HiveType(typeId: 0)
class ScannedDocument extends HiveObject {
  @HiveField(0)
  late String pdfPath;

  @HiveField(1)
  late String fileName;

  @HiveField(2)
  late DateTime creationDate;

  @HiveField(3)
  late String thumbnailPath;

  @HiveField(4)
  late int pageCount;

  ScannedDocument({
    required this.pdfPath,
    required this.fileName,
    required this.creationDate,
    required this.thumbnailPath,
    this.pageCount = 1,
  });

  // Utility methods
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(creationDate);

    if (difference.inDays == 0) {
      return 'Today ${_formatTime(creationDate)}';
    } else if (difference.inDays == 1) {
      return 'Yesterday ${_formatTime(creationDate)}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${creationDate.day}/${creationDate.month}/${creationDate.year}';
    }
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${hour}:${date.minute.toString().padLeft(2, '0')} $period';
  }
}