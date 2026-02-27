import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_shopppe/core/network/dio_client.dart';
import 'package:flutter_shopppe/features/home/data/models/product_model.dart';

@singleton
class HomeApiService {
  final DioClient _dioClient;

  HomeApiService(this._dioClient);

  Future<ProductsResponse> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        '/products',
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );
      return ProductsResponse.fromJson(response.data);
    } catch (e) {
      print('❌ Error in getProducts: $e');
      rethrow;
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await _dioClient.dio.get('/products/categories');
      return (response.data as List)
          .map((e) => e['slug'].toString())
          .toList();
    } catch (e) {
      print('❌ Error in getCategories: $e');
      rethrow;
    }
  }

  Future<ProductsResponse> getProductsByCategory({
    required String category,
    int limit = 100,
    int skip = 0,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        '/products/category/$category',
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );
      return ProductsResponse.fromJson(response.data);
    } catch (e) {
      print('❌ Error in getProductsByCategory: $e');
      rethrow;
    }
  }
}