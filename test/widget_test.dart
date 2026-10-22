import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive_test/hive_test.dart';
import 'package:flutterproject1/models/note.dart';
import 'package:flutterproject1/main.dart';

void main() {
  setUp(() async {
    await setUpTestHive();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(NoteAdapter());
    }

    await Hive.openBox<Note>('notes');
  });

  tearDown(() async {
    await tearDownTestHive();
  });

  testWidgets('My Notes app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    // Allow the initial frame and pending animations to progress.
    await tester.pump();

    expect(find.byType(MyApp), findsOneWidget);
  });
}
