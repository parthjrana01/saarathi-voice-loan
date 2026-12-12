import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import 'loan_card.dart';
import 'my_loans_cubit.dart';

/// Every application of the borrower, newest first, as Home cards.
class MyLoansScreen extends StatelessWidget {
  const MyLoansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppColors.card,
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: ScreenHeader(title: l.myLoans, onBack: () => context.pop()),
            ),
            Expanded(
              child: BlocBuilder<MyLoansCubit, MyLoansState>(
                builder: (context, state) {
                  if (state.loading) return const Center(child: CircularProgressIndicator());
                  if (state.loans.isEmpty) {
                    return Center(child: Text(l.myLoansEmpty, style: AppText.body(14, color: AppColors.muted)));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.loans.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => LoanCard(journey: state.loans[i].journey, lastEvent: state.loans[i].lastEvent),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
