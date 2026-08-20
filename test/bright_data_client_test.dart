import 'package:flutter_test/flutter_test.dart';
import 'package:scrape_intelligence/features/scrape/data/bright_data_client.dart';

void main() {
  test('scrape without a token fails with a clear message', () async {
    final client = BrightDataClient();
    addTearDown(client.close);

    expect(
      () => client.scrape(
        'https://shopalto.xyz/product/aurora-wireless-headphones',
      ),
      throwsA(
        isA<BrightDataException>().having(
          (error) => error.message,
          'message',
          contains('BRIGHT_DATA_API_TOKEN'),
        ),
      ),
    );
  });
}
