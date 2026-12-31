/// What a helper may do, from the `role` claim on their Google sign-in. Only
/// `tool/admin/set_role.py` can set it; the database rules check it again.
enum StaffRole {
  owner,
  reviewer,
  moderator;

  static StaffRole? fromClaim(Object? claim) =>
      claim is String ? values.asNameMap()[claim] : null;

  bool get canModerate => this == owner || this == moderator;
  bool get canReadAudit => this == owner;
  bool get canSwitchFeatures => this == owner;
  bool get canSendMessages => this == owner;
  bool get canEditBanner => this == owner;
  bool get canEditPrayerTimes => this == owner;

  /// Only drafts made by somebody else.
  bool get canReviewPrayerTimes => this == owner || this == reviewer;
}

/// Whoever is signed in to the panel.
class Staff {
  const Staff({required this.uid, required this.label, this.role});

  final String uid;

  /// Email or name, shown only to themselves.
  final String label;

  /// Null for someone who signed in but was never given a role.
  final StaffRole? role;
}
