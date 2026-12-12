import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/basics.dart';
import '../../../shared/widgets/buttons.dart';
import '../../../shared/widgets/photo_viewer.dart';
import '../../../shared/widgets/select_tile.dart';
import '../../journey/domain/entities/application.dart';
import '../../journey/domain/entities/loan_config.dart';
import '../../journey/domain/usecases/journey_snapshot.dart';
import '../../journey/domain/usecases/section_rules.dart';
import '../../journey/presentation/journey_cubit.dart';
import '../domain/document.dart';
import 'documents_cubit.dart';

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    return BlocBuilder<DocumentsCubit, JourneyViewState>(
      builder: (context, state) {
        final j = state.journey;
        if (j == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
        final cubit = context.read<DocumentsCubit>();
        final section = cubit.config.documentsSection;
        final number = cubit.config.indexOf(section.id) + 1;
        final added = section.documents.where((d) => j.document(d.type) != null).length;
        final status = j.statusOf(section.id);
        final sentBack = j.section(section.id);
        final draft = j.app.status == AppStatus.draft;
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  color: AppColors.card,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScreenHeader(
                        title: '$number · ${section.title.of(lang)}',
                        subtitle: l.docsAdded(added, section.documents.length),
                        onBack: () => context.pop(),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: state.progress?.fraction ?? 0,
                            minHeight: 6,
                            color: AppColors.saffron,
                            backgroundColor: AppColors.border,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          l.whyWeAsk(section.whyWeAsk.of(lang)),
                          style: AppText.body(12, color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (status == SectionStatus.sentBack && sentBack?.evaluatorMessage != null) ...[
                        InfoStrip(
                          icon: Icons.feedback_outlined,
                          background: AppColors.errorTint,
                          foreground: AppColors.errorText,
                          iconColor: AppColors.error,
                          text: '${l.messageFromTeam}: ${sentBack!.evaluatorMessage}',
                        ),
                        const SizedBox(height: 12),
                      ],
                      for (final d in section.documents) ...[
                        _DocumentCard(config: d, journey: j, busy: state.busy),
                        const SizedBox(height: 12),
                      ],
                    ],
                  ),
                ),
                BottomBar(
                  child: PrimaryButton(
                    label: draft ? l.continueReview : l.continueLabel,
                    onPressed: isSectionFilled(section, j)
                        ? () => draft
                              ? context.pushReplacement('/application/${j.app.id}/review')
                              : context.pop()
                        : null,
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

class _DocumentCard extends StatelessWidget {
  const _DocumentCard({required this.config, required this.journey, required this.busy});

  final DocumentConfig config;
  final JourneySnapshot journey;
  final bool busy;

  Future<void> _capture(BuildContext context, {required bool camera}) async {
    final ok = await context.read<DocumentsCubit>().capture(config.type, camera: camera);
    if (!ok && context.mounted) showSnack(context, context.l10n.photoFailed);
  }

  Future<void> _retake(BuildContext context) async {
    final l = context.l10n;
    final camera = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l.camera),
              onTap: () => Navigator.pop(c, true),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.gallery),
              onTap: () => Navigator.pop(c, false),
            ),
          ],
        ),
      ),
    );
    if (camera != null && context.mounted) await _capture(context, camera: camera);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final doc = journey.document(config.type);
    final reused = config.type == DocType.pan && context.read<DocumentsCubit>().reusedPan;
    final pill = doc == null
        ? Pill(l.docMissing)
        : Pill(l.docAdded, background: AppColors.successTint, foreground: AppColors.successText);
    return AppCard(
      padding: const EdgeInsets.all(16),
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(config.title.of(lang), style: AppText.body(16, weight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(config.hint.of(lang), style: AppText.body(12, color: AppColors.muted)),
                  ],
                ),
              ),
              pill,
            ],
          ),
          const SizedBox(height: 6),
          Text(config.why.of(lang), style: AppText.body(12, color: AppColors.muted)),
          if (doc != null && reused) ...[
            const SizedBox(height: 8),
            InfoStrip(icon: Icons.history, text: l.fromEarlier),
          ],
          const SizedBox(height: 12),
          if (doc != null) ...[
            PhotoThumb(path: doc.filePath, label: config.title.of(lang)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlineButtonX(label: l.retake, height: 44, fontSize: 14, onPressed: busy ? null : () => _retake(context)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlineButtonX(label: l.view, height: 44, fontSize: 14, onPressed: () => showPhoto(context, doc.filePath)),
                ),
              ],
            ),
          ] else ...[
            Semantics(
              button: true,
              label: l.takePhoto,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: busy ? null : () => _capture(context, camera: true),
                child: DashedBox(
                  height: 120,
                  color: AppColors.dashed,
                  background: AppColors.dropBg,
                  strokeWidth: 2,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.photo_camera_outlined, size: 28, color: AppColors.primary),
                      const SizedBox(height: 8),
                      Text(l.takePhoto, style: AppText.body(15, weight: FontWeight.w600, color: AppColors.primary)),
                    ],
                  ),
                ),
              ),
            ),
            LinkButton(label: l.chooseGallery, onPressed: busy ? null : () => _capture(context, camera: false)),
          ],
        ],
      ),
    );
  }
}
