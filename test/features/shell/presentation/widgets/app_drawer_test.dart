import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/features/shell/presentation/widgets/app_drawer.dart';

void main() {
  testWidgets('drawer closes and reports the selected action', (tester) async {
    AppDrawerAction? selectedAction;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          drawer: AppDrawer(onSelected: (action) => selectedAction = action),
          body: Builder(
            builder: (context) => Center(
              child: FilledButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                child: const Text('Mở Drawer'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mở Drawer'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drawer-studio')));
    await tester.pumpAndSettle();

    expect(selectedAction, AppDrawerAction.studio);
    expect(find.text('YouTube Studio'), findsNothing);
  });
}
