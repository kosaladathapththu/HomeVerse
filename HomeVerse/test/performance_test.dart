import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homeverse/performance.dart';
import 'package:homeverse/storage.dart';

class _CounterPage extends StatefulWidget {
  final ValueChanged<int> mounted;
  const _CounterPage(this.mounted);
  @override
  State<_CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<_CounterPage> {
  int count = 0;
  @override
  void initState() {
    super.initState();
    widget.mounted(1);
  }

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => count++), child: Text('Count $count'));
}

void main() {
  test('decode widths are reusable bounded buckets with safe fallback', () {
    expect(artDecodeWidth(48, 2), 128);
    expect(artDecodeWidth(100, 2), 256);
    expect(artDecodeWidth(130, 2), 384);
    expect(artDecodeWidth(200, 2), 512);
    expect(artDecodeWidth(360, 2), 768);
    expect(artDecodeWidth(400, 4), 960);
    expect(artDecodeWidth(double.infinity, 1), 960);
    expect(artDecodeWidth(0, 1), 960);
  });

  test('unchanged database rows need no writes', () {
    const rows = {'a': 'payload1', 'b': 'payload2'};
    expect(HabitRowDelta.between(rows, rows).isEmpty, isTrue);
  });

  test('row changes include additions, edits and removals only', () {
    final delta = HabitRowDelta.between(
      {'unchanged': 'same', 'edit': 'old', 'remove': 'gone'},
      {'unchanged': 'same', 'edit': 'new', 'add': 'new record'});
    expect(delta.removed, ['remove']);
    expect(delta.upserts, {'edit': 'new', 'add': 'new record'});
    expect(HabitRowDelta.between({}, {'missing': 'repair'}).upserts,
        {'missing': 'repair'});
  });

  testWidgets('lazy tabs mount once and preserve page state', (tester) async {
    final mounted = [0, 0];
    Widget screen(int selected) => MaterialApp(home: Scaffold(body: LazyTabStack(
      index: selected, builders: [
        (_) => _CounterPage((n) => mounted[0] += n),
        (_) => _CounterPage((n) => mounted[1] += n),
      ])));
    await tester.pumpWidget(screen(0));
    expect(mounted, [1, 0]);
    await tester.tap(find.text('Count 0'));
    await tester.pump();
    expect(find.text('Count 1'), findsOneWidget);
    await tester.pumpWidget(screen(1));
    expect(mounted, [1, 1]);
    expect(find.text('Count 0'), findsOneWidget);
    await tester.pumpWidget(screen(0));
    expect(mounted, [1, 1]);
    expect(find.text('Count 1'), findsOneWidget);
  });
}
