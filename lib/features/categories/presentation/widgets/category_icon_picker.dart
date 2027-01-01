import 'package:flutter/material.dart';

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

  /// The category color used to highlight the selected icon.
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
      tags: ['dining', 'dinner', 'lunch', 'eat', 'meal'],
    ),
    CategoryIconItem(
      icon: Icons.fastfood,
      name: 'Makanan Cepat Saji',
      group: 'Makanan',
      tags: ['burger', 'fries', 'snack', 'junk food'],
    ),
    CategoryIconItem(
      icon: Icons.local_cafe,
      name: 'Kopi & Kafe',
      group: 'Makanan',
      tags: ['coffee', 'tea', 'cafe', 'starbucks', 'beverage'],
    ),
    CategoryIconItem(
      icon: Icons.local_bar,
      name: 'Bar',
      group: 'Makanan',
      tags: ['drink', 'beer', 'cocktail', 'nightlife', 'wine'],
    ),
    CategoryIconItem(
      icon: Icons.cake,
      name: 'Roti & Kue',
      group: 'Makanan',
      tags: ['dessert', 'sweet', 'birthday', 'pastry'],
    ),
    CategoryIconItem(
      icon: Icons.icecream,
      name: 'Es Krim',
      group: 'Makanan',
      tags: ['snack', 'gelato', 'dessert'],
    ),
    CategoryIconItem(
      icon: Icons.local_pizza,
      name: 'Pizza',
      group: 'Makanan',
      tags: ['italian', 'dinner', 'takeout'],
    ),

    // Transport & Travel
    CategoryIconItem(
      icon: Icons.directions_car,
      name: 'Mobil',
      group: 'Transportasi',
      tags: ['drive', 'vehicle', 'automobile'],
    ),
    CategoryIconItem(
      icon: Icons.directions_bus,
      name: 'Bus & Angkutan',
      group: 'Transportasi',
      tags: ['public transport', 'transjakarta', 'commute'],
    ),
    CategoryIconItem(
      icon: Icons.local_gas_station,
      name: 'Bensin',
      group: 'Transportasi',
      tags: ['petrol', 'gasoline', 'pertamina', 'shell', 'bensin'],
    ),
    CategoryIconItem(
      icon: Icons.two_wheeler,
      name: 'Motor & Sepeda',
      group: 'Transportasi',
      tags: ['motorbike', 'scooter', 'motor', 'ojek'],
    ),
    CategoryIconItem(
      icon: Icons.local_taxi,
      name: 'Taksi & Ojek Online',
      group: 'Transportasi',
      tags: ['grab', 'gojek', 'maxim', 'cab'],
    ),
    CategoryIconItem(
      icon: Icons.flight,
      name: 'Pesawat',
      group: 'Transportasi',
      tags: ['travel', 'vacation', 'holiday', 'plane'],
    ),
    CategoryIconItem(
      icon: Icons.train,
      name: 'Kereta',
      group: 'Transportasi',
      tags: ['mrt', 'lrt', 'kai', 'subway'],
    ),
    CategoryIconItem(
      icon: Icons.commute,
      name: 'Perjalanan Harian',
      group: 'Transportasi',
      tags: ['travel', 'work route'],
    ),

    // Shopping
    CategoryIconItem(
      icon: Icons.shopping_bag,
      name: 'Tas Belanja',
      group: 'Belanja',
      tags: ['mall', 'retail', 'clothes', 'purchase'],
    ),
    CategoryIconItem(
      icon: Icons.shopping_cart,
      name: 'Supermarket',
      group: 'Belanja',
      tags: ['groceries', 'indomaret', 'alfamart', 'market'],
    ),
    CategoryIconItem(
      icon: Icons.store,
      name: 'Toko',
      group: 'Belanja',
      tags: ['convenience', 'outlet'],
    ),
    CategoryIconItem(
      icon: Icons.checkroom,
      name: 'Pakaian',
      group: 'Belanja',
      tags: ['apparel', 'shoes', 'outfit', 'wardrobe'],
    ),
    CategoryIconItem(
      icon: Icons.sell,
      name: 'Diskon & Promo',
      group: 'Belanja',
      tags: ['discount', 'promo', 'clearance'],
    ),

    // Bills & Utilities
    CategoryIconItem(
      icon: Icons.receipt_long,
      name: 'Tagihan & Faktur',
      group: 'Tagihan',
      tags: ['utility', 'tax', 'receipt', 'tagihan'],
    ),
    CategoryIconItem(
      icon: Icons.home,
      name: 'Rumah & Kos',
      group: 'Tagihan',
      tags: ['apartment', 'kost', 'mortgage', 'property'],
    ),
    CategoryIconItem(
      icon: Icons.bolt,
      name: 'Listrik',
      group: 'Tagihan',
      tags: ['pln', 'token', 'power', 'energy'],
    ),
    CategoryIconItem(
      icon: Icons.water_drop,
      name: 'Air',
      group: 'Tagihan',
      tags: ['pdam', 'water utility'],
    ),
    CategoryIconItem(
      icon: Icons.wifi,
      name: 'Internet & WiFi',
      group: 'Tagihan',
      tags: ['broadband', 'indihome', 'biznet', 'data'],
    ),
    CategoryIconItem(
      icon: Icons.phone_android,
      name: 'Pulsa & Ponsel',
      group: 'Tagihan',
      tags: ['pulsa', 'telecom', 'telkomsel', 'xl', 'indosat'],
    ),
    CategoryIconItem(
      icon: Icons.build,
      name: 'Perbaikan',
      group: 'Tagihan',
      tags: ['maintenance', 'hardware', 'service'],
    ),
    CategoryIconItem(
      icon: Icons.cleaning_services,
      name: 'Kebersihan & Laundry',
      group: 'Tagihan',
      tags: ['laundry', 'maid', 'hygiene'],
    ),

    // Health & Wellness
    CategoryIconItem(
      icon: Icons.medical_services,
      name: 'Medis',
      group: 'Kesehatan',
      tags: ['hospital', 'doctor', 'clinic', 'dentist'],
    ),
    CategoryIconItem(
      icon: Icons.local_pharmacy,
      name: 'Apotek',
      group: 'Kesehatan',
      tags: ['medicine', 'drugs', 'apotek', 'vitamins'],
    ),
    CategoryIconItem(
      icon: Icons.fitness_center,
      name: 'Kebugaran',
      group: 'Kesehatan',
      tags: ['workout', 'exercise', 'training', 'sport'],
    ),
    CategoryIconItem(
      icon: Icons.spa,
      name: 'Perawatan Diri',
      group: 'Kesehatan',
      tags: ['salon', 'barber', 'haircut', 'skincare'],
    ),
    CategoryIconItem(
      icon: Icons.sports_soccer,
      name: 'Olahraga',
      group: 'Kesehatan',
      tags: ['football', 'badminton', 'match', 'futsal'],
    ),

    // Leisure & Life
    CategoryIconItem(
      icon: Icons.movie,
      name: 'Bioskop',
      group: 'Hiburan',
      tags: ['netflix', 'film', 'theater', 'xx1'],
    ),
    CategoryIconItem(
      icon: Icons.sports_esports,
      name: 'Gim',
      group: 'Hiburan',
      tags: ['playstation', 'steam', 'xbox', 'nintendo'],
    ),
    CategoryIconItem(
      icon: Icons.music_note,
      name: 'Musik',
      group: 'Hiburan',
      tags: ['spotify', 'concert', 'streaming'],
    ),
    CategoryIconItem(
      icon: Icons.pets,
      name: 'Hewan Peliharaan',
      group: 'Hiburan',
      tags: ['dog', 'cat', 'veterinary', 'pet food'],
    ),
    CategoryIconItem(
      icon: Icons.card_giftcard,
      name: 'Hadiah & Donasi',
      group: 'Hiburan',
      tags: ['present', 'charity', 'birthday', 'zakat'],
    ),
    CategoryIconItem(
      icon: Icons.school,
      name: 'Pendidikan',
      group: 'Hiburan',
      tags: ['tuition', 'course', 'college', 'books'],
    ),
    CategoryIconItem(
      icon: Icons.menu_book,
      name: 'Buku',
      group: 'Hiburan',
      tags: ['reading', 'novel', 'study'],
    ),

    // Finance & Income
    CategoryIconItem(
      icon: Icons.payments,
      name: 'Gaji & Upah',
      group: 'Keuangan',
      tags: ['payroll', 'paycheck', 'gaji', 'income'],
    ),
    CategoryIconItem(
      icon: Icons.trending_up,
      name: 'Investasi',
      group: 'Keuangan',
      tags: ['stocks', 'crypto', 'shares', 'mutual fund', 'reksadana'],
    ),
    CategoryIconItem(
      icon: Icons.savings,
      name: 'Tabungan',
      group: 'Keuangan',
      tags: ['tabungan', 'piggy bank', 'emergency fund'],
    ),
    CategoryIconItem(
      icon: Icons.work,
      name: 'Kerja Sampingan & Lepas',
      group: 'Keuangan',
      tags: ['freelance', 'project', 'gig', 'hustle'],
    ),
    CategoryIconItem(
      icon: Icons.monetization_on,
      name: 'Bonus & Uang Saku',
      group: 'Keuangan',
      tags: ['thr', 'bonus', 'dividend', 'reward'],
    ),
    CategoryIconItem(
      icon: Icons.account_balance,
      name: 'Bank & Transfer',
      group: 'Keuangan',
      tags: ['atm', 'bca', 'mandiri', 'bni', 'transfer'],
    ),
    CategoryIconItem(
      icon: Icons.credit_card,
      name: 'Kartu Kredit',
      group: 'Keuangan',
      tags: ['card', 'installment', 'cicilan'],
    ),
  ];

  static const List<String> groups = [
    'Semua',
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
        : 'Semua';
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CategoryIconItem> get _filteredIcons {
    return CategoryIconPicker.allIcons.where((item) {
      if (_selectedGroup != 'Semua' && item.group != _selectedGroup) {
        return false;
      }
      return item.matches(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filtered = _filteredIcons;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Section Title
        Text(
          'Ikon',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),

        // Search Input
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Cari ikon (mis. makan, gaji, mobil)...',
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    tooltip: 'Hapus pencarian',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onChanged: (val) {
            setState(() => _searchQuery = val.trim());
          },
        ),
        const SizedBox(height: 8),

        // Group Filter Chips
        SizedBox(
          height: 48,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: CategoryIconPicker.groups.map((group) {
                final isSelected = group == _selectedGroup;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(group),
                    selected: isSelected,
                    labelStyle: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedGroup = group);
                      }
                    },
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Icons Grid Box
        Container(
          height: 180,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                        size: 32,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tidak ada ikon untuk "$_searchQuery"',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  itemCount: filtered.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index) {
                    final item = filtered[index];
                    final isSelected = item.icon == widget.selectedIcon;

                    return Tooltip(
                      message: item.name,
                      child: Semantics(
                        button: true,
                        selected: isSelected,
                        label: item.name,
                        child: InkWell(
                          onTap: () => widget.onIconSelected(item.icon),
                          borderRadius: BorderRadius.circular(10),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Color(widget.selectedColor)
                                  : colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? Color(widget.selectedColor)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              item.icon,
                              color: isSelected
                                  ? (ThemeData.estimateBrightnessForColor(Color(widget.selectedColor)) == Brightness.dark
                                      ? Colors.white
                                      : Colors.black87)
                                  : colorScheme.onSurfaceVariant,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
