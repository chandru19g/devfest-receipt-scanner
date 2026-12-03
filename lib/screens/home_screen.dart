import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../config/ai_config.dart';
import '../cubits/demo_mode_cubit.dart';
import '../cubits/scan_cubit.dart';
import '../cubits/scan_state.dart';
import '../widgets/banners.dart';
import '../widgets/brand.dart';
import '../widgets/error_view.dart';
import '../widgets/sample_picker_sheet.dart';
import '../widgets/test_gemini_card.dart';
import 'expenses_screen.dart';
import 'review_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pick(BuildContext context, ImageSource source) async {
    final scan = context.read<ScanCubit>();
    final file = await ImagePicker().pickImage(
      source: source,
      // Let the platform do a first, fast shrink. ImageDownscaler does the rest.
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 85,
    );
    if (file == null) return;
    await scan.selectImage(await file.readAsBytes());
  }

  Future<void> _pickSample(BuildContext context) async {
    final scan = context.read<ScanCubit>();
    final sample = await showSamplePicker(context);
    if (sample == null) return;
    final data = await rootBundle.load(sample.assetPath);
    await scan.selectImage(data.buffer.asUint8List(), sampleId: sample.id);
  }

  Future<void> _openReview(BuildContext context, ScanState state) async {
    final scan = context.read<ScanCubit>();
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ReviewScreen(draft: state.draft!)),
    );
    if (saved == true) {
      scan.reset();
    } else {
      scan.backToImage(); // "Retake" or back button
    }
  }

  @override
  Widget build(BuildContext context) {
    final demo = context.watch<DemoModeCubit>().state;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LogoBadge(),
            SizedBox(width: 10),
            Flexible(
              child: Text('Receipt Scanner', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          Tooltip(
            message: 'Offline demo mode',
            child: Row(
              children: [
                Icon(
                  Icons.wifi_off,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Switch(
                  value: demo.enabled,
                  onChanged: demo.forced
                      ? null
                      : context.read<DemoModeCubit>().setEnabled,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          IconButton.filledTonal(
            tooltip: 'Saved expenses',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ExpensesScreen())),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: BlocConsumer<ScanCubit, ScanState>(
        listenWhen: (before, now) =>
            before.status != now.status && now.status == ScanStatus.success,
        listener: _openReview,
        builder: (context, state) {
          final analyzing = state.status == ScanStatus.analyzing;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _Hero(demo: demo),
                  const SizedBox(height: 16),
                  if (demo.forced)
                    const InfoBanner(
                      icon: Icons.cloud_off,
                      text: 'Firebase not configured, running in demo mode.',
                    ),
                  if (showTestGeminiCard) ...[
                    const TestGeminiCard(),
                    const SizedBox(height: 12),
                  ],
                  _ScanArea(
                    state: state,
                    onCamera: () => _pick(context, ImageSource.camera),
                    onGallery: () => _pick(context, ImageSource.gallery),
                    onSamples: () => _pickSample(context),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    icon: analyzing
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.auto_awesome),
                    label: Text(
                      analyzing ? 'Reading receipt…' : 'Read receipt',
                    ),
                    onPressed: state.image == null || analyzing
                        ? null
                        : context.read<ScanCubit>().readReceipt,
                  ),
                  if (state.status == ScanStatus.failure) ...[
                    const SizedBox(height: 16),
                    ErrorView(error: state.error!),
                  ],
                  if (state.image == null) ...[
                    const SizedBox(height: 24),
                    const _HowItWorks(),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The gradient card at the top: what the app does, and live vs demo.
class _Hero extends StatelessWidget {
  const _Hero({required this.demo});

  final DemoModeState demo;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return HeroCard(
      icon: Icons.auto_awesome,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          demo.enabled
              ? const StatusPill(
                  label: 'Offline demo · saved answers',
                  dotColor: Color(0xFFFBBC04),
                )
              : const StatusPill(
                  label: 'Live · $geminiModel',
                  dotColor: Color(0xFF34A853),
                ),
          const SizedBox(height: 16),
          Text(
            'Snap a receipt.\nLet Gemini do the typing.',
            style: text.headlineSmall?.copyWith(
              color: onBrand,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            demo.enabled
                ? 'Demo mode replays saved Gemini answers, no network needed.'
                : 'Merchant, total, date and category, filled in.',
            style: text.bodyMedium?.copyWith(
              color: onBrand.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanArea extends StatelessWidget {
  const _ScanArea({
    required this.state,
    required this.onCamera,
    required this.onGallery,
    required this.onSamples,
  });

  final ScanState state;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onSamples;

  @override
  Widget build(BuildContext context) {
    final image = state.image;
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final busy = state.status == ScanStatus.analyzing;
    final compact = image != null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            if (image == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.document_scanner_outlined,
                        size: 40,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Scan a receipt',
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Take a photo, pick one, or try a sample.',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              )
            else
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  color: colors.surfaceContainerHighest,
                  height: 340,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.memory(image.bytes, fit: BoxFit.contain),
                      if (busy) const _ScanningOverlay(),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                _SourceTile(
                  icon: Icons.photo_camera_outlined,
                  label: 'Camera',
                  compact: compact,
                  onTap: busy ? null : onCamera,
                ),
                const SizedBox(width: 8),
                _SourceTile(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  compact: compact,
                  onTap: busy ? null : onGallery,
                ),
                const SizedBox(width: 8),
                _SourceTile(
                  icon: Icons.receipt_outlined,
                  label: 'Samples',
                  compact: compact,
                  highlighted: true,
                  onTap: busy ? null : onSamples,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One of the Camera / Gallery / Samples buttons.
class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.compact = false,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool compact;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = highlighted
        ? colors.primaryContainer
        : colors.surfaceContainerHighest;
    final foreground = highlighted
        ? colors.onPrimaryContainer
        : colors.onSurfaceVariant;
    final labelText = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: foreground,
        fontWeight: FontWeight.w600,
      ),
    );
    return Expanded(
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 8,
                vertical: compact ? 12 : 18,
              ),
              child: compact
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(icon, size: 20, color: foreground),
                        const SizedBox(width: 6),
                        Flexible(child: labelText),
                      ],
                    )
                  : Column(
                      children: [
                        Icon(icon, size: 28, color: foreground),
                        const SizedBox(height: 8),
                        labelText,
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A glowing line that sweeps over the receipt while Gemini reads it.
class _ScanningOverlay extends StatefulWidget {
  const _ScanningOverlay();

  @override
  State<_ScanningOverlay> createState() => _ScanningOverlayState();
}

class _ScanningOverlayState extends State<_ScanningOverlay>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(color: colors.primary.withValues(alpha: 0.08)),
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Positioned(
              top:
                  Curves.easeInOut.transform(_controller.value) *
                  (box.maxHeight - 4),
              left: 0,
              right: 0,
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      colors.primary.withValues(alpha: 0),
                      colors.primary,
                      colors.tertiary,
                      colors.tertiary.withValues(alpha: 0),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: 0.6),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: colors.inverseSurface.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.auto_awesome,
                    size: 16,
                    color: colors.onInverseSurface,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Gemini is reading…',
                    style: TextStyle(color: colors.onInverseSurface),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three small steps shown before a receipt is picked.
class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    const steps = [
      (Icons.photo_camera_outlined, 'Snap or pick'),
      (Icons.auto_awesome, 'Gemini reads it'),
      (Icons.task_alt, 'Review and save'),
    ];
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final (index, (icon, label)) in steps.indexed)
          Expanded(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: colors.secondaryContainer,
                  child: Icon(
                    icon,
                    size: 20,
                    color: colors.onSecondaryContainer,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${index + 1}. $label',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
