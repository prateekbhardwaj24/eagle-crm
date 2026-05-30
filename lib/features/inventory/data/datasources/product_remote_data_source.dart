import 'package:dio/dio.dart';
import 'package:eagle_crm/features/inventory/domain/entities/product.dart';

abstract class ProductRemoteDataSource {
  Future<List<Product>> getProducts(String tenantId);
  Future<void> sendProductRecommendation(String tenantId, String customerId, List<String> productIds);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final Dio dio;

  ProductRemoteDataSourceImpl(this.dio);

  @override
  Future<List<Product>> getProducts(String tenantId) async {
    final response = await dio.get('/tenants/$tenantId/products');
    return (response.data as List).map((json) => Product(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      imageUrl: json['image_url'],
    )).toList();
  }

  @override
  Future<void> sendProductRecommendation(String tenantId, String customerId, List<String> productIds) async {
    await dio.post('/tenants/$tenantId/product-recommendations', data: {
      'customer_id': customerId,
      'product_ids': productIds,
    });
  }
}
