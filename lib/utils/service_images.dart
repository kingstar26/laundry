import '../models/service_model.dart';

class ServiceImages {
  static const String _basePath = 'assets/images/services';

  static String getImageForCategory(ServiceCategory category) {
    switch (category) {
      case ServiceCategory.clothes:
        return '$_basePath/clothes.jpg';
      case ServiceCategory.blankets:
        return '$_basePath/blankets.jpg';
      case ServiceCategory.bedsheets:
        return '$_basePath/bedsheets.jpg';
      case ServiceCategory.duvets:
        return '$_basePath/duvets.jpg';
      case ServiceCategory.mats:
        return '$_basePath/mats.jpg';
      case ServiceCategory.curtains:
        return '$_basePath/curtains.jpg';
      case ServiceCategory.towels:
        return '$_basePath/towels.jpg';
      case ServiceCategory.other:
        return '$_basePath/other.jpg';
    }
  }
}