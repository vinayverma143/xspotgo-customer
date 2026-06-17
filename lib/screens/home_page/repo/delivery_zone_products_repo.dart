import 'package:hyper_local/config/api_base_helper.dart';
import 'package:hyper_local/config/api_routes.dart';
import 'package:hyper_local/config/helper.dart';
import 'package:hyper_local/services/location/location_service.dart';

class DeliveryZoneProductsRepository {
  Future<Map<String, dynamic>> fetchDeliveryZoneProducts({
    required int perPage,
    required int page,
    String categorySlug = '',
  }) async {
    try {
      final locationService = LocationService.getStoredLocation();
      final latitude = locationService!.latitude;
      final longitude = locationService.longitude;

      final categoryQuery = categorySlug.isNotEmpty
          ? '&categories=$categorySlug&include_child_categories=1'
          : '';

      final apiUrl =
          '${ApiRoutes.categoryProductApi}?latitude=$latitude&longitude=$longitude&page=$page&per_page=$perPage$categoryQuery';

      final response = await AppHelpers.apiBaseHelper.getAPICall(apiUrl, {});
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }
      if (data is Map) {
        return Map<String, dynamic>.from(data);
      }
      throw ApiException('Unexpected response type for delivery-zone products');
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}
