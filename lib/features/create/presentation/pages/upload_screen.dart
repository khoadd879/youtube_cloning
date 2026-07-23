import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();

  XFile? _videoFile;
  VideoTopic _topic = VideoTopic.mix;
  ContentVisibility _visibility = ContentVisibility.public;
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    _recoverLostVideo();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _recoverLostVideo() async {
    try {
      final response = await _picker.retrieveLostData();
      final files = response.files;
      if (response.isEmpty || files == null || files.isEmpty || !mounted) {
        return;
      }
      setState(() => _videoFile = files.first);
    } catch (_) {
      // Một số nền tảng desktop không hỗ trợ khôi phục image_picker.
    }
  }

  Future<void> _pickVideo() async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.gallery);
      if (file != null && mounted) setState(() => _videoFile = file);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Không thể chọn video: $error');
    }
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (_videoFile == null) {
      _showMessage('Vui lòng chọn video trước.');
      return;
    }
    if (title.isEmpty) {
      _showMessage('Vui lòng nhập tiêu đề.');
      return;
    }

    setState(() => _uploading = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    Navigator.pop(
      context,
      VideoDraft(
        title: title,
        description: _descriptionController.text.trim(),
        sourcePath: _videoFile!.path,
        kind: VideoKind.video,
        topics: {_topic},
        duration: const Duration(minutes: 1),
        visibility: _visibility,
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tải video lên')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildVideoPicker(context),
            const SizedBox(height: 22),
            TextField(
              controller: _titleController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề (bắt buộc)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: 'Mô tả',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<VideoTopic>(
              initialValue: _topic,
              decoration: const InputDecoration(
                labelText: 'Danh mục',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: VideoTopic.mix,
                  child: Text('Giải trí'),
                ),
                DropdownMenuItem(
                  value: VideoTopic.learning,
                  child: Text('Giáo dục'),
                ),
                DropdownMenuItem(
                  value: VideoTopic.flutter,
                  child: Text('Flutter / Lập trình'),
                ),
                DropdownMenuItem(
                  value: VideoTopic.music,
                  child: Text('Âm nhạc'),
                ),
                DropdownMenuItem(
                  value: VideoTopic.gaming,
                  child: Text('Trò chơi'),
                ),
                DropdownMenuItem(
                  value: VideoTopic.sports,
                  child: Text('Thể thao'),
                ),
                DropdownMenuItem(
                  value: VideoTopic.news,
                  child: Text('Tin tức'),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _topic = value);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ContentVisibility>(
              initialValue: _visibility,
              decoration: const InputDecoration(
                labelText: 'Chế độ hiển thị',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final value in ContentVisibility.values)
                  DropdownMenuItem(value: value, child: Text(value.label)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _visibility = value);
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _uploading ? null : _submit,
              icon: _uploading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.cloud_upload_outlined),
              label: Text(_uploading ? 'Đang đăng...' : 'Đăng video'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPicker(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: _pickVideo,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: _videoFile == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.video_library_outlined,
                    size: 48,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Chọn video từ thiết bị',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'MP4, MOV hoặc định dạng được thiết bị hỗ trợ',
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.movie_outlined, size: 50),
                      const SizedBox(height: 10),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 48),
                        child: Text(
                          _videoFile!.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Chạm để chọn video khác',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: IconButton.filledTonal(
                      tooltip: 'Bỏ video',
                      onPressed: () => setState(() => _videoFile = null),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
