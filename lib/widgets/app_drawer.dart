import 'package:flutter/material.dart';

enum AppDrawerAction {
  music,
  gaming,
  news,
  sports,
  memberships,
  premium,
  studio,
  youtubeMusic,
  kids,
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.onSelected});

  final ValueChanged<AppDrawerAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Phần trên — danh sách cuộn được
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Header: logo + tên — padding trái 24 để thẳng hàng menu
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Row(
                      children: [
                        Image(
                          image: AssetImage('assets/images/youtube_logo.png'),
                          width: 28,
                          height: 28,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'YouTube',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Menu items — dùng trực tiếp trong ListView (không bọc Padding)
                  _buildItem(
                    context,
                    Icons.music_note_outlined,
                    'Âm nhạc',
                    AppDrawerAction.music,
                  ),
                  _buildItem(
                    context,
                    Icons.gamepad_outlined,
                    'Trò chơi',
                    AppDrawerAction.gaming,
                  ),
                  _buildItem(
                    context,
                    Icons.newspaper_outlined,
                    'Tin tức',
                    AppDrawerAction.news,
                  ),
                  _buildItem(
                    context,
                    Icons.sports_esports_outlined,
                    'Thể thao',
                    AppDrawerAction.sports,
                  ),
                  _buildItem(
                    context,
                    Icons.star_border_outlined,
                    'Hội viên',
                    AppDrawerAction.memberships,
                  ),

                  const Divider(height: 1),

                  _buildImageItem(
                    context,
                    'assets/images/youtube_logo.png',
                    'YouTube Premium',
                    AppDrawerAction.premium,
                  ),
                  _buildImageItem(
                    context,
                    'assets/images/youtube_logo.png',
                    'YouTube Studio',
                    AppDrawerAction.studio,
                  ),
                  _buildImageItem(
                    context,
                    'assets/images/youtube_logo.png',
                    'YouTube Music',
                    AppDrawerAction.youtubeMusic,
                  ),
                  _buildImageItem(
                    context,
                    'assets/images/youtube_logo.png',
                    'YouTube Kids',
                    AppDrawerAction.kids,
                  ),
                ],
              ),
            ),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Text(
                'Chính sách quyền riêng tư • Điều khoản dịch vụ',
                style: TextStyle(color: Colors.grey, fontSize: 11),
                textAlign: TextAlign.start,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Hàm phụ: tạo 1 menu item (icon)
  Widget _buildItem(
    BuildContext context,
    IconData icon,
    String label,
    AppDrawerAction action,
  ) {
    return ListTile(
      key: ValueKey('drawer-${action.name}'),
      leading: Icon(icon),
      title: Text(label),
      onTap: () => _select(context, action),
    );
  }

  // Hàm phụ: tạo menu item có ảnh
  Widget _buildImageItem(
    BuildContext context,
    String imagePath,
    String label,
    AppDrawerAction action,
  ) {
    return ListTile(
      key: ValueKey('drawer-${action.name}'),
      leading: Image.asset(
        imagePath,
        width: 24,
        height: 24,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(Icons.broken_image_outlined);
        },
      ),
      title: Text(label),
      onTap: () => _select(context, action),
    );
  }

  void _select(BuildContext context, AppDrawerAction action) {
    Navigator.pop(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => onSelected(action));
  }
}
