enum PriorityLevel {
  high,
  medium,
  low,
}

class PriorityResult {
  final PriorityLevel level;
  final String reason;

  const PriorityResult({
    required this.level,
    required this.reason,
  });

  String get label {
    switch (level) {
      case PriorityLevel.high:
        return 'High';
      case PriorityLevel.medium:
        return 'Medium';
      case PriorityLevel.low:
        return 'Low';
    }
  }
}

class ReportPriority {
  static PriorityResult calculate({
    required String category,
    required String status,
    required DateTime createdAt,
    DateTime? now,
  }) {
    if (status == 'Resolved') {
      return const PriorityResult(
        level: PriorityLevel.low,
        reason: 'This issue has already been resolved.',
      );
    }

    PriorityLevel base;
    String reason;

    switch (category) {
      case 'Electricity':
      case 'Water Supply':
        base = PriorityLevel.high;
        reason = '$category issues may affect essential public services.';
        break;

      case 'Roads':
      case 'Drainage':
      case 'Garbage':
      case 'Street Lights':
        base = PriorityLevel.medium;
        reason = '$category issues require timely civic attention.';
        break;

      default:
        base = PriorityLevel.low;
        reason = 'This issue follows the standard processing queue.';
    }

    final elapsed = (now ?? DateTime.now()).difference(createdAt);
    final overdue = elapsed >= const Duration(days: 3);

    if (overdue && base != PriorityLevel.high) {
      return PriorityResult(
        level: base == PriorityLevel.medium
            ? PriorityLevel.high
            : PriorityLevel.medium,
        reason:
            '$reason Unresolved for at least 3 days, so priority was increased.',
      );
    }

    return PriorityResult(
      level: base,
      reason: reason,
    );
  }
}
