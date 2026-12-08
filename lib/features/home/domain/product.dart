import 'dart:typed_data';
import 'package:flutter/material.dart';

const List<String> kProductConditions = ['New', 'Used', 'Old'];

/// The feed's order, the same as the server's: newest first, then by id.
int newestFirst(Product a, Product b) {
  final epoch = DateTime.fromMillisecondsSinceEpoch(0);
  final byDate = (b.createdAt ?? epoch).compareTo(a.createdAt ?? epoch);
  return byDate != 0 ? byDate : b.id.compareTo(a.id);
}

class Product {
  final String id;
  final String name;
  final String category;
  final Color color;
  final String description;
  final String condition;

  /// Where the item can be collected. Null for posts created before the
  /// address field existed.
  final String? address;
  final List<Uint8List> images;
  final List<String> imageUrls;
  final String? userId;
  final bool isGiven;
  final DateTime? createdAt;

  /// Asking price in rupees; null means the item is free.
  final int? price;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    this.description = '',
    this.condition = 'New',
    this.address,
    this.images = const [],
    this.imageUrls = const [],
    this.userId,
    this.isGiven = false,
    this.price,
    this.createdAt,
  });

  bool get isForSale => price != null;

  /// First remote image, if any — used where only a single preview image
  /// is needed (grid cards, request tiles).
  String? get imageUrl => imageUrls.isNotEmpty ? imageUrls.first : null;

  Product copyWith({bool? isGiven}) {
    return Product(
      id: id,
      name: name,
      category: category,
      color: color,
      description: description,
      condition: condition,
      address: address,
      images: images,
      imageUrls: imageUrls,
      userId: userId,
      isGiven: isGiven ?? this.isGiven,
      createdAt: createdAt,
      price: price,
    );
  }
}
