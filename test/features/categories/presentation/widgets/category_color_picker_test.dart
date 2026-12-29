import 'package:budget_tracker/features/categories/presentation/widgets/category_color_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryColorPicker', () {
    testWidgets('renders all default palette colors and marks the selected one', (tester) async {
      int selected = CategoryColorPicker.defaultColors.first;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryColorPicker(
              selectedColor: selected,
              onColorSelected: (val) => selected = val,
            ),
          ),
        ),
      );

      expect(find.text('Warna'), findsOneWidget);
      expect(
        find.byType(InkWell),
        findsNWidgets(CategoryColorPicker.defaultColors.length),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Merah')),
        isSemantics(label: 'Merah', isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Biru')),
        isSemantics(label: 'Biru', isButton: true, isSelected: false),
      );
    });

    testWidgets('calls onColorSelected when a color circle is tapped', (tester) async {
      int? selected;
      const targetColor = 0xFF1E88E5; // Blue

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryColorPicker(
              selectedColor: CategoryColorPicker.defaultColors.first,
              onColorSelected: (val) => selected = val,
            ),
          ),
        ),
      );

      // Find the blue color circle tooltip / semantics
      final blueCircle = find.byTooltip('Biru');
      expect(blueCircle, findsOneWidget);

      await tester.tap(blueCircle);
      await tester.pumpAndSettle();

      expect(selected, targetColor);
    });

    testWidgets('renders custom colors when provided', (tester) async {
      const customColors = [0xFF112233, 0xFF445566];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryColorPicker(
              selectedColor: 0xFF112233,
              colors: customColors,
              onColorSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.byType(InkWell), findsNWidgets(2));
    });
  });
}
