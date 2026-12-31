import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/motion/swap_text.dart';
import '../../core/motion/touch_surface.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/joined_label.dart';
import '../../core/widgets/animated_xp_progress.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_dialog.dart';
import '../../core/widgets/app_icon_button.dart';
import '../../core/widgets/app_scaffold.dart';
import '../../core/widgets/app_sheet.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/app_text_field.dart';
import '../../core/widgets/fit_line.dart';
import '../../core/widgets/shine_sweep.dart';
import '../../core/widgets/skeleton_list.dart';
import '../../data/models/enums.dart';
import '../../data/repositories/gamification_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/current_date_provider.dart';
import '../../providers/gamification_providers.dart';
import '../../providers/repository_providers.dart';
import '../../providers/task_providers.dart';
import 'streak_history_strip.dart';

/// Key kartu profil (maskot + nama + baris level).
const Key profileCardKey = ValueKey('profile-card');

/// Key lingkaran maskot/avatar di dalam kartu profil.
const Key profileMascotKey = ValueKey('profile-mascot');

/// Key baris `Level {n}` + XP bar.
const Key profileLevelPillKey = ValueKey('profile-level-pill');

/// Key baris tiga stat tile.
const Key profileStatRowKey = ValueKey('profile-stat-row');

/// Key grid koleksi badge.
const Key profileBadgeGridKey = ValueKey('profile-badge-grid');

/// Key grid koleksi kosmetik.
const Key profileCosmeticsGridKey = ValueKey('profile-cosmetics-grid');

/// Key satu kartu badge.
Key profileBadgeTileKey(StreakRank rank) =>
    ValueKey('profile-badge-${rank.name}');

/// Key satu kartu kosmetik.
Key profileCosmeticTileKey(int milestone) =>
    ValueKey('profile-cosmetic-$milestone');

const _avatarIconPalette = [
  Icons.eco_rounded,
  Icons.local_florist_rounded,
  Icons.forest_rounded,
  Icons.park_rounded,
  Icons.grass_rounded,
  Icons.spa_rounded,
];

String _avatarIdForMilestone(int milestone) => 'level$milestone';

IconData _avatarIconFor(String avatarId) {
  if (avatarId == 'default') return Icons.person_rounded;
  final milestone = int.tryParse(avatarId.replaceFirst('level', '')) ?? 0;
  if (milestone <= 0) return Icons.person_rounded;
  final index = (milestone ~/ 10 - 1) % _avatarIconPalette.length;
  return _avatarIconPalette[index];
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// Jarak antar blok layar — `spacing.lg`.
  static const double _blockGap = 16;

  /// Jarak judul section ke koleksinya — `spacing.sm`.
  static const double _headingGap = 8;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final streak = ref.watch(streakStateProvider).valueOrNull;
    final badgesAsync = ref.watch(badgesProvider);
    final cosmeticsAsync = ref.watch(cosmeticsProvider);
    final todayTasks = ref.watch(todayTasksProvider).valueOrNull;
    final today = ref.watch(currentDateProvider);
    final l10n = AppLocalizations.of(context)!;

    final avatarId = profile?.avatarId ?? 'default';
    final name = (profile == null || profile.name.trim().isEmpty)
        ? l10n.noNamePlaceholder
        : profile.name;

    // Hitungan hanya ditampilkan setelah stream benar-benar punya nilai, supaya
    // judul section tidak sesaat mengklaim "0 dari 6".
    final unlockedBadges = badgesAsync.valueOrNull;
    final unlockedCosmetics = cosmeticsAsync.valueOrNull;
    final completedToday =
        todayTasks?.where((task) => task.isCompleted).length ?? 0;
    final numbers = NumberFormat.decimalPattern(l10n.localeName);
    final large = MediaQuery.textScalerOf(context).scale(1) > 1.3;

    return AppScaffold(
      title: l10n.profileScreenTitle,
      actions: [
        AppIconButton(
          icon: const Icon(Icons.person_rounded),
          tooltip: l10n.changeAvatarTooltip,
          onPressed: profile == null
              ? null
              : () => _openAvatarPicker(
                  context,
                  ref,
                  currentAvatarId: profile.avatarId,
                  unlockedMilestones:
                      cosmeticsAsync.valueOrNull
                          ?.map((c) => c.levelMilestone)
                          .toList() ??
                      const [],
                ),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppScaffold.gutter,
          AppScaffold.gutter,
          AppScaffold.gutter,
          24, // spacing.xl
        ),
        children: [
          _ProfileCard(
            // Baru dihitung berubah setelah datanya ada, jadi membuka layar
            // tidak menggerakkan nama dan level pengganti sementara.
            key: ValueKey(profile == null),
            avatarId: avatarId,
            name: name,
            level: profile?.level ?? 1,
            xp: profile?.xp ?? 0,
            joinedLabel: profile == null
                ? null
                : joinedLabel(profile.createdAt, today, l10n),
            onEditName: profile == null
                ? null
                : () => _openRenameDialog(context, ref, profile.name),
          ),
          const SizedBox(height: _blockGap),
          LayoutBuilder(
            builder: (context, box) {
              final width = large ? box.maxWidth : (box.maxWidth - 16) / 3;
              return Wrap(
                key: profileStatRowKey,
                spacing: 8,
                runSpacing: 8,
                children: [
                  SizedBox(
                    width: width,
                    child: _StatTile(
                      key: ValueKey(streak == null),
                      icon: Icons.local_fire_department_rounded,
                      value: streak == null
                          ? l10n.statsValueDash
                          : numbers.format(streak.currentStreak),
                      label: l10n.profileStreakDaysLabel,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _StatTile(
                      key: ValueKey(todayTasks == null),
                      icon: Icons.check_rounded,
                      value: todayTasks == null
                          ? l10n.statsValueDash
                          : numbers.format(completedToday),
                      label: l10n.profileTasksDoneTodayLabel,
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _StatTile(
                      key: ValueKey(unlockedBadges == null),
                      icon: Icons.military_tech_rounded,
                      value: unlockedBadges == null
                          ? l10n.statsValueDash
                          : numbers.format(unlockedBadges.length),
                      label: unlockedBadges?.length == 1
                          ? l10n.profileBadgeSingle
                          : l10n.profileBadgesLabel,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: _blockGap),
          // Riwayat 7 hari: menjawab "kenapa streak tidak naik" dengan
          // menunjukkan hari yang bolong, bukan sekadar angka.
          const StreakHistoryStrip(),
          const SizedBox(height: _blockGap),
          if (streak != null && streak.freezeCount > 0) ...[
            _FreezeInfo(
              freezeCount: streak.freezeCount,
              freezeProgressDays: streak.freezeProgressDays,
            ),
            const SizedBox(height: _blockGap),
          ],
          _SectionHeading(
            title: l10n.badgeCollectionTitle,
            trailing: unlockedBadges == null
                ? null
                : l10n.badgesUnlockedCount(
                    unlockedBadges.length,
                    StreakRank.values.length,
                  ),
          ),
          const SizedBox(height: _headingGap),
          badgesAsync.when(
            data: (badges) => _BadgeGrid(
              unlockedRanks: badges.map((b) => b.rank).toSet(),
              streak: streak?.currentStreak,
            ),
            loading: () => const SkeletonList(rows: 2),
            error: (_, _) => Text(l10n.stateErrorMessage),
          ),
          const SizedBox(height: _blockGap),
          _SectionHeading(
            title: l10n.avatarCollectionTitle,
            trailing: unlockedCosmetics == null
                ? null
                : l10n.cosmeticsUnlockedCount(unlockedCosmetics.length),
          ),
          const SizedBox(height: _headingGap),
          cosmeticsAsync.when(
            data: (cosmetics) => _CosmeticGrid(
              unlockedMilestones: cosmetics
                  .map((c) => c.levelMilestone)
                  .toList(),
            ),
            loading: () => const SkeletonList(rows: 2),
            error: (_, _) => Text(l10n.stateErrorMessage),
          ),
        ],
      ),
    );
  }

  Future<void> _openRenameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentName,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final name = ValueNotifier(currentName);
    final navigator = Navigator.of(context);
    void submit() {
      final trimmed = name.value.trim();
      if (trimmed.isNotEmpty) navigator.pop(trimmed);
    }

    final newName = await showAppDialog<String>(
      context,
      title: l10n.editNameDialogTitle,
      content: AppTextField(
        initialValue: currentName,
        autofocus: true,
        labelText: l10n.fieldNameLabel,
        textInputAction: TextInputAction.done,
        onChanged: (value) => name.value = value,
        onFieldSubmitted: (_) => submit(),
      ),
      actions: [
        AppButton.ghost(label: l10n.cancelButton, onPressed: navigator.pop),
        ValueListenableBuilder(
          valueListenable: name,
          builder: (context, value, _) => AppButton.primary(
            label: l10n.saveButton,
            onPressed: value.trim().isEmpty ? null : submit,
          ),
        ),
      ],
    );

    if (newName == null || newName == currentName || !context.mounted) return;
    await _store(
      context,
      () => ref.read(gamificationRepositoryProvider).updateName(newName),
    );
  }

  Future<void> _store(
    BuildContext context,
    Future<void> Function() write,
  ) async {
    try {
      await write();
    } catch (error) {
      debugPrint('profile: saving failed: $error');
      if (!context.mounted) return;
      showAppSnackbar(context, AppLocalizations.of(context)!.saveFailed);
    }
  }

  Future<void> _openAvatarPicker(
    BuildContext context,
    WidgetRef ref, {
    required String currentAvatarId,
    required List<int> unlockedMilestones,
  }) async {
    final options = [
      'default',
      ...unlockedMilestones.map(_avatarIdForMilestone),
    ];

    final selected = await showAppSheet<String>(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Wrap(
          spacing: 12, // spacing.md
          runSpacing: 12, // spacing.md
          children: [
            for (final avatarId in options)
              _AvatarOption(
                avatarId: avatarId,
                selected: avatarId == currentAvatarId,
                onTap: () => Navigator.of(context).pop(avatarId),
              ),
          ],
        ),
      ),
    );

    if (selected == null || !context.mounted) return;
    await _store(
      context,
      () => ref.read(gamificationRepositoryProvider).updateAvatar(selected),
    );
  }
}

/// Kartu profil board `06 Profil`: maskot dalam lingkaran, nama Fredoka,
/// lalu satu baris `primary` berisi `Level {n}` + XP bar.
///
/// Board mengukur radius 22dp dan padding 20dp. Token terdekat untuk radius
/// adalah `rounded.xl` (24) — peran yang sama dengan "main progress card"
/// (`DESIGN.md` Shapes). Padding memakai ukuran board karena isi kartu ini
/// (bar level) memang lebih lapang daripada `AppCard` biasa.
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    super.key,
    required this.avatarId,
    required this.name,
    required this.level,
    required this.xp,
    this.joinedLabel,
    this.onEditName,
  });

  final String avatarId;
  final String name;
  final int level;
  final int xp;

  /// Teks "Bergabung X bulan lalu" yang sudah diolah dari `createdAt`. `null`
  /// saat profil belum dimuat, jadi baris ini tidak ditampilkan.
  final String? joinedLabel;

  final VoidCallback? onEditName;

  /// Diameter lingkaran maskot — board mengukur 84dp.
  static const double mascotDiameter = 84;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final needed = 100 * level;
    final progress = needed == 0 ? 0.0 : (xp / needed).clamp(0.0, 1.0);

    return Container(
      key: profileCardKey,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24), // rounded.xl
        border: Border.all(color: colors.border),
      ),
      child: Stack(
        // Tombol ubah nama digantung di sudut supaya tidak menambah tinggi
        // baris nama (board tidak punya affordance ini, tapi aksi ganti nama
        // tetap harus bisa dijangkau).
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: _AvatarCircle(avatarId: avatarId)),
              const SizedBox(height: 12), // spacing.md
              SwapText(
                name,
                maxLines: null,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge?.copyWith(
                  color: colors.ink,
                ),
              ),
              if (joinedLabel != null) ...[
                const SizedBox(height: 4), // spacing.xs
                Text(
                  joinedLabel!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.inkMuted,
                  ),
                ),
              ],
              const SizedBox(height: 12), // spacing.md
              _LevelPill(level: level, progress: progress),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: AppIconButton(
              icon: Icon(Icons.edit_rounded, size: 18, color: colors.primary),
              tooltip: AppLocalizations.of(context)!.editNameTooltip,
              onPressed: onEditName,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lingkaran maskot `otter-portrait` (`ClipOval`, jadi PNG berlatar krem tidak
/// menempel sebagai persegi). Avatar hasil unlock tetap memakai ikonnya sendiri
/// supaya pilihan avatar tidak hilang.
class _AvatarCircle extends StatelessWidget {
  const _AvatarCircle({required this.avatarId});

  final String avatarId;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return AnimatedContainer(
      key: profileMascotKey,
      duration: context.motion(AppMotion.base),
      curve: AppMotion.easeStandard,
      width: _ProfileCard.mascotDiameter,
      height: _ProfileCard.mascotDiameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: avatarId == 'default'
            ? colors.surfaceAlt
            : colors.primaryContainer,
      ),
      child: ClipOval(
        child: AnimatedSwitcher(
          duration: context.motion(AppMotion.base),
          child: _AvatarPicture(
            key: ValueKey(avatarId),
            avatarId,
            size: _ProfileCard.mascotDiameter,
          ),
        ),
      ),
    );
  }
}

/// Isi avatar: potret berang-berang, atau ikon yang sudah terbuka.
class _AvatarPicture extends StatelessWidget {
  const _AvatarPicture(this.avatarId, {super.key, required this.size});

  final String avatarId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (avatarId != 'default') {
      return Icon(
        _avatarIconFor(avatarId),
        size: size * .48,
        color: colors.primary,
      );
    }
    return Image.asset(
      'assets/mascot/otter-portrait.png',
      width: size,
      height: size,
      fit: BoxFit.cover,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.pets_rounded, size: size * .43, color: colors.inkMuted),
    );
  }
}

/// Satu-satunya tempat "Level" muncul di layar: baris `primary` (komponen
/// `progress-card` di `DESIGN.md`) dengan XP bar `honey` di atas track
/// `xpTrack`, tinggi 8.
class _LevelPill extends StatelessWidget {
  const _LevelPill({required this.level, required this.progress});

  final int level;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    return Container(
      key: profileLevelPillKey,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            // Selebar teksnya saja, supaya bilahnya mengisi seluruh sisa baris.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * .75),
              child: SwapText(
                AppLocalizations.of(context)!.levelLabel(level),
                maxLines: null,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onPrimary,
                ),
              ),
            ),
            const SizedBox(width: 12), // spacing.md
            Expanded(
              child: AnimatedXpProgress(
                value: progress,
                level: level,
                height: 8, // progress-track
                trackColor: colors.xpTrack,
                fillColor: colors.honey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stat tile board: ikon `honey` di atas, angka Fredoka `ink`, label
/// `bodySmall` `ink-muted`. Bingkai `border` tanpa bayangan, radius `md`
/// (board mengukur 14 — sama dengan `AppCard`).
class _StatTile extends StatelessWidget {
  const _StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: colors.honey),
          const SizedBox(height: 4), // spacing.xs
          FitLine(
            style: theme.textTheme.headlineLarge,
            child: SwapText(
              value,
              softWrap: false,
              style: theme.textTheme.headlineLarge?.copyWith(color: colors.ink),
            ),
          ),
          const SizedBox(height: 4), // spacing.xs
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.inkMuted),
          ),
        ],
      ),
    );
  }
}

/// Blok info freeze: berapa freeze masih tersedia + berapa hari lagi menuju
/// freeze berikutnya. Dirender hanya saat `freezeCount > 0` supaya layar tidak
/// bertambah tinggi sebelum pemain punya satu freeze pun.
class _FreezeInfo extends StatelessWidget {
  const _FreezeInfo({
    required this.freezeCount,
    required this.freezeProgressDays,
  });

  final int freezeCount;
  final int freezeProgressDays;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _FreezeRow(
            icon: Icons.ac_unit_rounded,
            text: l10n.freezeAvailableLabel(freezeCount),
          ),
          const SizedBox(height: 8),
          _FreezeRow(
            icon: Icons.hourglass_empty_rounded,
            text: l10n.freezeProgressLabel(
              freezeEveryDays - freezeProgressDays,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.profileFreezeHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Satu baris ikon + teks di dalam blok freeze.
class _FreezeRow extends StatelessWidget {
  const _FreezeRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.primary),
        const SizedBox(width: 8), // spacing.sm
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.ink),
          ),
        ),
      ],
    );
  }
}

/// Judul section + hitungan di kanan (board `06 Profil`: "Koleksi Badge" /
/// "3 dari 6", "Kosmetik" / "2 terbuka").
class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final trailing = this.trailing;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(color: colors.ink),
        ),
        if (trailing != null) ...[
          SwapText(
            trailing,
            maxLines: null,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.inkMuted),
          ),
        ],
      ],
    );
  }
}

/// Enam badge dalam grid 3 kolom (2 baris). Lebar longgar 111dp membuat label
/// Indonesia dua kata ("Sang Master") muat satu baris; area label dipatok dua
/// baris supaya dasar label sejajar antar-tile dalam satu baris.
class _BadgeGrid extends StatelessWidget {
  const _BadgeGrid({required this.unlockedRanks, required this.streak});
  final int? streak;

  final Set<StreakRank> unlockedRanks;

  void _showGoal(BuildContext context, StreakRank rank) {
    final l10n = AppLocalizations.of(context)!;
    var goal = 1;
    while (streakRankForDays(goal).index < rank.index) {
      goal++;
    }
    final current = streak;
    showAppSheet<void>(
      context,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              rank.label(context),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 12),
            Text(l10n.profileBadgeGoal(goal)),
            if (unlockedRanks.contains(rank))
              Text(l10n.tileUnlockedLabel)
            else if (current != null) ...[
              Text(l10n.profileBadgeProgress(current, goal)),
              if (current < goal) Text(l10n.profileBadgeNext(goal - current)),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ranks = StreakRank.values;

    return LayoutBuilder(
      key: profileBadgeGridKey,
      builder: (context, constraints) {
        const gap = 8.0; // spacing.sm
        final columns =
            (constraints.maxWidth / MediaQuery.textScalerOf(context).scale(100))
                .floor()
                .clamp(1, 3);
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        // Area label = 2 baris bodySmall (12/1.4) mengikuti textScaler supaya
        // tile berlabel satu baris sejajar dengan yang dua baris.
        final labelAreaHeight =
            MediaQuery.textScalerOf(context).scale(12) * 1.4 * 2;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final rank in ranks)
              SizedBox(
                width: tileWidth,
                child: _ShineOnNew<StreakRank>(
                  key: ValueKey(rank),
                  unlocked: unlockedRanks.contains(rank)
                      ? <StreakRank>{rank}
                      : const <StreakRank>{},
                  builder: (shining) => _CollectionTile(
                    key: profileBadgeTileKey(rank),
                    isUnlocked: unlockedRanks.contains(rank),
                    icon: Icons.military_tech_rounded,
                    label: rank.label(context),
                    onTap: () => _showGoal(context, rank),
                    unlockedBackground: colors.honeyContainer,
                    unlockedIconColor: colors.warningStrong,
                    shine: shining,
                    labelAreaHeight: labelAreaHeight,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Kosmetik (avatar per 10 level): yang sudah terbuka + dua berikutnya yang
/// masih terkunci, 4 kolom seperti board.
class _CosmeticGrid extends StatelessWidget {
  const _CosmeticGrid({required this.unlockedMilestones});

  final List<int> unlockedMilestones;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sorted = [...unlockedMilestones]..sort();
    final lastUnlocked = sorted.isEmpty ? 0 : sorted.last;
    final nextLocked = [
      lastUnlocked + 10,
      lastUnlocked + 20,
    ].where((m) => m <= 100).toList();

    return LayoutBuilder(
      key: profileCosmeticsGridKey,
      builder: (context, constraints) {
        final columns =
            (constraints.maxWidth / MediaQuery.textScalerOf(context).scale(80))
                .floor()
                .clamp(1, 4);
        const gap = 8.0; // spacing.sm
        final tileWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final milestone in sorted)
              SizedBox(
                width: tileWidth,
                child: _ShineOnNew<int>(
                  key: ValueKey(milestone),
                  unlocked: <int>{milestone},
                  builder: (shining) => _CollectionTile(
                    key: profileCosmeticTileKey(milestone),
                    isUnlocked: true,
                    icon: Icons.palette_rounded,
                    label: 'Lv $milestone',
                    unlockedBackground: colors.primaryContainer,
                    unlockedIconColor: colors.primary,
                    shine: shining,
                  ),
                ),
              ),
            for (final milestone in nextLocked)
              SizedBox(
                width: tileWidth,
                child: _CollectionTile(
                  key: profileCosmeticTileKey(milestone),
                  isUnlocked: false,
                  icon: Icons.palette_rounded,
                  label: 'Lv $milestone',
                  unlockedBackground: colors.primaryContainer,
                  unlockedIconColor: colors.primary,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Memainkan shine HANYA untuk elemen yang **baru** masuk ke [unlocked].
///
/// Kontrak:
/// * Build pertama (`_previous == null`) tidak menyala — membuka layar tidak
///   boleh menyalakan seluruh koleksi.
/// * Reduced motion → tidak pernah diisi, jadi tidak ada ticker sama sekali.
/// * Shine adalah event sesaat: `_shining` dikosongkan lewat [Timer] setelah
///   sapuan selesai (`AppMotion.fill` + jeda kecil), timer dibatalkan saat
///   dispose supaya tidak ada `setState` setelah unmount.
class _ShineOnNew<T> extends StatefulWidget {
  const _ShineOnNew({super.key, required this.unlocked, required this.builder});

  /// Himpunan yang relevan untuk widget ini (biasanya satu elemen).
  final Set<T> unlocked;
  final Widget Function(bool shining) builder;

  @override
  State<_ShineOnNew<T>> createState() => _ShineOnNewState<T>();
}

class _ShineOnNewState<T> extends State<_ShineOnNew<T>> {
  Set<T>? _previous;
  final Set<T> _shining = <T>{};
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncUnlocked();
  }

  @override
  void didUpdateWidget(covariant _ShineOnNew<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncUnlocked();
  }

  void _syncUnlocked() {
    final previous = _previous;
    _previous = <T>{...widget.unlocked};
    if (previous == null) return; // build pertama: jangan shine apa pun
    if (context.reduceMotion) return;

    final freshlyUnlocked = widget.unlocked.difference(previous);
    if (freshlyUnlocked.isEmpty) return;

    _shining.addAll(freshlyUnlocked);
    _timer?.cancel();
    _timer = Timer(AppMotion.fill + const Duration(milliseconds: 80), () {
      if (!mounted) return;
      setState(_shining.clear);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(_shining.isNotEmpty);
}

/// Kartu koleksi (badge/kosmetik) bergaya kotak radius 12 seperti board:
/// ikon di atas, label di bawah. State lock/unlock disinyalkan lewat **ikon**
/// (gembok vs ikon item) dan warna label, bukan warna saja.
class _CollectionTile extends StatelessWidget {
  const _CollectionTile({
    super.key,
    required this.isUnlocked,
    required this.icon,
    required this.label,
    required this.unlockedBackground,
    required this.unlockedIconColor,
    this.shine = false,
    this.labelAreaHeight,
    this.onTap,
  });

  final bool isUnlocked;
  final IconData icon;
  final String label;
  final Color unlockedBackground;
  final Color unlockedIconColor;

  /// `true` hanya sesaat setelah item ini baru unlock.
  final bool shine;

  /// Tinggi area label tetap (dua baris). `null` = ikuti isi (kosmetik),
  /// supaya tile berlabel satu baris tetap sama tinggi dengan yang dua baris.
  final double? labelAreaHeight;
  final VoidCallback? onTap;

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(12));

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);
    final status = isUnlocked
        ? AppLocalizations.of(context)!.tileUnlockedLabel
        : AppLocalizations.of(context)!.tileLockedLabel;

    final labelText = Text(
      label,
      softWrap: true,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        color: isUnlocked ? colors.ink : colors.inkMuted,
      ),
    );

    final tile = Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: isUnlocked ? unlockedBackground : colors.surfaceAlt,
        borderRadius: _radius,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUnlocked ? icon : Icons.lock_outline_rounded,
            size: 16,
            color: isUnlocked ? unlockedIconColor : colors.inkMuted,
          ),
          const SizedBox(height: 4), // spacing.xs
          if (labelAreaHeight == null)
            labelText
          else
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: labelAreaHeight!),
              child: Align(alignment: Alignment.topCenter, child: labelText),
            ),
          const SizedBox(height: 2),
          Text(
            status,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isUnlocked ? colors.ink : colors.inkMuted,
            ),
          ),
        ],
      ),
    );

    final semantified = Semantics(
      container: true,
      excludeSemantics: true,
      label: '$label, $status',
      button: onTap != null,
      onTap: onTap,
      child: onTap == null
          ? tile
          : InkWell(borderRadius: _radius, onTap: onTap, child: tile),
    );

    if (!shine || !isUnlocked) return semantified;
    return ShineSweep(borderRadius: _radius, child: semantified);
  }
}

class _AvatarOption extends StatelessWidget {
  const _AvatarOption({
    required this.avatarId,
    required this.selected,
    required this.onTap,
  });

  final String avatarId;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: avatarId == 'default'
          ? AppLocalizations.of(context)!.avatarMascot
          : 'Lv ${avatarId.replaceFirst('level', '')}',
      child: TouchSurface(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14), // rounded.md
          child: Container(
            width: 56, // tap target >= 48
            height: 56,
            decoration: BoxDecoration(
              color: selected ? colors.primaryContainer : colors.surfaceAlt,
              borderRadius: BorderRadius.circular(14), // rounded.md
              border: Border.all(
                color: selected ? colors.primary : colors.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _AvatarPicture(avatarId, size: 56),
                  ),
                ),
                if (selected)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: colors.primary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
