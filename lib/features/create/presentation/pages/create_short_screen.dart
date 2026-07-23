import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:youtube_clone/features/videos/domain/entities/video.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';

class CreateShortScreen extends StatefulWidget {
  const CreateShortScreen({super.key});

  @override
  State<CreateShortScreen> createState() => _CreateShortScreenState();
}

class _CreateShortScreenState extends State<CreateShortScreen> {
  final _picker = ImagePicker();
  final _captionController = TextEditingController();
  XFile? _video;
  ContentVisibility _visibility = ContentVisibility.public;
  bool _publishing = false;

  @override
  void initState() {
    super.initState();
    _recoverLostVideo();
  }

  @override
  void dispose() {
    _captionController.dispose();
    super.dispose();
  }

  Future<void> _recoverLostVideo() async {
    try {
      final response = await _picker.retrieveLostData();
      if (response.isEmpty || response.files == null || !mounted) return;
      setState(() => _video = response.files!.firstOrNull);
    } catch (_) {
      // Một số nền tảng desktop không hỗ trợ khôi phục image_picker.
    }
  }

  Future<void> _pickVideo(ImageSource source) async {
    try {
      final video = await _picker.pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 60),
      );
      if (video != null && mounted) setState(() => _video = video);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Không thể mở camera hoặc thư viện: $error');
    }
  }

  Future<void> _publish() async {
    if (_video == null) {
      _showMessage('Hãy quay hoặc chọn một video trước.');
      return;
    }
    final caption = _captionController.text.trim();
    if (caption.isEmpty) {
      _showMessage('Hãy thêm tiêu đề cho Short.');
      return;
    }

    setState(() => _publishing = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    Navigator.pop(
      context,
      VideoDraft(
        title: caption,
        description: caption,
        sourcePath: _video!.path,
        kind: VideoKind.shorts,
        topics: const {VideoTopic.mix},
        duration: const Duration(seconds: 60),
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
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Tạo video ngắn'),
      ),
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _video == null ? _buildSourcePicker() : _buildDetails(),
        ),
      ),
    );
  }

  Widget _buildSourcePicker() {
    return Center(
      key: const ValueKey('source-picker'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(
                color: Color(0xFF252525),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.video_camera_back_outlined,
                color: Colors.white,
                size: 46,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Tạo Short tối đa 60 giây',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Quay video mới hoặc chọn video dọc từ thiết bị.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _pickVideo(ImageSource.camera),
                icon: const Icon(Icons.videocam_outlined),
                label: const Text('Quay Short'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF0033),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _pickVideo(ImageSource.gallery),
                icon: const Icon(Icons.video_library_outlined),
                label: const Text('Chọn từ thư viện'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetails() {
    return SingleChildScrollView(
      key: const ValueKey('short-details'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 9 / 16,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF202020),
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.movie_outlined,
                    color: Colors.white,
                    size: 54,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _video!.name,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => setState(() => _video = null),
                    child: const Text('Chọn lại'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _captionController,
            maxLength: 100,
            maxLines: 3,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Tiêu đề Short',
              labelStyle: const TextStyle(color: Colors.white70),
              counterStyle: const TextStyle(color: Colors.white54),
              filled: true,
              fillColor: const Color(0xFF202020),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<ContentVisibility>(
            initialValue: _visibility,
            dropdownColor: const Color(0xFF252525),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Chế độ hiển thị',
              labelStyle: const TextStyle(color: Colors.white70),
              filled: true,
              fillColor: const Color(0xFF202020),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            items: [
              for (final value in ContentVisibility.values)
                DropdownMenuItem(value: value, child: Text(value.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _visibility = value);
            },
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _publishing ? null : _publish,
            icon: _publishing
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send_outlined),
            label: Text(_publishing ? 'Đang đăng...' : 'Đăng Short'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFF0033),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
