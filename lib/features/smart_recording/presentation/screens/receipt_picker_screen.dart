import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../../routing/app_routes.dart';
import '../../models/receipt_scan_result.dart';
import '../../providers/smart_recording_provider.dart';
import '../../services/image_picker_wrapper.dart';

/// Takes or picks a photo of a receipt, reads its text on the device, and opens
/// the review screen.
///
/// Pops with whatever the review screen returns: the saved transaction, or the
/// receipt data to finish in the transaction form.
class ReceiptPickerScreen extends ConsumerWidget {
  const ReceiptPickerScreen({super.key});

  Future<void> _review(
    BuildContext context,
    WidgetRef ref,
    ReceiptScanResult scan,
  ) async {
    final receipt = ref.read(receiptParserProvider).parse(scan);
    final result = await context.push<Object?>(
      AppRoute.receiptReview.path,
      extra: receipt,
    );
    if (!context.mounted) return;
    ref.read(receiptScannerProvider.notifier).reset();
    if (result != null) Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final state = ref.watch(receiptScannerProvider);
    final notifier = ref.read(receiptScannerProvider.notifier);

    ref.listen<ReceiptScannerState>(receiptScannerProvider, (_, next) {
      if (next is ReceiptScannerSuccess && next.result.hasText) {
        _review(context, ref, next.result);
      } else if (next is ReceiptScannerError) {
        debugPrint('Receipt scan failed: ${next.message}');
      }
    });

    final status = switch (state) {
      ReceiptScannerPicking(source: ReceiptImageSource.camera) =>
        'Membuka kamera',
      ReceiptScannerPicking() => 'Membuka galeri',
      ReceiptScannerProcessing() => 'Membaca struk',
      _ => null,
    };
    final failure = switch (state) {
      ReceiptScannerError() =>
        'Foto gagal diproses. Coba ambil ulang atau pilih foto lain.',
      ReceiptScannerSuccess(:final result) when !result.hasText =>
        'Tidak ada tulisan yang terbaca di foto ini. Coba foto ulang di tempat '
            'yang lebih terang.',
      _ => null,
    };

    void scan(ReceiptImageSource source) => notifier.scanFromSource(source);

    return Scaffold(
      appBar: AppBar(title: const Text('Pindai struk')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Container(
                constraints: const BoxConstraints(minHeight: 300),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (status != null)
                      const SizedBox.square(
                        dimension: 44,
                        child: CircularProgressIndicator(),
                      )
                    else
                      Icon(
                        failure != null
                            ? Icons.error_outline
                            : Icons.document_scanner_outlined,
                        size: 48,
                        color: failure != null ? colors.error : colors.primary,
                      ),
                    const SizedBox(height: 16),
                    if (failure != null) ...[
                      Text(
                        'Struk tidak terbaca',
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      status ??
                          failure ??
                          'Foto struk belanja, lalu total, toko, dan '
                              'tanggalnya terisi otomatis',
                      style: theme.textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const GroupLabel('Supaya terbaca jelas'),
            const SizedBox(height: 8),
            Text(
              'Cari tempat terang tanpa bayangan. Ratakan struk, lalu pastikan '
              'nama toko, tanggal, dan total terlihat.',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          FilledButton(
            onPressed:
                status != null ? null : () => scan(ReceiptImageSource.camera),
            child: const Text('Ambil foto'),
          ),
          OutlinedButton(
            onPressed:
                status != null ? null : () => scan(ReceiptImageSource.gallery),
            child: const Text('Pilih dari galeri'),
          ),
        ],
      ),
    );
  }
}
