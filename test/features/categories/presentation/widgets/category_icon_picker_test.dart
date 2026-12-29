import 'package:budget_tracker/database/converters/transaction_type.dart';
import 'package:budget_tracker/features/categories/presentation/widgets/category_icon_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryIconPicker', () {
    testWidgets('renders search field, filter chips, and icon grid', (tester) async {
      IconData selected = Icons.restaurant;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryIconPicker(
                selectedIcon: selected,
                selectedColor: 0xFF43A047,
                onIconSelected: (val) => selected = val,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Ikon'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Semua'), findsOneWidget);
      expect(find.text('Makanan'), findsOneWidget);
      expect(find.text('Transportasi'), findsOneWidget);
      expect(find.text('Keuangan'), findsOneWidget);
      expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
    });

    testWidgets('defaults to the finance group when categoryType is income', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryIconPicker(
                selectedIcon: Icons.payments,
                selectedColor: 0xFF2E7D32,
                categoryType: TransactionType.income,
                onIconSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      final financeChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Keuangan'),
      );
      expect(financeChip.selected, isTrue);
      expect(find.byIcon(Icons.payments_outlined), findsOneWidget);
    });

    testWidgets('filters icons by group chip selection', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryIconPicker(
                selectedIcon: Icons.restaurant,
                selectedColor: 0xFF43A047,
                onIconSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      // Tap Transportasi chip
      await tester.tap(find.widgetWithText(ChoiceChip, 'Transportasi'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.directions_car_outlined), findsOneWidget);
      expect(find.byIcon(Icons.restaurant_outlined), findsNothing);
    });

    testWidgets('searches icons by text query and clears search', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryIconPicker(
                selectedIcon: Icons.restaurant,
                selectedColor: 0xFF43A047,
                onIconSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      // Search 'pizza'
      await tester.enterText(find.byType(TextField), 'pizza');
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.local_pizza_outlined), findsOneWidget);
      expect(find.byIcon(Icons.directions_car_outlined), findsNothing);

      // Clear search
      await tester.tap(find.byTooltip('Hapus pencarian'));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
    });

    testWidgets('shows empty state when search query matches nothing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryIconPicker(
                selectedIcon: Icons.restaurant,
                selectedColor: 0xFF43A047,
                onIconSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'xyznonexistent123');
      await tester.pumpAndSettle();

      expect(find.text('Tidak ada ikon untuk "xyznonexistent123". Coba kata lain.'), findsOneWidget);
    });

    testWidgets('calls onIconSelected when an icon is tapped', (tester) async {
      IconData? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CategoryIconPicker(
                selectedIcon: Icons.restaurant,
                selectedColor: 0xFF43A047,
                onIconSelected: (val) => selected = val,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.fastfood_outlined));
      await tester.pumpAndSettle();

      expect(selected, Icons.fastfood);
    });
  });
}
