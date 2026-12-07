// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:rasid/core/strings/app_strings.dart';

/// Stable, bundled icon keys for containers, branches and seeded categories.
abstract final class IconRegistry {
  static const fallbackKey = 'wallet';
  static const icons = <String, IconData>{
    'wallet': Icons.account_balance_wallet_outlined,
    'cash': Icons.payments_outlined,
    'bank': Icons.account_balance_outlined,
    'card': Icons.credit_card_outlined,
    'mobile_wallet': Icons.phone_android_outlined,
    'savings': Icons.savings_outlined,
    'rent': Icons.home_outlined,
    'bills': Icons.receipt_long_outlined,
    'subscriptions': Icons.subscriptions_outlined,
    'food': Icons.restaurant_outlined,
    'transport': Icons.directions_bus_outlined,
    'spending': Icons.shopping_bag_outlined,
    'fun': Icons.celebration_outlined,
    'shopping': Icons.shopping_cart_outlined,
    'health': Icons.medical_services_outlined,
    'entertainment': Icons.movie_outlined,
    'fees': Icons.request_quote_outlined,
    'salary': Icons.account_balance_outlined,
    'freelance': Icons.laptop_outlined,
    'transfer': Icons.swap_horiz_outlined,
    'adjustment': Icons.tune_outlined,
    'other': Icons.category_outlined,
    'home': Icons.house_outlined,
    'gift': Icons.card_giftcard_outlined,
    'education': Icons.school_outlined,
    'travel': Icons.flight_outlined,
    'car': Icons.directions_car_outlined,
    'fuel': Icons.local_gas_station_outlined,
    'groceries': Icons.local_grocery_store_outlined,
    'coffee': Icons.local_cafe_outlined,
    'restaurant': Icons.dining_outlined,
    'fitness': Icons.fitness_center_outlined,
    'insurance': Icons.shield_outlined,
    'utilities': Icons.bolt_outlined,
    'phone': Icons.phone_outlined,
    'internet': Icons.wifi_outlined,
    'pet': Icons.pets_outlined,
    'family': Icons.people_outline,
    'work': Icons.work_outline,
    'investment': Icons.trending_up_outlined,
    'emergency': Icons.health_and_safety_outlined,
  };

  static IconData resolve(String key) => icons[key] ?? icons[fallbackKey]!;
  static String label(String key) =>
      AppStrings.iconLabels[key] ?? AppStrings.iconLabels[fallbackKey]!;
}
