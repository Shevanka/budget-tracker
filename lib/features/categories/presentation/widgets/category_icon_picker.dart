import 'package:flutter/material.dart';

import '../../../../core/theme/category_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../database/converters/transaction_type.dart';

/// Represents a curated category icon with name, category group, and search tags.
class CategoryIconItem {
  const CategoryIconItem({
    required this.icon,
    required this.name,
    required this.group,
    this.tags = const [],
  });

  final IconData icon;
  final String name;
  final String group;
  final List<String> tags;

  bool matches(String query) {
    if (query.isEmpty) return true;
    final lower = query.toLowerCase();
    if (name.toLowerCase().contains(lower)) return true;
    if (group.toLowerCase().contains(lower)) return true;
    return tags.any((tag) => tag.toLowerCase().contains(lower));
  }
}

/// Reusable icon picker widget with categorized filtering and real-time search.
class CategoryIconPicker extends StatefulWidget {
  const CategoryIconPicker({
    super.key,
    required this.selectedIcon,
    required this.selectedColor,
    required this.onIconSelected,
    this.categoryType,
  });

  /// The currently selected icon.
  final IconData selectedIcon;

  /// The category color used to draw the selected icon.
  final int selectedColor;

  /// Callback when an icon is selected.
  final ValueChanged<IconData> onIconSelected;

  /// Optional context transaction type for default group selection.
  final TransactionType? categoryType;

  /// Curated icon catalogue organized into groups with search tags.
  static const List<CategoryIconItem> allIcons = [
    // Food & Dining
    CategoryIconItem(
      icon: Icons.restaurant,
      name: 'Restoran',
      group: 'Makanan',
      tags: ['restaurant', 'food', 'dining', 'dinner', 'lunch', 'eat', 'meal'],
    ),
    CategoryIconItem(
      icon: Icons.fastfood,
      name: 'Makanan cepat saji',
      group: 'Makanan',
      tags: ['fast food', 'food', 'burger', 'fries', 'snack', 'junk food'],
    ),
    CategoryIconItem(
      icon: Icons.local_cafe,
      name: 'Kopi dan kafe',
      group: 'Makanan',
      tags: ['coffee & cafe', 'food', 'coffee', 'tea', 'cafe', 'starbucks', 'beverage'],
    ),
    CategoryIconItem(
      icon: Icons.local_bar,
      name: 'Bar',
      group: 'Makanan',
      tags: ['bar & alcohol', 'food', 'drink', 'beer', 'cocktail', 'nightlife', 'wine'],
    ),
    CategoryIconItem(
      icon: Icons.cake,
      name: 'Roti dan kue',
      group: 'Makanan',
      tags: ['bakery & cake', 'food', 'dessert', 'sweet', 'birthday', 'pastry'],
    ),
    CategoryIconItem(
      icon: Icons.icecream,
      name: 'Es krim',
      group: 'Makanan',
      tags: ['ice cream', 'food', 'snack', 'gelato', 'dessert'],
    ),
    CategoryIconItem(
      icon: Icons.local_pizza,
      name: 'Piza',
      group: 'Makanan',
      tags: ['pizza', 'food', 'italian', 'dinner', 'takeout'],
    ),

    // Transport & Travel
    CategoryIconItem(
      icon: Icons.directions_car,
      name: 'Mobil',
      group: 'Transportasi',
      tags: ['car & auto', 'transport', 'drive', 'vehicle', 'automobile'],
    ),
    CategoryIconItem(
      icon: Icons.directions_bus,
      name: 'Bus',
      group: 'Transportasi',
      tags: ['bus & transit', 'transport', 'public transport', 'transjakarta', 'commute'],
    ),
    CategoryIconItem(
      icon: Icons.local_gas_station,
      name: 'Bensin',
      group: 'Transportasi',
      tags: ['fuel & gas', 'transport', 'petrol', 'gasoline', 'pertamina', 'shell', 'bensin'],
    ),
    CategoryIconItem(
      icon: Icons.two_wheeler,
      name: 'Motor',
      group: 'Transportasi',
      tags: ['motorcycle & bike', 'transport', 'motorbike', 'scooter', 'motor', 'ojek'],
    ),
    CategoryIconItem(
      icon: Icons.local_taxi,
      name: 'Taksi dan ojek',
      group: 'Transportasi',
      tags: ['taxi & rideshare', 'transport', 'grab', 'gojek', 'maxim', 'cab'],
    ),
    CategoryIconItem(
      icon: Icons.flight,
      name: 'Pesawat',
      group: 'Transportasi',
      tags: ['flight & airplane', 'transport', 'travel', 'vacation', 'holiday', 'plane'],
    ),
    CategoryIconItem(
      icon: Icons.train,
      name: 'Kereta',
      group: 'Transportasi',
      tags: ['train & railway', 'transport', 'mrt', 'lrt', 'kai', 'subway'],
    ),
    CategoryIconItem(
      icon: Icons.commute,
      name: 'Perjalanan harian',
      group: 'Transportasi',
      tags: ['daily commute', 'transport', 'travel', 'work route'],
    ),

    // Shopping
    CategoryIconItem(
      icon: Icons.shopping_bag,
      name: 'Tas belanja',
      group: 'Belanja',
      tags: ['shopping bag', 'shopping', 'mall', 'retail', 'clothes', 'purchase'],
    ),
    CategoryIconItem(
      icon: Icons.shopping_cart,
      name: 'Supermarket',
      group: 'Belanja',
      tags: ['supermarket', 'shopping', 'groceries', 'indomaret', 'alfamart', 'market'],
    ),
    CategoryIconItem(
      icon: Icons.store,
      name: 'Toko',
      group: 'Belanja',
      tags: ['store & shop', 'shopping', 'convenience', 'outlet'],
    ),
    CategoryIconItem(
      icon: Icons.checkroom,
      name: 'Pakaian',
      group: 'Belanja',
      tags: ['fashion & clothes', 'shopping', 'apparel', 'shoes', 'outfit', 'wardrobe'],
    ),
    CategoryIconItem(
      icon: Icons.sell,
      name: 'Diskon',
      group: 'Belanja',
      tags: ['deals & sales', 'shopping', 'discount', 'promo', 'clearance'],
    ),

    // Bills & Utilities
    CategoryIconItem(
      icon: Icons.receipt_long,
      name: 'Tagihan',
      group: 'Tagihan',
      tags: ['bills & invoice', 'bills', 'utility', 'tax', 'receipt', 'tagihan'],
    ),
    CategoryIconItem(
      icon: Icons.home,
      name: 'Rumah dan sewa',
      group: 'Tagihan',
      tags: ['housing & rent', 'bills', 'apartment', 'kost', 'mortgage', 'property'],
    ),
    CategoryIconItem(
      icon: Icons.bolt,
      name: 'Listrik',
      group: 'Tagihan',
      tags: ['electricity', 'bills', 'pln', 'token', 'power', 'energy'],
    ),
    CategoryIconItem(
      icon: Icons.water_drop,
      name: 'Air',
      group: 'Tagihan',
      tags: ['water & utilities', 'bills', 'pdam', 'water utility'],
    ),
    CategoryIconItem(
      icon: Icons.wifi,
      name: 'Internet',
      group: 'Tagihan',
      tags: ['internet & wifi', 'bills', 'broadband', 'indihome', 'biznet', 'data'],
    ),
    CategoryIconItem(
      icon: Icons.phone_android,
      name: 'Ponsel dan pulsa',
      group: 'Tagihan',
      tags: ['mobile phone', 'bills', 'pulsa', 'telecom', 'telkomsel', 'xl', 'indosat'],
    ),
    CategoryIconItem(
      icon: Icons.build,
      name: 'Perbaikan',
      group: 'Tagihan',
      tags: ['repair & tools', 'bills', 'maintenance', 'hardware', 'service'],
    ),
    CategoryIconItem(
      icon: Icons.cleaning_services,
      name: 'Cucian',
      group: 'Tagihan',
      tags: ['cleaning & laundry', 'bills', 'laundry', 'maid', 'hygiene'],
    ),

    // Health & Wellness
    CategoryIconItem(
      icon: Icons.medical_services,
      name: 'Dokter',
      group: 'Kesehatan',
      tags: ['medical & health', 'health', 'hospital', 'doctor', 'clinic', 'dentist'],
    ),
    CategoryIconItem(
      icon: Icons.local_pharmacy,
      name: 'Apotek',
      group: 'Kesehatan',
      tags: ['pharmacy', 'health', 'medicine', 'drugs', 'apotek', 'vitamins'],
    ),
    CategoryIconItem(
      icon: Icons.fitness_center,
      name: 'Olahraga',
      group: 'Kesehatan',
      tags: ['fitness & gym', 'health', 'workout', 'exercise', 'training', 'sport'],
    ),
    CategoryIconItem(
      icon: Icons.spa,
      name: 'Perawatan diri',
      group: 'Kesehatan',
      tags: ['beauty & spa', 'health', 'salon', 'barber', 'haircut', 'skincare'],
    ),
    CategoryIconItem(
      icon: Icons.sports_soccer,
      name: 'Sepak bola',
      group: 'Kesehatan',
      tags: ['sports & games', 'health', 'football', 'badminton', 'match', 'futsal'],
    ),

    // Leisure & Life
    CategoryIconItem(
      icon: Icons.movie,
      name: 'Film',
      group: 'Hiburan',
      tags: ['cinema & movie', 'leisure', 'netflix', 'film', 'theater', 'xx1'],
    ),
    CategoryIconItem(
      icon: Icons.sports_esports,
      name: 'Gim',
      group: 'Hiburan',
      tags: ['gaming', 'leisure', 'playstation', 'steam', 'xbox', 'nintendo'],
    ),
    CategoryIconItem(
      icon: Icons.music_note,
      name: 'Musik',
      group: 'Hiburan',
      tags: ['music & audio', 'leisure', 'spotify', 'concert', 'streaming'],
    ),
    CategoryIconItem(
      icon: Icons.pets,
      name: 'Hewan peliharaan',
      group: 'Hiburan',
      tags: ['pets', 'leisure', 'dog', 'cat', 'veterinary', 'pet food'],
    ),
    CategoryIconItem(
      icon: Icons.card_giftcard,
      name: 'Hadiah dan donasi',
      group: 'Hiburan',
      tags: ['gift & donation', 'leisure', 'present', 'charity', 'birthday', 'zakat'],
    ),
    CategoryIconItem(
      icon: Icons.school,
      name: 'Pendidikan',
      group: 'Hiburan',
      tags: ['education & school', 'leisure', 'tuition', 'course', 'college', 'books'],
    ),
    CategoryIconItem(
      icon: Icons.menu_book,
      name: 'Buku',
      group: 'Hiburan',
      tags: ['books & learning', 'leisure', 'reading', 'novel', 'study'],
    ),

    // Finance & Income
    CategoryIconItem(
      icon: Icons.payments,
      name: 'Gaji',
      group: 'Keuangan',
      tags: ['salary & wages', 'finance', 'payroll', 'paycheck', 'gaji', 'income'],
    ),
    CategoryIconItem(
      icon: Icons.trending_up,
      name: 'Investasi',
      group: 'Keuangan',
      tags: ['investments', 'finance', 'stocks', 'crypto', 'shares', 'mutual fund', 'reksadana'],
    ),
    CategoryIconItem(
      icon: Icons.savings,
      name: 'Tabungan',
      group: 'Keuangan',
      tags: ['savings & deposit', 'finance', 'tabungan', 'piggy bank', 'emergency fund'],
    ),
    CategoryIconItem(
      icon: Icons.work,
      name: 'Kerja sampingan',
      group: 'Keuangan',
      tags: ['side job & freelance', 'finance', 'freelance', 'project', 'gig', 'hustle'],
    ),
    CategoryIconItem(
      icon: Icons.monetization_on,
      name: 'Bonus',
      group: 'Keuangan',
      tags: ['bonus & allowance', 'finance', 'thr', 'bonus', 'dividend', 'reward'],
    ),
    CategoryIconItem(
      icon: Icons.account_balance,
      name: 'Bank',
      group: 'Keuangan',
      tags: ['bank & transfer', 'finance', 'atm', 'bca', 'mandiri', 'bni', 'transfer'],
    ),
    CategoryIconItem(
      icon: Icons.credit_card,
      name: 'Kartu kredit',
      group: 'Keuangan',
      tags: ['credit card', 'finance', 'card', 'installment', 'cicilan'],
    ),
  ];

  static const String allGroups = 'Semua';

  static const List<String> groups = [
    allGroups,
    'Makanan',
    'Transportasi',
    'Belanja',
    'Tagihan',
    'Kesehatan',
    'Hiburan',
    'Keuangan',
  ];

  @override
  State<CategoryIconPicker> createState() => _CategoryIconPickerState();
}

class _CategoryIconPickerState extends State<CategoryIconPicker> {
  final TextEditingController _searchController = TextEditingController();
  late String _selectedGroup;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selectedGroup = widget.categoryType == TransactionType.income
        ? 'Keuangan'
        : CategoryIconPicker.allGroups;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CategoryIconItem> get _filteredIcons {
    return CategoryIconPicker.allIcons.where((item) {
      if (_selectedGroup != CategoryIconPicker.allGroups && item.group != _selectedGroup) {
        return false;
      }
      return item.matches(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filtered = _filteredIcons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const GroupLabel('Ikon'),
        const SizedBox(height: 8),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari ikon, misalnya bensin',
            prefixIcon: const Icon(Icons.search, size: 22),
            suffixIcon: _searchQuery.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  ),
          ),
          onChanged: (value) => setState(() => _searchQuery = value.trim()),
        ),
        const SizedBox(height: 4),
        AppChoiceChips<String>(
          values: CategoryIconPicker.groups,
          labelOf: (group) => group,
          selected: _selectedGroup,
          onSelected: (group) => setState(() => _selectedGroup = group),
          scrollable: true,
        ),
        const SizedBox(height: 4),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Tidak ada ikon untuk "$_searchQuery". Coba kata lain.',
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: filtered.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 52,
            ),
            itemBuilder: (context, index) {
              final item = filtered[index];
              final isSelected = item.icon == widget.selectedIcon;

              return Tooltip(
                message: item.name,
                excludeFromSemantics: true,
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  label: item.name,
                  child: Material(
                    color: isSelected
                        ? colors.primaryContainer
                        : colors.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: isSelected
                          ? BorderSide(color: colors.primary, width: 2)
                          : BorderSide.none,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => widget.onIconSelected(item.icon),
                      child: Icon(
                        outlinedCategoryIcon(item.icon),
                        size: 24,
                        color: isSelected
                            ? readableCategoryColor(Color(widget.selectedColor))
                            : colors.onSurface,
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
