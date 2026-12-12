import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../shared/widgets/basics.dart';
import '../../../../shared/widgets/buttons.dart';
import '../../../../shared/widgets/chariot_progress.dart';
import '../../domain/entities/application.dart';
import '../../domain/entities/loan_config.dart';
import '../../domain/usecases/journey_snapshot.dart';
import '../../domain/usecases/progress.dart';
import '../../domain/usecases/section_rules.dart';
import '../journey_cubit.dart';
import '../journey_routes.dart';
import '../journey_text.dart';

/// A section the borrower just finished, played back step by step.
/// Phases: 0 as before · 1 ticked · 2 chariot moved · 3 next unlocked.
typedef _Celebration = ({int index, int phase});

/// What the overview showed before a change it wants to play back.
typedef _Frozen = ({Map<String, SectionStatus> statuses, Set<int> completed, int current});

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  /// Held while a section is open on top (the overview keeps updating
  /// underneath) and while a celebration plays; null shows the live state.
  _Frozen? _frozen;
  _Celebration? _celebration;

  /// The last loaded state built on screen (the "before" of a live change).
  JourneyViewState? _lastShown;
  final List<Timer> _timers = [];

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  _Frozen _snapshot(JourneyViewState s) => (
    statuses: {for (final c in _config.sections) c.id: s.journey!.statusOf(c.id)},
    completed: {...s.progress!.completedSteps},
    current: s.progress!.currentStep,
  );

  LoanConfig get _config => context.read<OverviewCubit>().config;

  Future<void> _open(SectionConfig section, {int q = 0}) async {
    final cubit = context.read<OverviewCubit>();
    if (_celebration != null || cubit.state.journey == null) return;
    setState(() => _frozen = _snapshot(cubit.state));
    await context.push<void>(sectionRoute(cubit.appId, section, q: q));
    if (mounted) _settle(cubit.state);
  }

  /// Back on the overview: a question section finished meanwhile is
  /// celebrated; any other change simply appears.
  void _settle(JourneyViewState now) {
    final frozen = _frozen;
    final index = frozen == null || now.journey == null ? null : _newlyDone(frozen.statuses, now.journey!);
    if (index == null) {
      setState(() => _frozen = null);
    } else {
      _celebrate(index);
    }
  }

  /// First question section done now that wasn't in [before] (drafts only).
  int? _newlyDone(Map<String, SectionStatus> before, JourneySnapshot j) {
    if (j.app.status != AppStatus.draft) return null;
    for (final (i, s) in _config.sections.indexed) {
      final was = before[s.id] ?? SectionStatus.locked;
      if (s.kind == SectionKind.questions && !isSectionDone(was) && isSectionDone(j.statusOf(s.id))) return i;
    }
    return null;
  }

  /// A spoken last answer can finish processing after the borrower is back
  /// here; celebrate that too, from what was on screen just before.
  bool _finishedWhileVisible(JourneyViewState before, JourneyViewState now) {
    if (_frozen != null || _celebration != null || before.journey == null || now.journey == null) return false;
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    final statuses = {for (final c in _config.sections) c.id: before.journey!.statusOf(c.id)};
    return _newlyDone(statuses, now.journey!) != null;
  }

  void _celebrate(int index) {
    final cubit = context.read<OverviewCubit>();
    final sections = _config.sections;
    void at(int ms, VoidCallback step) => _timers.add(Timer(Duration(milliseconds: ms), () {
      if (mounted) step();
    }));
    void phase(int p) => setState(() => _celebration = (index: index, phase: p));

    phase(0);
    at(500, () => phase(1));
    at(1300, () => phase(2));
    at(2300, () => phase(3));
    at(3200, () {
      setState(() {
        _celebration = null;
        _frozen = null;
      });
      final j = cubit.state.journey;
      if (j == null || index + 1 >= sections.length) return;
      final next = sections[index + 1];
      if (next.kind != SectionKind.review && canEditSection(j.app, j.statusOf(next.id))) {
        _open(next, q: sectionEntryIndex(next, j));
      }
    });
  }

  /// The section's step in the celebration, else the frozen or live status.
  SectionStatus _shownStatus(int i, SectionConfig s, JourneySnapshot j) {
    final frozen = _frozen;
    final c = _celebration;
    final revealed = c != null && ((i == c.index && c.phase >= 1) || (i == c.index + 1 && c.phase >= 3));
    if (frozen == null || revealed) return j.statusOf(s.id);
    return frozen.statuses[s.id] ?? j.statusOf(s.id);
  }

  Set<int> _shownCompleted(JourneyProgress p) {
    final frozen = _frozen;
    final c = _celebration;
    if (frozen == null) return p.completedSteps;
    if (c != null && c.phase >= 1) return {...frozen.completed, c.index};
    return frozen.completed;
  }

  int _shownCurrent(JourneyProgress p) {
    final frozen = _frozen;
    final c = _celebration;
    if (frozen == null || (c != null && c.phase >= 2)) return p.currentStep;
    return frozen.current;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BlocConsumer<OverviewCubit, JourneyViewState>(
      listenWhen: _finishedWhileVisible,
      listener: (context, now) {
        // Freeze what was on screen before this update, then play it forward.
        _frozen = _snapshot(_lastShown!);
        _settle(now);
      },
      builder: (context, state) {
        _lastShown = state.journey == null ? _lastShown : state;
        final j = state.journey;
        final p = state.progress;
        if (j == null || p == null) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final config = context.read<OverviewCubit>().config;
        final tip = switch (j.app.status) {
          AppStatus.draft => l.unlockTip,
          AppStatus.needsCorrection => l.correctionTip,
          _ => l.readOnlyTip,
        };
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  color: AppColors.card,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
                  child: Column(
                    children: [
                      ScreenHeader(
                        title: l.overviewTitle,
                        titleStyle: AppText.heading(19),
                        subtitle: l.overviewSub(j.app.displayNo, statusLabel(j.app.status, l)),
                        onBack: () => context.canPop() ? context.pop() : context.go('/home'),
                      ),
                      const SizedBox(height: 10),
                      ChariotProgress(
                        steps: config.sections.length,
                        completed: _shownCompleted(p),
                        current: _shownCurrent(p),
                        semanticLabel: l.percentComplete(p.percent),
                      ),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(l.percentComplete(p.percent), style: AppText.body(13, weight: FontWeight.w600)),
                            if (j.app.status == AppStatus.draft)
                              Text(l.minutesLeft(p.minutesLeft), style: AppText.body(13, color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final (i, section) in config.sections.indexed) ...[
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 450),
                          switchInCurve: Curves.easeOutBack,
                          transitionBuilder: (child, animation) => FadeTransition(
                            opacity: animation,
                            child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(animation), child: child),
                          ),
                          child: _SectionCard(
                            key: ValueKey('${section.id}-${_shownStatus(i, section, j).wire}'),
                            number: i + 1,
                            section: section,
                            status: _shownStatus(i, section, j),
                            journey: j,
                            onOpen: (q) => _open(section, q: q),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      const SizedBox(height: 4),
                      InfoStrip(text: tip),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    super.key,
    required this.number,
    required this.section,
    required this.status,
    required this.journey,
    required this.onOpen,
  });

  final int number;
  final SectionConfig section;
  final SectionStatus status;
  final JourneySnapshot journey;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final app = journey.app;
    final editable = canEditSection(app, status);
    final title = '$number · ${section.title.of(lang)}';
    void open() => onOpen(sectionEntryIndex(section, journey));
    final reviewReadable = section.kind == SectionKind.review && app.status != AppStatus.draft;

    if (status == SectionStatus.sentBack) {
      return AppCard(
        border: Border.all(color: AppColors.error, width: 1.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const _Badge(color: AppColors.errorTint, child: Icon(Icons.priority_high, size: 16, color: AppColors.error)),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: AppText.body(15, weight: FontWeight.w600))),
                Pill(l.sentBack, background: AppColors.errorTint, foreground: AppColors.errorText),
              ],
            ),
            if (journey.section(section.id)?.evaluatorMessage case final msg?) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 40),
                child: Text('“$msg”', style: AppText.body(13, color: AppColors.errorText)),
              ),
            ],
            if (editable) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 40),
                child: PrimaryButton(label: l.fixNow, height: 44, fontSize: 15, color: AppColors.error, onPressed: open),
              ),
            ],
          ],
        ),
      );
    }

    if (isSectionDone(status) || reviewReadable) {
      final summary = _summary(context);
      return AppCard(
        onTap: editable || reviewReadable ? open : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _Badge(color: AppColors.successTint, child: Icon(Icons.check, size: 16, color: AppColors.success)),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: AppText.body(15, weight: FontWeight.w600))),
                if (editable)
                  LinkButton(label: l.edit, onPressed: open)
                else if (reviewReadable)
                  LinkButton(label: l.view, onPressed: open),
              ],
            ),
            if (summary.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 40, top: 4),
                child: Text(summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.body(13, color: AppColors.muted, height: 1.5)),
              ),
          ],
        ),
      );
    }

    if (status == SectionStatus.inProgress && editable) {
      final (done, total) = _counts();
      return AppCard(
        border: Border.all(color: AppColors.primary, width: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Badge(
                  color: AppColors.primary,
                  child: Text('$number', style: AppText.body(13, weight: FontWeight.w700, color: Colors.white)),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(section.title.of(lang), style: AppText.body(15, weight: FontWeight.w600))),
                if (total > 0)
                  Text(l.countOf(done, total), style: AppText.body(13, weight: FontWeight.w600, color: AppColors.primary)),
              ],
            ),
            if (total > 0) ...[
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 40),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: done / total,
                    minHeight: 6,
                    color: AppColors.primary,
                    backgroundColor: AppColors.border,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 40),
              child: PrimaryButton(
                label: done == 0 && section.kind == SectionKind.questions ? l.start : l.continueLabel,
                height: 44,
                fontSize: 15,
                onPressed: open,
              ),
            ),
          ],
        ),
      );
    }

    return Opacity(
      opacity: 0.75,
      child: AppCard(
        child: Row(
          children: [
            const _Badge(color: AppColors.surface, child: Icon(Icons.lock_outline, size: 15, color: AppColors.muted)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: AppText.body(15, weight: FontWeight.w600, color: AppColors.muted))),
            if (section.kind != SectionKind.review)
              Text(l.aboutMinutes(section.estimatedMinutes), style: AppText.body(12, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  (int, int) _counts() => switch (section.kind) {
    SectionKind.questions => (answeredCount(section, journey), section.questions.length),
    SectionKind.documents => (
      section.documents.where((d) => journey.document(d.type) != null).length,
      section.documents.length,
    ),
    SectionKind.review => (0, 0),
  };

  String _summary(BuildContext context) {
    final lang = context.lang;
    final l = context.l10n;
    return switch (section.kind) {
      SectionKind.questions => section.questions
          .map((q) => answerDisplay(q, journey.answer(q.id), lang))
          .whereType<String>()
          .take(4)
          .join(' · '),
      SectionKind.documents => l.docsAdded(_counts().$1, section.documents.length),
      SectionKind.review => statusLabel(journey.app.status, l),
    };
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.color, required this.child});
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: child,
  );
}
