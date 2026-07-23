import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:youtube_clone/features/create/domain/entities/content_draft.dart';
import 'package:youtube_clone/core/utils/format.dart';

class LiveSetupScreen extends StatefulWidget {
  const LiveSetupScreen({super.key});

  @override
  State<LiveSetupScreen> createState() => _LiveSetupScreenState();
}

class _LiveSetupScreenState extends State<LiveSetupScreen> {
  final _titleController = TextEditingController();
  ContentVisibility _visibility = ContentVisibility.public;
  bool _madeForKids = false;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _startLive() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hãy nhập tiêu đề buổi phát trực tiếp.')),
      );
      return;
    }

    final result = await Navigator.push<LiveSessionDraft>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LiveBroadcastScreen(title: title, visibility: _visibility),
      ),
    );
    if (result != null && mounted) Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Phát trực tiếp')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              height: 190,
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.sensors, size: 54),
                  SizedBox(height: 12),
                  Text(
                    'Thiết lập buổi phát',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(height: 4),
                  Text('Bạn có thể kiểm tra micro trước khi bắt đầu.'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _titleController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Tiêu đề (bắt buộc)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Nội dung dành cho trẻ em'),
              subtitle: Text(_madeForKids ? 'Có' : 'Không'),
              value: _madeForKids,
              onChanged: (value) => setState(() => _madeForKids = value),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _startLive,
              icon: const Icon(Icons.sensors),
              label: const Text('Bắt đầu phát trực tiếp'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFF0033),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Bản học tập mô phỏng trạng thái phiên live. Camera và dữ liệu video thật cần dịch vụ streaming.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class LiveBroadcastScreen extends StatefulWidget {
  const LiveBroadcastScreen({
    super.key,
    required this.title,
    required this.visibility,
  });

  final String title;
  final ContentVisibility visibility;

  @override
  State<LiveBroadcastScreen> createState() => _LiveBroadcastScreenState();
}

class _LiveBroadcastScreenState extends State<LiveBroadcastScreen> {
  Timer? _timer;
  int _countdown = 3;
  int _elapsedSeconds = 0;
  int _viewers = 1;
  bool _microphoneOn = true;
  bool _cameraOn = true;
  bool _frontCamera = true;

  bool get _isLive => _countdown == 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          _elapsedSeconds++;
          if (_elapsedSeconds % 4 == 0) {
            _viewers = max(1, _viewers + Random().nextInt(3) - 1);
          }
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _endLive() async {
    final shouldEnd = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kết thúc phát trực tiếp?'),
        content: Text(
          'Phiên live đã diễn ra ${Format.compactDuration(Duration(seconds: _elapsedSeconds))}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Tiếp tục'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Kết thúc'),
          ),
        ],
      ),
    );
    if (shouldEnd != true || !mounted) return;
    Navigator.pop(
      context,
      LiveSessionDraft(
        title: widget.title,
        duration: Duration(seconds: _elapsedSeconds),
        visibility: widget.visibility,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                gradient: _cameraOn
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF202530), Color(0xFF080808)],
                      )
                    : null,
                color: _cameraOn ? null : const Color(0xFF101010),
              ),
              child: Center(
                child: !_cameraOn
                    ? const Icon(
                        Icons.videocam_off_outlined,
                        color: Colors.white38,
                        size: 72,
                      )
                    : _countdown > 0
                    ? Text(
                        '$_countdown',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 96,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : const Icon(
                        Icons.person,
                        color: Colors.white24,
                        size: 120,
                      ),
              ),
            ),
            Positioned(
              top: 14,
              left: 14,
              right: 14,
              child: Row(
                children: [
                  if (_isLive)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE00020),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: const Text(
                        'TRỰC TIẾP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  if (_isLive) ...[
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.remove_red_eye_outlined,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$_viewers',
                      style: const TextStyle(color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      Format.compactDuration(
                        Duration(seconds: _elapsedSeconds),
                      ),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                  const Spacer(),
                  FilledButton(
                    onPressed: _endLive,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFE00020),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Kết thúc'),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 96,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isLive ? 'Bạn đang phát trực tiếp' : 'Chuẩn bị phát...',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 18,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _LiveControl(
                    icon: _microphoneOn ? Icons.mic : Icons.mic_off,
                    label: _microphoneOn ? 'Micro' : 'Đã tắt',
                    onTap: () => setState(() => _microphoneOn = !_microphoneOn),
                  ),
                  _LiveControl(
                    icon: _cameraOn ? Icons.videocam : Icons.videocam_off,
                    label: _cameraOn ? 'Camera' : 'Đã tắt',
                    onTap: () => setState(() => _cameraOn = !_cameraOn),
                  ),
                  _LiveControl(
                    icon: Icons.cameraswitch_outlined,
                    label: _frontCamera ? 'Camera trước' : 'Camera sau',
                    onTap: () => setState(() => _frontCamera = !_frontCamera),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveControl extends StatelessWidget {
  const _LiveControl({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        width: 88,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
