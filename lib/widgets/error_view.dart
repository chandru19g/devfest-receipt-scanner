import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/demo_mode_cubit.dart';
import '../cubits/scan_cubit.dart';
import '../models/scan_error.dart';

/// Shows a [ScanError] with a friendly message and one helpful button.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error});

  final ScanError error;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final todo = error.type == ScanErrorType.notImplemented;
    final background = todo ? colors.tertiaryContainer : colors.errorContainer;
    final foreground = todo
        ? colors.onTertiaryContainer
        : colors.onErrorContainer;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: foreground),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: foreground.withValues(alpha: 0.1),
                  child: Icon(
                    todo ? Icons.construction : Icons.error_outline,
                    color: foreground,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        error.message,
                        style: text.titleMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(error.suggestion),
                    ],
                  ),
                ),
              ],
            ),
            if (!todo && error.details != null)
              Theme(
                data: Theme.of(
                  context,
                ).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 8),
                  dense: true,
                  iconColor: foreground,
                  collapsedIconColor: foreground,
                  textColor: foreground,
                  collapsedTextColor: foreground,
                  title: Text('Technical details', style: text.labelLarge),
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: foreground.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SelectableText(
                        error.details!,
                        style: text.bodySmall?.copyWith(
                          color: foreground,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              const SizedBox(height: 12),
            _actionButton(context),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context) {
    final scan = context.read<ScanCubit>();
    final demoMode = context.read<DemoModeCubit>();
    switch (error.action) {
      case ScanErrorAction.switchToDemoAndRetry when !demoMode.state.enabled:
        return FilledButton.icon(
          icon: const Icon(Icons.wifi_off),
          label: const Text('Switch to demo mode and retry'),
          onPressed: () {
            demoMode.setEnabled(true);
            scan.readReceipt();
          },
        );
      case ScanErrorAction.pickAnother:
        return OutlinedButton.icon(
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Pick another photo'),
          onPressed: scan.reset,
        );
      default:
        return OutlinedButton.icon(
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
          onPressed: scan.readReceipt,
        );
    }
  }
}
