import 'package:material_ui/material_ui.dart';

import '../data/sample_receipts.dart';

/// Bottom sheet with thumbnails of the bundled sample receipts.
/// Returns the chosen [SampleReceipt], or null.
Future<SampleReceipt?> showSamplePicker(BuildContext context) {
  return showModalBottomSheet<SampleReceipt>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sample receipts',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Flexible(
              child: GridView.extent(
                shrinkWrap: true,
                maxCrossAxisExtent: 160,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.7,
                children: [
                  for (final sample in sampleReceipts)
                    _SampleTile(
                      sample: sample,
                      onTap: () => Navigator.pop(context, sample),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SampleTile extends StatelessWidget {
  const _SampleTile({required this.sample, required this.onTap});

  final SampleReceipt sample;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                sample.assetPath,
                fit: BoxFit.cover,
                width: double.infinity,
                cacheWidth: 300,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sample.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
