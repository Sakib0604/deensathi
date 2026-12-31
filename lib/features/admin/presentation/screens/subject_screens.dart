import 'package:deensathi/core/theme/app_colors.dart';
import 'package:deensathi/core/theme/app_spacing.dart';
import 'package:deensathi/core/widgets/app_card.dart';
import 'package:deensathi/core/widgets/app_page.dart';
import 'package:deensathi/core/widgets/app_text.dart';
import 'package:deensathi/core/widgets/async_value_view.dart';
import 'package:deensathi/features/admin/domain/entities/moderation.dart';
import 'package:deensathi/features/admin/domain/entities/subject.dart';
import 'package:deensathi/features/admin/presentation/admin_text.dart';
import 'package:deensathi/features/admin/presentation/controllers/moderation_controllers.dart';
import 'package:deensathi/features/admin/presentation/widgets/admin_page.dart';
import 'package:deensathi/features/admin/presentation/widgets/case_cards.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One person: their name, whether they are blocked, and their groups.
class PersonScreen extends ConsumerWidget {
  const PersonScreen({super.key, required this.uid, required this.onOpen});

  final String uid;
  final void Function(Subject) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: AdminText.person,
    subtitle: uid,
    children: [
      AsyncValueView(
        value: ref.watch(moderatedUserProvider(uid)),
        onRetry: () => ref.invalidate(moderatedUserProvider(uid)),
        data: (user) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            PersonCard(user: user, label: AdminText.nameTitle),
            for (final id in user?.groupIds ?? const <String>[])
              _GroupRow(id: id, uid: uid, onOpen: onOpen),
          ],
        ),
      ),
    ],
  );
}

class _GroupRow extends ConsumerWidget {
  const _GroupRow({required this.id, required this.uid, required this.onOpen});

  final String id;
  final String uid;
  final void Function(Subject) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(moderatedGroupProvider(id)),
    onRetry: () => ref.invalidate(moderatedGroupProvider(id)),
    data: (group) => group == null
        ? const AppCard(child: AppText(AdminText.groupGone))
        : _card(group),
  );

  Widget _card(ModeratedGroup group) => AppCard(
    onTap: () => onOpen(GroupSubject(id)),
    child: Row(
      children: [
        const Icon(Icons.groups_outlined, color: AppColors.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(group.name, weight: FontWeight.w600),
              AppText.caption(
                AdminText.groupSummary(group.members.length, group.doneCount),
                color: AppColors.inkMuted,
              ),
            ],
          ),
        ),
        if (group.ownerUid == uid) const AdminBadge(AdminText.owner),
      ],
    ),
  );
}

/// One group with its members, each leading to their own page.
class GroupScreen extends ConsumerWidget {
  const GroupScreen({super.key, required this.id, required this.onOpen});

  final String id;
  final void Function(Subject) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppPage(
    title: AdminText.groupTitle,
    subtitle: id,
    children: [
      AsyncValueView(
        value: ref.watch(moderatedGroupProvider(id)),
        onRetry: () => ref.invalidate(moderatedGroupProvider(id)),
        data: (group) => GroupCard(
          group: group,
          onOpenMember: (uid) => onOpen(PersonSubject(uid)),
        ),
      ),
    ],
  );
}
