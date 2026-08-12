class Product {
  final int? id;
  final String barcode;
  final String sku;
  final String? productName;
  final String sessionName;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Product({
    this.id,
    required this.barcode,
    required this.sku,
    this.productName,
    required this.sessionName,
    required this.createdAt,
    required this.updatedAt,
  });

  Product copyWith({
    int? id,
    String? barcode,
    String? sku,
    String? productName,
    String? sessionName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      barcode: barcode ?? this.barcode,
      sku: sku ?? this.sku,
      productName: productName ?? this.productName,
      sessionName: sessionName ?? this.sessionName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'barcode': barcode,
      'sku': sku,
      'product_name': productName,
      'session_name': sessionName,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map['id'] as int?,
      barcode: map['barcode'] as String,
      sku: map['sku'] as String,
      productName: map['product_name'] as String?,
      sessionName: map['session_name'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
