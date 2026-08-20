import 'dart:convert';

import '../domain/entities/product.dart';
import '../domain/repositories/product_repository.dart';
import 'bright_data_client.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required BrightDataClient client,
    required Future<String> Function() loadSnapshotJson,
  })  : _client = client,
        _loadSnapshotJson = loadSnapshotJson;

  final BrightDataClient _client;
  final Future<String> Function() _loadSnapshotJson;

  @override
  Future<Product> loadVerifiedSnapshot() async {
    final raw = await _loadSnapshotJson();
    final decoded = jsonDecode(raw) as List<dynamic>;
    if (decoded.isEmpty || decoded.first is! Map) {
      throw BrightDataException('Verified snapshot is empty.');
    }
    return Product.fromJson(Map<String, dynamic>.from(decoded.first as Map));
  }

  @override
  Future<Product> scrape(String url) => _client.scrape(url);

  @override
  void dispose() => _client.close();
}
