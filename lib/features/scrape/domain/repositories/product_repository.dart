import '../entities/product.dart';

abstract class ProductRepository {
  Future<Product> loadVerifiedSnapshot();

  Future<Product> scrape(String url);

  void dispose();
}
