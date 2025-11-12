import '../models/service_model.dart';

class ServiceService {
  // Mock service data - In real app, this would come from Firebase/Database
  final List<ServiceModel> _services = [
    ServiceModel(
      id: '1',
      name: 'Regular Clothes',
      description: 'Washing and ironing of regular clothing items',
      price: 150.0,
      imagePath: 'assets/images/services/clothes.jpg',
      category: ServiceCategory.clothes,
      estimatedHours: 24,
    ),
    ServiceModel(
      id: '2',
      name: 'Blankets',
      description: 'Deep cleaning of blankets',
      price: 500.0,
      imagePath: 'assets/images/services/blankets.jpg',
      category: ServiceCategory.blankets,
      estimatedHours: 48,
    ),
    ServiceModel(
      id: '3',
      name: 'Bedsheets',
      description: 'Washing and ironing of bedsheets',
      price: 300.0,
      imagePath: 'assets/images/services/bedsheets.jpg',
      category: ServiceCategory.bedsheets,
      estimatedHours: 24,
    ),
    ServiceModel(
      id: '4',
      name: 'Duvets',
      description: 'Professional cleaning of duvets',
      price: 800.0,
      imagePath: 'assets/images/services/duvets.jpg',
      category: ServiceCategory.duvets,
      estimatedHours: 72,
    ),
    ServiceModel(
      id: '5',
      name: 'Mats & Rugs',
      description: 'Deep cleaning of mats and rugs',
      price: 600.0,
      imagePath: 'assets/images/services/mats.jpg',
      category: ServiceCategory.mats,
      estimatedHours: 48,
    ),
    ServiceModel(
      id: '6',
      name: 'Curtains',
      description: 'Professional cleaning of curtains',
      price: 700.0,
      imagePath: 'assets/images/services/curtains.jpg',
      category: ServiceCategory.curtains,
      estimatedHours: 72,
    ),
    ServiceModel(
      id: '7',
      name: 'Towels',
      description: 'Washing and sanitizing of towels',
      price: 200.0,
      imagePath: 'assets/images/services/towels.jpg',
      category: ServiceCategory.towels,
      estimatedHours: 24,
    ),
  ];

  Future<List<ServiceModel>> getAllServices() async {
    return _services;
  }

  Future<ServiceModel?> getServiceById(String id) async {
    try {
      return _services.firstWhere((service) => service.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<ServiceModel>> getServicesByCategory(ServiceCategory category) async {
    return _services.where((service) => service.category == category).toList();
  }
}


