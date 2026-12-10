import 'package:flutter/material.dart';
import '../models/game_models.dart';

/// Complete in-game Shop catalog matching the reference screenshots.
class ShopCatalog {
  ShopCatalog._();

  static const ShopProduct beginnerBundle = ShopProduct(
    id: 'bundle_beginner',
    title: 'BEGINNER BUNDLE',
    coins: 300,
    drills: 1,
    hammers: 1,
    brooms: 1,
    priceLabel: '₹100.00',
    ribbonText: 'LIMITED OFFER',
    isBundle: true,
    cardTopColor: Color(0xFFA77BFF),
    cardBottomColor: Color(0xFFF5D547),
  );

  static const List<ShopProduct> bundles = [
    beginnerBundle,
    ShopProduct(
      id: 'bundle_master',
      title: 'MASTER BUNDLE',
      coins: 900,
      drills: 5,
      hammers: 5,
      brooms: 5,
      priceLabel: '₹690.00',
      isBundle: true,
      cardTopColor: Color(0xFF9EC6F8),
      cardBottomColor: Color(0xFF6EA5EA),
    ),
    ShopProduct(
      id: 'bundle_mega',
      title: 'MEGA BUNDLE',
      coins: 2000,
      drills: 15,
      hammers: 15,
      brooms: 15,
      priceLabel: '₹1,950.00',
      ribbonText: 'POPULAR',
      isBundle: true,
      cardTopColor: Color(0xFF9EC6F8),
      cardBottomColor: Color(0xFF6EA5EA),
    ),
    ShopProduct(
      id: 'bundle_ultra',
      title: 'ULTRA BUNDLE',
      coins: 5000,
      drills: 35,
      hammers: 35,
      brooms: 35,
      priceLabel: '₹3,950.00',
      isBundle: true,
      cardTopColor: Color(0xFF9EC6F8),
      cardBottomColor: Color(0xFF6EA5EA),
    ),
  ];

  static const List<ShopProduct> coinPacks = [
    ShopProduct(id: 'coins_300', title: '300', coins: 300, priceLabel: '₹200.00'),
    ShopProduct(id: 'coins_800', title: '800', coins: 800, priceLabel: '₹490.00'),
    ShopProduct(id: 'coins_1500', title: '1500', coins: 1500, priceLabel: '₹990.00'),
    ShopProduct(id: 'coins_2100', title: '2100', coins: 2100, priceLabel: '₹1,500.00'),
    ShopProduct(id: 'coins_4500', title: '4500', coins: 4500, priceLabel: '₹2,950.00'),
    ShopProduct(id: 'coins_12000', title: '12000', coins: 12000, priceLabel: '₹4,950.00'),
  ];
}
