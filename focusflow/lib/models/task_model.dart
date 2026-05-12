import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 0)
enum SessionType {
  @HiveField(0)
  morning,
  @HiveField(1)
  office,
  @HiveField(2)
  evening,
}

@HiveType(typeId: 1)
class Task extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String label;

  @HiveField(2)
  SessionType session;

  @HiveField(3)
  bool isDone;

  @HiveField(4)
  String priority; // 'high', 'mid', 'low'

  @HiveField(5)
  String? deadline;

  @HiveField(6)
  bool isDefault;

  @HiveField(7)
  int sortOrder;

  Task({
    required this.id,
    required this.label,
    required this.session,
    this.isDone = false,
    this.priority = 'mid',
    this.deadline,
    this.isDefault = false,
    this.sortOrder = 0,
  });

  Task copyWith({bool? isDone, String? priority, String? deadline}) {
    return Task(
      id: id,
      label: label,
      session: session,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      isDefault: isDefault,
      sortOrder: sortOrder,
    );
  }
}
