import 'package:deensathi/features/group_khatm/domain/entities/group_khatm.dart';

/// What the owner chooses for a group.
class GroupSettings {
  const GroupSettings({
    required this.name,
    required this.splitMode,
    required this.deadline,
    required this.maxMembers,
  });

  final String name;
  final SplitMode splitMode;
  final DateTime deadline;
  final int maxMembers;
}

/// Why something is reported; no free text, so reports hold no private data.
enum ReportReason { name, behaviour, spam, other }
