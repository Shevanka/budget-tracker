import 'package:flutter/material.dart';

import '../../database/app_database.dart';
import '../constants/default_categories.dart';
import '../theme/category_colors.dart';

/// Outlined drawings for the category icons, which are stored as the code
/// points of their filled versions.
final Map<IconData, IconData> _outlined = {
  Icons.restaurant: Icons.restaurant_outlined,
  Icons.fastfood: Icons.fastfood_outlined,
  Icons.local_cafe: Icons.local_cafe_outlined,
  Icons.local_bar: Icons.local_bar_outlined,
  Icons.cake: Icons.cake_outlined,
  Icons.icecream: Icons.icecream_outlined,
  Icons.local_pizza: Icons.local_pizza_outlined,
  Icons.directions_car: Icons.directions_car_outlined,
  Icons.directions_bus: Icons.directions_bus_outlined,
  Icons.local_gas_station: Icons.local_gas_station_outlined,
  Icons.two_wheeler: Icons.two_wheeler_outlined,
  Icons.local_taxi: Icons.local_taxi_outlined,
  Icons.flight: Icons.flight_outlined,
  Icons.train: Icons.train_outlined,
  Icons.commute: Icons.commute_outlined,
  Icons.shopping_bag: Icons.shopping_bag_outlined,
  Icons.shopping_cart: Icons.shopping_cart_outlined,
  Icons.store: Icons.store_outlined,
  Icons.checkroom: Icons.checkroom_outlined,
  Icons.sell: Icons.sell_outlined,
  Icons.receipt_long: Icons.receipt_long_outlined,
  Icons.home: Icons.home_outlined,
  Icons.bolt: Icons.bolt_outlined,
  Icons.water_drop: Icons.water_drop_outlined,
  Icons.wifi: Icons.wifi_outlined,
  Icons.phone_android: Icons.phone_android_outlined,
  Icons.build: Icons.build_outlined,
  Icons.cleaning_services: Icons.cleaning_services_outlined,
  Icons.medical_services: Icons.medical_services_outlined,
  Icons.local_pharmacy: Icons.local_pharmacy_outlined,
  Icons.fitness_center: Icons.fitness_center_outlined,
  Icons.spa: Icons.spa_outlined,
  Icons.sports_soccer: Icons.sports_soccer_outlined,
  Icons.movie: Icons.movie_outlined,
  Icons.sports_esports: Icons.sports_esports_outlined,
  Icons.music_note: Icons.music_note_outlined,
  Icons.pets: Icons.pets_outlined,
  Icons.card_giftcard: Icons.card_giftcard_outlined,
  Icons.school: Icons.school_outlined,
  Icons.menu_book: Icons.menu_book_outlined,
  Icons.payments: Icons.payments_outlined,
  Icons.trending_up: Icons.trending_up_outlined,
  Icons.savings: Icons.savings_outlined,
  Icons.work: Icons.work_outlined,
  Icons.monetization_on: Icons.monetization_on_outlined,
  Icons.account_balance: Icons.account_balance_outlined,
  Icons.credit_card: Icons.credit_card_outlined,
  Icons.category: Icons.category_outlined,
  Icons.receipt: Icons.receipt_outlined,
  Icons.attach_money: Icons.attach_money_outlined,
  Icons.health_and_safety: Icons.health_and_safety_outlined,
  Icons.theater_comedy: Icons.theater_comedy_outlined,
  Icons.redeem: Icons.redeem_outlined,
  Icons.account_balance_wallet: Icons.account_balance_wallet_outlined,
  Icons.more_horiz: Icons.more_horiz_outlined,
};

/// Outlined version of a category [icon], or [icon] itself if there is none.
IconData outlinedCategoryIcon(IconData icon) => _outlined[icon] ?? icon;

/// Icon of [category] in its own colour. Decorative: the category name is
/// always written next to it.
class CategoryIcon extends StatelessWidget {
  const CategoryIcon(
    this.category, {
    super.key,
    this.size = 22,
    this.enabled = true,
  });

  /// Null for a transaction whose category no longer exists.
  final Category? category;
  final double size;

  /// Whether to use the category colour instead of grey.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    return ExcludeSemantics(
      child: Icon(
        category == null
            ? Icons.receipt_long_outlined
            : outlinedCategoryIcon(DefaultCategories.getIconData(category.icon)),
        size: size,
        color: category == null || !enabled
            ? Theme.of(context).colorScheme.onSurfaceVariant
            : readableCategoryColor(Color(category.color)),
      ),
    );
  }
}

/// [CategoryIcon] on a rounded grey square, for transaction rows.
class CategoryIconTile extends StatelessWidget {
  const CategoryIconTile(this.category, {super.key});

  final Category? category;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CategoryIcon(category, size: 24),
    );
  }
}
