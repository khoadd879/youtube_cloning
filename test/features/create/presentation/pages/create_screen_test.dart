import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:youtube_clone/app/app.dart';
import 'package:youtube_clone/features/create/presentation/pages/upload_screen.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Create opens an action sheet without changing the current tab', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: YoutubeCloneApp()));
    await tester.pump();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();

    expect(find.text('Tạo'), findsOneWidget);
    expect(find.text('Tạo video ngắn'), findsOneWidget);
    expect(find.text('Tải video lên'), findsOneWidget);
    expect(find.text('Phát trực tiếp'), findsOneWidget);
    expect(find.text('Tạo bài đăng'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
  });

  testWidgets('Upload action opens the existing upload flow', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: YoutubeCloneApp()));
    await tester.pump();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tải video lên'));
    await tester.pumpAndSettle();

    expect(find.text('Tải video lên'), findsOneWidget);
    expect(find.text('Tiêu đề (bắt buộc)'), findsOneWidget);
    expect(find.byType(UploadScreen), findsOneWidget);
  });

  testWidgets('Post action publishes content to the account tab', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: YoutubeCloneApp()));
    await tester.pump();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo bài đăng'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Hôm nay mình đã hoàn thành tính năng Create!',
    );
    await tester.pump();
    await tester.tap(find.text('Đăng'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Đã đăng lên cộng đồng.'), findsOneWidget);
    await tester.tap(find.text('You'));
    await tester.pumpAndSettle();
    expect(find.text('Bài đăng của bạn'), findsOneWidget);
    expect(
      find.text('Hôm nay mình đã hoàn thành tính năng Create!'),
      findsOneWidget,
    );
  });

  testWidgets('Short and Live actions open their setup flows', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: YoutubeCloneApp()));
    await tester.pump();

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo video ngắn'));
    await tester.pumpAndSettle();
    expect(find.text('Quay Short'), findsOneWidget);
    expect(find.text('Chọn từ thư viện'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phát trực tiếp'));
    await tester.pumpAndSettle();
    expect(find.text('Thiết lập buổi phát'), findsOneWidget);
    expect(find.text('Bắt đầu phát trực tiếp'), findsOneWidget);
  });
}
