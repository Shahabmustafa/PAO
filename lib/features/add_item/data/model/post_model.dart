class PostModel {
  const PostModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.createdAt,
    this.description,
    this.category,
    this.address,
    this.condition = 'New',
    this.imageUrls = const [],
    this.isGiven = false,
    this.price,
  });

  final String id;
  final String userId;
  final String title;
  final String? description;
  final String? category;
  final String? address;
  final String condition;
  final List<String> imageUrls;
  final bool isGiven;

  /// Asking price in rupees; null means the item is free.
  final int? price;
  final DateTime createdAt;

  factory PostModel.fromJson(Map<String, dynamic> json) {
    return PostModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String?,
      address: json['address'] as String?,
      condition: json['condition'] as String? ?? 'New',
      imageUrls: (json['image_urls'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      isGiven: json['is_given'] as bool? ?? false,
      price: (json['price'] as num?)?.toInt(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'description': description,
    'category': category,
    'address': address,
    'condition': condition,
    'image_urls': imageUrls,
    'is_given': isGiven,
    'price': price,
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}
