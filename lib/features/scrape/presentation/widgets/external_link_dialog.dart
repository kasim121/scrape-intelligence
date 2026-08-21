import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:scrape_intelligence/core/theme/app_colors.dart';

Future<void> confirmOpenExternalLink(
  BuildContext context, {
  required String destination,
  required String url,
}) async {
  final uri = Uri.tryParse(url);
  final readable = uri == null
      ? url
      : '${uri.host}${uri.path}'.replaceAll(RegExp(r'/$'), '');

  final open = await showDialog<bool>(
    context: context,
    builder: (context) {
      final colors = context.colors;
      return AlertDialog(
        backgroundColor: colors.panel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.line),
        ),
        title: const Text('Open source page'),
        titleTextStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 22,
              color: Theme.of(context).colorScheme.onSurface,
            ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'You’re leaving Scrape Intelligence to visit:',
              style: TextStyle(color: colors.muted, height: 1.4),
            ),
            const SizedBox(height: 14),
            Text(
              destination,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: colors.deep,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.line),
              ),
              child: SelectableText(
                readable,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: colors.body,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(120, 44),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open page'),
          ),
        ],
      );
    },
  );

  if (open != true || !context.mounted) return;

  if (uri != null && await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
    return;
  }

  await Clipboard.setData(ClipboardData(text: url));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Source link copied')),
  );
}
