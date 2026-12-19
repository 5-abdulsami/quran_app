import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/ui/widgets/selectable_paragraphs.dart';

void main() {
  const texts = SelectableParagraphs(
    child: Column(children: [Text('الحمد لله'), Text('Praise be to Allah')]),
  );

  testWidgets('separate texts are copied on separate lines', (tester) async {
    final area = GlobalKey<SelectionAreaState>();
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: SelectionArea(
          key: area,
          onSelectionChanged: (content) => selected = content?.plainText,
          child: texts,
        ),
      ),
    );
    // The texts join the selection area after their first frame.
    await tester.pump();
    area.currentState!.selectableRegion.selectAll();
    await tester.pumpAndSettle();
    expect(selected, 'الحمد لله\nPraise be to Allah');
  });

  testWidgets('does nothing outside a selection area', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: texts));
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
