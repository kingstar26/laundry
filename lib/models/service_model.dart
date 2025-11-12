class ServiceModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imagePath;
  final ServiceCategory category;
  final int estimatedHours; // Estimated time to complete

  ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imagePath,
    required this.category,
    required this.estimatedHours,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imagePath': imagePath,
      'category': category.toString().split('.').last,
      'estimatedHours': estimatedHours,
    };
  }

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    final category = ServiceCategory.values.firstWhere(
      (e) => e.toString().split('.').last == json['category'],
      orElse: () => ServiceCategory.clothes,
    );
    
    return ServiceModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      imagePath: json['imagePath'] ?? 'assets/images/services/${category.toString().split('.').last}.jpg',
      category: category,
      estimatedHours: json['estimatedHours'] ?? 24,
    );
  }
}

enum ServiceCategory {
  clothes,
  blankets,
  bedsheets,
  duvets,
  mats,
  curtains,
  towels,
  other,
}


