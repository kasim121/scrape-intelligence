import 'package:flutter_test/flutter_test.dart';
import 'package:scrape_intelligence/features/scrape/domain/entities/product.dart';

void main() {
  test('two-field run is not healed', () {
    final product = Product.fromJson({
      'product_name': 'Aurora Wireless Headphones',
      'price': {'value': 172.4, 'currency': 'USD'},
    });

    expect(product.name, 'Aurora Wireless Headphones');
    expect(product.priceLabel, '172.40 USD');
    expect(product.isHealed, isFalse);
  });

  test('five-field run after heal is complete', () {
    final product = Product.fromJson({
      'product_name': 'Aurora Wireless Headphones',
      'price': {'value': 172.4, 'currency': 'USD', 'symbol': r'$'},
      'description': 'Over-ear wireless headphones',
      'image_url': 'https://example.com/headphones.jpg',
      'rating': 4.1,
      'input': {
        'url': 'https://shopalto.xyz/product/aurora-wireless-headphones',
      },
    });

    expect(product.isHealed, isTrue);
    expect(product.priceLabel, r'$172.40 USD');
    expect(product.displayPrice, r'$172.40');
    expect(product.rating, 4.1);
    expect(
      product.url,
      'https://shopalto.xyz/product/aurora-wireless-headphones',
    );
  });
}
