import 'package:hive/hive.dart';

part 'note.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String body;

  @HiveField(3)
  DateTime updatedAt;

  @HiveField(4)
  int syncStatus;

  @HiveField(5)
  bool isDeleted;

  @HiveField(6)
  int version;

  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.syncStatus = 1,
    this.isDeleted = false,
    this.version = 1,
  });
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json["id"],
      title: json["title"],
      body: json["body"],
      updatedAt: DateTime.parse(json["updatedAt"]),
      syncStatus: json["syncStatus"] ?? 0,
      isDeleted: json["isDeleted"] ?? false,
      version: json["version"] ?? 1,
    );
  }
  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "body": body,
      "updatedAt": updatedAt.toIso8601String(),
      "syncStatus": syncStatus,
      "isDeleted": isDeleted,
      "version": version,
    };
  }
}
