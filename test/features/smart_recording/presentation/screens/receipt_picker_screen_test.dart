import 'package:budget_tracker/features/smart_recording/models/receipt_scan_result.dart';
import 'package:budget_tracker/features/smart_recording/presentation/screens/receipt_picker_screen.dart';
import 'package:budget_tracker/features/smart_recording/providers/smart_recording_provider.dart';
import 'package:budget_tracker/features/smart_recording/services/image_picker_wrapper.dart';
import 'package:budget_tracker/features/smart_recording/services/receipt_ocr_service.dart';
import 'package:budget_tracker/features/smart_recording/models/parsed_receipt.dart';
import 'package:budget_tracker/routing/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockImagePickerWrapper extends Mock implements ImagePickerWrapper {}

class MockReceiptOcrService extends Mock implements ReceiptOcrService {}

void main() {
  late MockImagePickerWrapper mockPicker;
  late MockReceiptOcrService mockOcrService;

  setUp(() {
    mockPicker = MockImagePickerWrapper();
    mockOcrService = MockReceiptOcrService();
  });

  /// Opens the picker from a start page that shows what the picker returned.
  /// The review page returns the text 'reviewed'.
  Widget buildTestWidget() {
    Object? result;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => StatefulBuilder(
            builder: (context, setState) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await context.push(AppRoute.receiptPicker.path);
                  setState(() {});
                },
                child: Text('Start: $result'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoute.receiptPicker.path,
          builder: (_, _) => const ReceiptPickerScreen(),
        ),
        GoRoute(
          path: AppRoute.receiptReview.path,
          builder: (context, state) {
            final receipt = state.extra! as ParsedReceipt;
            return Scaffold(
              body: Column(
                children: [
                  Text('Review ${receipt.merchant} ${receipt.amount}'),
                  TextButton(
                    onPressed: () => context.pop('reviewed'),
                    child: const Text('Finish'),
                  ),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Retake'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
    return ProviderScope(
      overrides: [
        imagePickerWrapperProvider.overrideWithValue(mockPicker),
        receiptOcrServiceProvider.overrideWithValue(mockOcrService),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  Future<void> openPicker(WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start: null'));
    await tester.pumpAndSettle();
  }

  group('ReceiptPickerScreen Widget Tests', () {
    testWidgets('renders header, scanning guidelines, and action buttons', (tester) async {
      await openPicker(tester);

      expect(find.text('Pindai struk'), findsOneWidget);
      expect(find.text('Supaya terbaca jelas'), findsOneWidget);
      expect(find.text('Ambil foto'), findsOneWidget);
      expect(find.text('Pilih dari galeri'), findsOneWidget);
    });

    testWidgets('tapping Ambil foto reads the photo and opens the review',
        (tester) async {
      const testPath = '/path/to/camera.jpg';
      final testResult = ReceiptScanResult(
        imagePath: testPath,
        rawText: 'INDOMARET\nTOTAL Rp 54.000',
        lines: const ['INDOMARET', 'TOTAL Rp 54.000'],
        timestamp: DateTime.utc(2026, 11, 1),
      );

      when(() => mockPicker.pickImage(source: ReceiptImageSource.camera))
          .thenAnswer((_) async => testPath);
      when(() => mockOcrService.processImage(testPath))
          .thenAnswer((_) async => testResult);

      await openPicker(tester);

      await tester.tap(find.text('Ambil foto'));
      await tester.pumpAndSettle();

      verify(() => mockPicker.pickImage(source: ReceiptImageSource.camera)).called(1);
      verify(() => mockOcrService.processImage(testPath)).called(1);

      expect(find.textContaining(RegExp('Review INDOMARET 54000', caseSensitive: false)), findsOneWidget);

      // What the review returns goes back to the page that opened the picker.
      await tester.tap(find.text('Finish'));
      await tester.pumpAndSettle();
      expect(find.text('Start: reviewed'), findsOneWidget);
    });

    testWidgets('tapping Pilih dari galeri reads the picture and opens the review', (tester) async {
      const testPath = '/path/to/gallery.jpg';
      final testResult = ReceiptScanResult(
        imagePath: testPath,
        rawText: 'ALFAMART\nTOTAL Rp 32.000',
        lines: const ['ALFAMART', 'TOTAL Rp 32.000'],
        timestamp: DateTime.utc(2026, 11, 1),
      );

      when(() => mockPicker.pickImage(source: ReceiptImageSource.gallery))
          .thenAnswer((_) async => testPath);
      when(() => mockOcrService.processImage(testPath))
          .thenAnswer((_) async => testResult);

      await openPicker(tester);

      await tester.tap(find.text('Pilih dari galeri'));
      await tester.pumpAndSettle();

      verify(() => mockPicker.pickImage(source: ReceiptImageSource.gallery)).called(1);
      verify(() => mockOcrService.processImage(testPath)).called(1);

      expect(find.textContaining(RegExp('Review ALFAMART 32000', caseSensitive: false)), findsOneWidget);

      // Coming back without a result allows another photo.
      await tester.tap(find.text('Retake'));
      await tester.pumpAndSettle();
      expect(find.text('Ambil foto'), findsOneWidget);
    });

    testWidgets('cancelling the camera returns to the start of the picker', (tester) async {
      when(() => mockPicker.pickImage(source: ReceiptImageSource.camera))
          .thenAnswer((_) async => null);

      await openPicker(tester);

      await tester.tap(find.text('Ambil foto'));
      await tester.pumpAndSettle();

      expect(find.text('Struk tidak terbaca'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Ambil foto'))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('says so when the photo has no text, and allows another photo', (tester) async {
      const testPath = '/path/to/blurry.jpg';
      final emptyResult = ReceiptScanResult(
        imagePath: testPath,
        rawText: '',
        lines: const [],
        timestamp: DateTime.utc(2026, 11, 1),
      );

      when(() => mockPicker.pickImage(source: ReceiptImageSource.camera))
          .thenAnswer((_) async => testPath);
      when(() => mockOcrService.processImage(testPath))
          .thenAnswer((_) async => emptyResult);

      await openPicker(tester);

      await tester.tap(find.text('Ambil foto'));
      await tester.pumpAndSettle();

      expect(find.text('Struk tidak terbaca'), findsOneWidget);
      expect(find.textContaining('Tidak ada tulisan yang terbaca'), findsOneWidget);

      await tester.tap(find.text('Ambil foto'));
      await tester.pumpAndSettle();
      verify(() => mockPicker.pickImage(source: ReceiptImageSource.camera)).called(2);
    });

    testWidgets('says what to do when reading the photo fails', (tester) async {
      const testPath = '/path/corrupted.jpg';
      when(() => mockPicker.pickImage(source: ReceiptImageSource.gallery))
          .thenAnswer((_) async => testPath);
      when(() => mockOcrService.processImage(testPath))
          .thenThrow(Exception('Corrupted file.'));

      await openPicker(tester);

      await tester.tap(find.text('Pilih dari galeri'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Foto gagal diproses'), findsOneWidget);
    });
  });
}
