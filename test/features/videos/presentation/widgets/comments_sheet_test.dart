import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_clone/features/videos/data/fixtures/comments.dart';
import 'package:youtube_clone/features/videos/presentation/widgets/comments_sheet.dart';

void main() {
  testWidgets('comment count comes from the displayed comment list', (
    tester,
  ) async {
    final comments = kSampleComments.take(2).toList();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CommentsSheet(comments: comments)),
      ),
    );
    await tester.pump();

    expect(find.text('·  2'), findsOneWidget);
    expect(find.text(comments.first.authorName), findsOneWidget);
    expect(find.text(kSampleComments[2].authorName), findsNothing);
  });
}
