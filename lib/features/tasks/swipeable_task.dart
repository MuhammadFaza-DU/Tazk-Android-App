import 'dart:async';

import 'package:flutter/physics.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../data/database/database.dart';
import '../../data/repositories/task_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/repository_providers.dart';

/// Lets a task card be swiped: right toggles completion and springs back, left
/// deletes with an Undo snackbar.
///
/// Not a [Dismissible]: that one always throws the card off screen before it
/// can come back, which reads as "deleted" when the task was only completed.
class SwipeableTask extends ConsumerStatefulWidget {
  const SwipeableTask({super.key, required this.task, required this.child});

  final Task task;
  final Widget child;

  @override
  ConsumerState<SwipeableTask> createState() => _SwipeableTaskState();
}

class _SwipeableTaskState extends ConsumerState<SwipeableTask>
    with TickerProviderStateMixin {
  static const double _toggleDistance = 88;
  static const double _flingVelocity = 900;
  static final _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 420,
    ratio: 1,
  );

  late final AnimationController _offset = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _size = AnimationController(
    vsync: this,
    value: 1,
  );

  bool _armed = false;
  bool _deleting = false;
  bool _touchCancelled = false;

  double get _width => context.size?.width ?? 0;
  double get _deleteDistance => _width * 0.4;

  @override
  void dispose() {
    _offset.dispose();
    _size.dispose();
    super.dispose();
  }

  bool _pastTrigger(double offset) =>
      offset >= _toggleDistance || offset <= -_deleteDistance;

  void _onStart(DragStartDetails details) {
    _offset.stop();
    _touchCancelled = false;
    _armed = _pastTrigger(_offset.value);
  }

  void _onUpdate(DragUpdateDetails details) {
    if (_deleting) return;
    final delta = details.primaryDelta ?? 0;
    // Completing keeps the card, so it resists instead of sliding away.
    final resists = _offset.value >= _toggleDistance && delta > 0;
    _offset.value = (_offset.value + (resists ? delta * 0.25 : delta)).clamp(
      -_width,
      _width,
    );
    final armed = _pastTrigger(_offset.value);
    if (armed != _armed) {
      _armed = armed;
      if (armed) unawaited(HapticFeedback.selectionClick());
    }
  }

  void _onEnd(DragEndDetails details) {
    if (_deleting) return;
    final offset = _offset.value;
    final velocity = details.primaryVelocity ?? 0;
    // Flicking back at the last moment means "never mind". So does a touch
    // Android takes away, which Flutter reports as a normal drag end.
    if (_touchCancelled ||
        (offset * velocity < 0 && velocity.abs() > _flingVelocity)) {
      _settle(velocity);
      return;
    }
    final flungRight = offset > 24 && velocity > _flingVelocity;
    final flungLeft = offset < -_width * 0.15 && velocity < -_flingVelocity;
    if (offset <= -_deleteDistance || flungLeft) {
      unawaited(_delete());
      return;
    }
    if (offset >= _toggleDistance || flungRight) unawaited(_toggle());
    _settle(velocity);
  }

  void _settle(double velocity) {
    if (context.reduceMotion) {
      _offset.value = 0;
      return;
    }
    unawaited(
      _offset.animateWith(
        SpringSimulation(_spring, _offset.value, 0, velocity, snapToEnd: true),
      ),
    );
  }

  Future<void> _toggle() async {
    final repo = ref.read(taskRepositoryProvider);
    final overlay = Navigator.of(context).context;
    final failed = AppLocalizations.of(context)!.stateErrorMessage;
    try {
      widget.task.isCompleted
          ? await repo.uncompleteTask(widget.task.id)
          : await repo.completeTask(widget.task.id);
    } catch (error) {
      debugPrint('SwipeableTask: toggle failed: $error');
      if (overlay.mounted) showAppSnackbar(overlay, failed);
    }
  }

  Future<void> _delete() async {
    if (_deleting) return;
    _deleting = true;
    // The card leaves the tree with its row, so everything the snackbar needs
    // is read up front and shown from the navigator.
    final repo = ref.read(taskRepositoryProvider);
    final overlay = Navigator.of(context).context;
    final l10n = AppLocalizations.of(context)!;

    if (!context.reduceMotion) {
      await _offset.animateTo(
        -_width,
        duration: AppMotion.fast,
        curve: Curves.easeOut,
      );
      await _size.animateTo(
        0,
        duration: AppMotion.fast,
        curve: AppMotion.easeStandard,
      );
    }

    final DeletedTask? deleted;
    try {
      deleted = await repo.deleteTask(widget.task.id);
    } catch (error) {
      debugPrint('SwipeableTask: delete failed: $error');
      if (mounted) {
        _deleting = false;
        _size.value = 1;
        _offset.value = 0;
      }
      if (overlay.mounted) showAppSnackbar(overlay, l10n.stateErrorMessage);
      return;
    }
    if (deleted == null || !overlay.mounted) return;
    final restorable = deleted;
    showAppSnackbar(
      overlay,
      l10n.taskDeleted,
      actionLabel: l10n.moneyUndo,
      onAction: () async {
        try {
          await repo.restoreTask(restorable);
        } catch (error) {
          debugPrint('SwipeableTask: undo failed: $error');
          if (overlay.mounted) showAppSnackbar(overlay, l10n.stateErrorMessage);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.deleteButton): () =>
            unawaited(_delete()),
      },
      child: SizeTransition(
        sizeFactor: _size,
        child: Listener(
          onPointerCancel: (_) => _touchCancelled = true,
          child: GestureDetector(
            onHorizontalDragStart: _onStart,
            onHorizontalDragUpdate: _onUpdate,
            onHorizontalDragEnd: _onEnd,
            onHorizontalDragCancel: () {
              if (!_deleting && _offset.value != 0) _settle(0);
            },
            child: AnimatedBuilder(
              animation: _offset,
              child: widget.child,
              builder: (context, child) {
                final offset = _offset.value;
                return Stack(
                  children: [
                    if (offset != 0)
                      Positioned.fill(
                        child: _SwipeBackdrop(
                          deletes: offset < 0,
                          completed: widget.task.isCompleted,
                        ),
                      ),
                    Transform.translate(
                      offset: Offset(offset, 0),
                      child: child,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// What the swipe will do, uncovered as the card moves aside.
class _SwipeBackdrop extends StatelessWidget {
  const _SwipeBackdrop({required this.deletes, required this.completed});

  final bool deletes;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    // `surface` flips with the theme, so it stays readable on `danger`.
    final foreground = deletes ? colors.surface : colors.onPrimary;
    final (icon, label) = switch ((deletes, completed)) {
      (true, _) => (Icons.delete_outline_rounded, l10n.deleteButton),
      (false, false) => (Icons.check_rounded, l10n.taskSwipeDone),
      (false, true) => (Icons.undo_rounded, l10n.taskSwipeReopen),
    };

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: deletes ? colors.danger : colors.primary,
          borderRadius: BorderRadius.circular(14), // rounded.md
        ),
        child: Align(
          alignment: deletes ? Alignment.centerRight : Alignment.centerLeft,
          child: SizedBox(
            width: 88,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 22, color: foreground),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: foreground),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
