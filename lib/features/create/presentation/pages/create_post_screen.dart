import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/core/widgets/network_avatar.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _textController = TextEditingController();
  final _picker = ImagePicker();
  XFile? _image;
  ContentVisibility _visibility = ContentVisibility.public;
  bool _publishing = false;

  bool get _canPublish =>
      !_publishing &&
      (_textController.text.trim().isNotEmpty || _image != null);

  @override
  void initState() {
    super.initState();
    _recoverLostImage();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _recoverLostImage() async {
    try {
      final response = await _picker.retrieveLostData();
      final files = response.files;
      if (response.isEmpty || files == null || files.isEmpty || !mounted) {
        return;
      }
      setState(() => _image = files.first);
    } catch (_) {
      // Một số nền tảng desktop không hỗ trợ khôi phục image_picker.
    }
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );
      if (image != null && mounted) setState(() => _image = image);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể chọn ảnh: $error')));
    }
  }

  Future<void> _publish() async {
    if (!_canPublish) return;
    setState(() => _publishing = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    Navigator.pop(
      context,
      CommunityPostDraft(
        text: _textController.text.trim(),
        imagePath: _image?.path,
        visibility: _visibility,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tạo bài đăng'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _canPublish ? _publish : null,
              child: _publishing
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Đăng'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const NetworkAvatar(
                  url: 'https://picsum.photos/seed/me/120/120',
                  radius: 22,
                  semanticLabel: 'Khoa Nguyễn',
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Khoa Nguyễn',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonHideUnderline(
                        child: DropdownButton<ContentVisibility>(
                          value: _visibility,
                          isDense: true,
                          borderRadius: BorderRadius.circular(12),
                          items: [
                            for (final value in ContentVisibility.values)
                              DropdownMenuItem(
                                value: value,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.public, size: 16),
                                    const SizedBox(width: 6),
                                    Text(value.label),
                                  ],
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _visibility = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _textController,
              autofocus: true,
              minLines: 5,
              maxLines: 12,
              maxLength: 1500,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Chia sẻ thông tin với cộng đồng của bạn...',
                border: InputBorder.none,
              ),
            ),
            if (_image != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.image_outlined, size: 36),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _image!.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Xóa ảnh',
                      onPressed: () => setState(() => _image = null),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ],
            const Divider(height: 32),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(_image == null ? 'Thêm hình ảnh' : 'Đổi hình ảnh'),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Bài đăng sẽ xuất hiện trong mục Bài đăng của bạn.',
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
