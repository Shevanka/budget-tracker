import 'package:flutter/material.dart';

import '../../../../core/widgets/widgets.dart';

/// Swatches for the colour of a category.
class CategoryColorPicker extends StatelessWidget {
  const CategoryColorPicker({
    super.key,
    required this.selectedColor,
    required this.onColorSelected,
    this.colors = defaultColors,
  });

  /// The currently selected color integer (ARGB).
  final int selectedColor;

  /// Callback triggered when a color is tapped.
  final ValueChanged<int> onColorSelected;

  /// Optional custom palette of colors. Defaults to [defaultColors].
  final List<int> colors;

  static const Map<int, String> colorNames = {
    0xFFE53935: 'Merah',
    0xFFD81B60: 'Merah muda',
    0xFF8E24AA: 'Ungu',
    0xFF5E35B1: 'Ungu tua',
    0xFF3949AB: 'Nila',
    0xFF1E88E5: 'Biru',
    0xFF039BE5: 'Biru muda',
    0xFF00ACC1: 'Biru toska',
    0xFF00897B: 'Hijau toska',
    0xFF43A047: 'Hijau',
    0xFF7CB342: 'Hijau muda',
    0xFFFDD835: 'Kuning',
    0xFFFB8C00: 'Oranye',
    0xFFF4511E: 'Oranye tua',
    0xFF6D4C41: 'Cokelat',
    0xFF546E7A: 'Abu-abu biru',
  };

  static const List<int> defaultColors = [
    0xFFE53935,
    0xFFD81B60,
    0xFF8E24AA,
    0xFF5E35B1,
    0xFF3949AB,
    0xFF1E88E5,
    0xFF039BE5,
    0xFF00ACC1,
    0xFF00897B,
    0xFF43A047,
    0xFF7CB342,
    0xFFFDD835,
    0xFFFB8C00,
    0xFFF4511E,
    0xFF6D4C41,
    0xFF546E7A,
  ];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const GroupLabel('Warna'),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: colors.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 8,
            mainAxisExtent: 48,
          ),
          itemBuilder: (context, index) {
            final color = colors[index];
            final isSelected = color == selectedColor;
            final name = colorNames[color] ?? 'Warna ${index + 1}';

            return Tooltip(
              message: name,
              excludeFromSemantics: true,
              child: Semantics(
                button: true,
                selected: isSelected,
                label: name,
                child: InkWell(
                  onTap: () => onColorSelected(color),
                  borderRadius: BorderRadius.circular(12),
                  child: Center(
                    child: Container(
                      width: 38,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: isSelected
                          ? BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                              border:
                                  Border.all(color: scheme.primary, width: 2),
                            )
                          : null,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Color(color),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
