import 'package:darwin_mobile_app/app/theme/app_spacing.dart';
import 'package:darwin_mobile_app/features/reports/data/models/sample_report_catalog.dart';
import 'package:darwin_mobile_app/features/reports/domain/entities/imported_lab_report_draft.dart';
import 'package:darwin_mobile_app/features/reports/presentation/viewmodels/report_import_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReportImportPage extends ConsumerWidget {
  const ReportImportPage({
    required this.onOpenReport,
    super.key,
  });

  final ValueChanged<int> onOpenReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ReportImportState importState =
        ref.watch(reportImportViewModelProvider);

    Future<void> importPdfReport() async {
      final int? reportId = await ref
          .read(reportImportViewModelProvider.notifier)
          .importPdfReport();
      if (!context.mounted || reportId == null) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF report imported locally.')),
      );
      onOpenReport(reportId);
    }

    Future<void> importSingleDemoReport() async {
      final int? reportId = await ref
          .read(reportImportViewModelProvider.notifier)
          .saveImportedReport(
            SampleReportCatalog.buildSingleDemoReport(DateTime.now().toUtc()),
          );
      if (!context.mounted || reportId == null) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo report imported locally.')),
      );
      onOpenReport(reportId);
    }

    Future<void> importTrendPack() async {
      int? lastSavedReportId;
      final List<ImportedLabReportDraft> drafts =
          SampleReportCatalog.buildTrendDemoPack(DateTime.now().toUtc());
      for (final ImportedLabReportDraft draft in drafts) {
        lastSavedReportId = await ref
            .read(reportImportViewModelProvider.notifier)
            .saveImportedReport(draft);
      }

      if (!context.mounted || lastSavedReportId == null) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo trend pack imported.')),
      );
      onOpenReport(lastSavedReportId);
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          Text('Import', style: theme.textTheme.headlineMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Import a local PDF through the Python extraction service, or load demo data to exercise the dashboard and report flows without a live parser.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          _ImportOptionCard(
            icon: Icons.picture_as_pdf_rounded,
            title: 'Import PDF report',
            description:
                'Choose a local PDF, send it to the Darwin FastAPI service, then persist the extracted biomarkers into SQLite.',
            buttonLabel: 'Choose PDF report',
            isBusy: importState.isSaving,
            onPressed: importPdfReport,
          ),
          const SizedBox(height: AppSpacing.md),
          _ImportOptionCard(
            icon: Icons.note_add_outlined,
            title: 'Load one demo report',
            description:
                'Adds a single CBC-style report so you can inspect details and reference-range resolution.',
            buttonLabel: 'Import single demo',
            isBusy: importState.isSaving,
            onPressed: importSingleDemoReport,
          ),
          const SizedBox(height: AppSpacing.md),
          _ImportOptionCard(
            icon: Icons.auto_graph_rounded,
            title: 'Load a 3-report trend pack',
            description:
                'Creates a small longitudinal history so the dashboard charts become immediately useful.',
            buttonLabel: 'Import trend pack',
            isBusy: importState.isSaving,
            onPressed: importTrendPack,
          ),
          if (importState.errorMessage != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(
              importState.errorMessage!,
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.red),
            ),
          ],
        ],
      ),
    );
  }
}

class _ImportOptionCard extends StatelessWidget {
  const _ImportOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.isBusy,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String description;
  final String buttonLabel;
  final bool isBusy;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 28),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(description, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: isBusy ? null : onPressed,
              icon: isBusy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.file_download_done_rounded),
              label: Text(buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}
