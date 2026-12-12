import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../session/presentation/session_cubit.dart';
import 'home_cubit.dart';
import 'loan_card.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionCubit>().state;
    final user = session.user;
    if (user == null) return const SizedBox.shrink();
    return BlocProvider(
      create: (_) => sl<HomeCubit>()..started(user.id),
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final l = context.l10n;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.namaste,
                          style: AppText.body(14, color: AppColors.muted),
                        ),
                        Text(user.firstName, style: AppText.heading(24)),
                      ],
                    ),
                  ),
                  const LanguageChip(),
                ],
              ),
              const SizedBox(height: 16),
              if (state.loading)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                if (state.journey != null) ...[
                  LoanCard(journey: state.journey!, lastEvent: state.lastEvent),
                  const SizedBox(height: 16),
                ],
                if (!state.hasActive) ...[
                  _ApplyCard(again: state.journey != null),
                  const SizedBox(height: 16),
                ],
                const _KeepReadyCard(),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// "EN / हि" toggle.
class LanguageChip extends StatelessWidget {
  const LanguageChip({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionCubit>();
    return Semantics(
      button: true,
      label: context.l10n.switchLanguage,
      child: OutlinedButton(
        onPressed: () =>
            session.setLanguage(context.lang == 'hi' ? 'en' : 'hi'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          side: const BorderSide(color: AppColors.border),
          shape: const StadiumBorder(),
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.ink,
          textStyle: AppText.body(13, weight: FontWeight.w600),
        ),
        child: const Text('EN / हि'),
      ),
    );
  }
}

class _ApplyCard extends StatelessWidget {
  const _ApplyCard({required this.again});
  final bool again;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<HomeCubit>();
    final userId = context.read<SessionCubit>().state.user!.id;
    return AppCard(
      padding: const EdgeInsets.all(20),
      radius: AppRadius.cardLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(again ? l.applyAgain : l.applyTitle, style: AppText.heading(20)),
          const SizedBox(height: 8),
          Text(l.applySub, style: AppText.body(14, color: AppColors.muted)),
          const SizedBox(height: 16),
          BlocSelector<HomeCubit, HomeState, bool>(
            selector: (s) => s.starting,
            builder: (context, starting) => PrimaryButton(
              label: l.applyButton,
              loading: starting,
              onPressed: () async {
                final id = await cubit.apply(userId);
                if (!context.mounted) return;
                if (id == null) {
                  showSnack(context, l.somethingWrong);
                } else {
                  context.push('/application/$id');
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KeepReadyCard extends StatelessWidget {
  const _KeepReadyCard();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget row(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppText.body(14))),
        ],
      ),
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      radius: AppRadius.cardLg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.keepReady, style: AppText.body(15, weight: FontWeight.w600)),
          row(Icons.people_outline, l.readyParent),
          row(Icons.badge_outlined, l.readyPan),
          row(Icons.description_outlined, l.readyAdmission),
        ],
      ),
    );
  }
}
