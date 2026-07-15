// ─────────────────────────────────────────────
//  ModuleEntity – a group of lessons
// ─────────────────────────────────────────────
class ModuleEntity {
  final int index;
  final String id;
  final String name;        // Tamil
  final String subtitle;    // English
  final String emoji;
  final bool isImplemented; // false = placeholder
  final List<String> lessonIds;

  const ModuleEntity({
    required this.index,
    required this.id,
    required this.name,
    required this.subtitle,
    required this.emoji,
    required this.isImplemented,
    required this.lessonIds,
  });
}
