import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String description;

  @HiveField(3)
  late DateTime deadline;

  @HiveField(4)
  late String status; // 'belum', 'sedang', 'selesai'

  @HiveField(5)
  late List<String> members;

  @HiveField(6)
  late DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.status,
    required this.members,
    required this.createdAt,
  });
}
