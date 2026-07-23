import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/features/create/presentation/providers/created_content_provider.dart';
import 'package:youtube_clone/features/create/presentation/pages/create_post_screen.dart';
import 'package:youtube_clone/features/create/presentation/pages/create_short_screen.dart';
import 'package:youtube_clone/features/create/presentation/pages/live_setup_screen.dart';
import 'package:youtube_clone/features/create/presentation/pages/upload_screen.dart';
import 'package:youtube_clone/features/create/data/services/local_video_storage.dart';

/// Mở menu Create giống YouTube: đây là một action sheet, không phải một tab.
Future<void> showCreateSheet(BuildContext context, WidgetRef ref) async {
  final action = await showModalBottomSheet<_CreateAction>(
    context: context,
    useSafeArea: true,
    showDragHandle: false,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (_) => const CreateScreen(),
  );

  if (action == null || !context.mounted) return;

  switch (action) {
    case _CreateAction.upload:
      final result = await Navigator.push<VideoDraft>(
        context,
        MaterialPageRoute(builder: (_) => const UploadScreen()),
      );
      if (result != null && context.mounted) {
        await _saveVideoDraft(
          context,
          ref,
          result,
          successMessage: 'Đã đăng "${result.title}" lên Home.',
        );
      }
    case _CreateAction.short:
      final result = await Navigator.push<VideoDraft>(
        context,
        MaterialPageRoute(builder: (_) => const CreateShortScreen()),
      );
      if (result != null && context.mounted) {
        await _saveVideoDraft(
          context,
          ref,
          result,
          successMessage: 'Short đã xuất hiện trong tab Shorts.',
        );
      }
    case _CreateAction.live:
      final result = await Navigator.push<LiveSessionDraft>(
        context,
        MaterialPageRoute(builder: (_) => const LiveSetupScreen()),
      );
      if (result != null && context.mounted) {
        ref.read(createdContentProvider.notifier).publishLiveReplay(result);
        _showSuccess(context, 'Đã lưu bản phát lại vào Home.');
      }
    case _CreateAction.post:
      final result = await Navigator.push<CommunityPostDraft>(
        context,
        MaterialPageRoute(builder: (_) => const CreatePostScreen()),
      );
      if (result != null && context.mounted) {
        ref.read(createdContentProvider.notifier).publishPost(result);
        _showSuccess(context, 'Đã đăng lên cộng đồng.');
      }
  }
}

Future<void> _saveVideoDraft(
  BuildContext context,
  WidgetRef ref,
  VideoDraft draft, {
  required String successMessage,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      const SnackBar(
        duration: Duration(minutes: 1),
        content: Row(
          children: [
            SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text('Đang lưu video vào thiết bị…'),
          ],
        ),
      ),
    );
  try {
    final savedPath = await persistLocalVideo(draft.sourcePath);
    if (!context.mounted) return;
    final durableDraft = VideoDraft(
      title: draft.title,
      description: draft.description,
      sourcePath: savedPath,
      kind: draft.kind,
      topics: draft.topics,
      duration: draft.duration,
      visibility: draft.visibility,
    );
    ref.read(createdContentProvider.notifier).publishVideo(durableDraft);
    _showSuccess(context, successMessage);
  } catch (error) {
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Không thể lưu video: $error')));
  }
}

void _showSuccess(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
}

class CreateScreen extends StatelessWidget {
  const CreateScreen({super.key});

  static const _options = <_CreateOption>[
    _CreateOption(
      icon: Icons.smart_display_outlined,
      label: 'Tạo video ngắn',
      action: _CreateAction.short,
    ),
    _CreateOption(
      icon: Icons.upload_outlined,
      label: 'Tải video lên',
      action: _CreateAction.upload,
    ),
    _CreateOption(
      icon: Icons.sensors,
      label: 'Phát trực tiếp',
      action: _CreateAction.live,
    ),
    _CreateOption(
      icon: Icons.post_add_outlined,
      label: 'Tạo bài đăng',
      action: _CreateAction.post,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Tạo',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Đóng',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            ..._options.map(
              (option) => _CreateOptionTile(
                option: option,
                onTap: () => Navigator.pop(context, option.action),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _CreateAction { short, upload, live, post }

class _CreateOption {
  const _CreateOption({
    required this.icon,
    required this.label,
    required this.action,
  });

  final IconData icon;
  final String label;
  final _CreateAction action;
}

class _CreateOptionTile extends StatelessWidget {
  const _CreateOptionTile({required this.option, required this.onTap});

  final _CreateOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(option.icon, size: 25),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                option.label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
