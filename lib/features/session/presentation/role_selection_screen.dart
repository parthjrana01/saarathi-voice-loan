import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/brand.dart';
import '../domain/entities/user.dart';
import 'session_cubit.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final session = context.read<SessionCubit>();
    return Scaffold(
      body: SafeArea(
        child: FillScroll(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SaarathiLogo(),
                  const SizedBox(width: 10),
                  Text(l.appName, style: AppText.heading(22)),
                ],
              ),
              const SizedBox(height: 72),
              Text(l.roleHeadline, style: AppText.heading(34).copyWith(height: 1.12)),
              const SizedBox(height: 14),
              Text(l.roleSub, style: AppText.body(16, color: AppColors.muted, height: 1.5)),
              const SizedBox(height: 48),
              Text(
                l.continueAs.toUpperCase(),
                style: AppText.label(13).copyWith(letterSpacing: 0.6),
              ),
              const SizedBox(height: 12),
              _RoleCard(
                highlighted: true,
                icon: Icons.school_outlined,
                title: l.roleBorrower,
                subtitle: l.roleBorrowerSub,
                onTap: () async {
                  await session.selectRole(Role.borrower);
                  if (context.mounted) context.go('/login');
                },
              ),
              const SizedBox(height: 12),
              _RoleCard(
                highlighted: false,
                icon: Icons.fact_check_outlined,
                title: l.roleEvaluator,
                subtitle: l.roleEvaluatorSub,
                onTap: () async {
                  await session.selectRole(Role.verifier);
                  if (context.mounted) context.go('/evaluator');
                },
              ),
              const Spacer(),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  l.demoFooter,
                  textAlign: TextAlign.center,
                  style: AppText.body(12, color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.highlighted,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool highlighted;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: highlighted ? AppColors.primaryTint : AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: highlighted ? AppColors.primary : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: highlighted ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 22,
                  color: highlighted ? Colors.white : AppColors.ink,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.body(17, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppText.body(14, color: AppColors.muted)),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: highlighted ? AppColors.primary : AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
