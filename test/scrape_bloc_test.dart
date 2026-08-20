import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scrape_intelligence/features/scrape/domain/entities/catalog_item.dart';
import 'package:scrape_intelligence/features/scrape/domain/entities/product.dart';
import 'package:scrape_intelligence/features/scrape/domain/repositories/product_repository.dart';
import 'package:scrape_intelligence/features/scrape/presentation/bloc/scrape/scrape_bloc.dart';
import 'package:scrape_intelligence/features/scrape/presentation/bloc/scrape/scrape_event.dart';
import 'package:scrape_intelligence/features/scrape/presentation/bloc/scrape/scrape_state.dart';

class _FakeRepository implements ProductRepository {
  _FakeRepository(this.snapshot);

  final Product snapshot;
  String? scrapedUrl;

  @override
  Future<Product> loadVerifiedSnapshot() async => snapshot;

  @override
  Future<Product> scrape(String url) async {
    scrapedUrl = url;
    return snapshot;
  }

  @override
  void dispose() {}
}

void main() {
  final snapshot = Product.fromJson({
    'product_name': 'Aurora Wireless Headphones',
    'price': {'value': 172.4, 'currency': 'USD', 'symbol': r'$'},
    'description': 'Over-ear wireless headphones',
    'image_url': 'https://example.com/headphones.jpg',
    'rating': 4.1,
    'input': {
      'url': 'https://shopalto.xyz/product/aurora-wireless-headphones',
    },
  });

  blocTest<ScrapeBloc, ScrapeState>(
    'loads the verified snapshot on start',
    build: () => ScrapeBloc(repository: _FakeRepository(snapshot)),
    act: (bloc) => bloc.add(const ScrapeStarted()),
    expect: () => [
      isA<ScrapeState>().having(
        (state) => state.status,
        'status',
        ScrapeStatus.loadingSnapshot,
      ),
      isA<ScrapeState>()
          .having((state) => state.status, 'status', ScrapeStatus.ready)
          .having((state) => state.product?.name, 'name', snapshot.name)
          .having((state) => state.live, 'live', isFalse),
    ],
  );

  blocTest<ScrapeBloc, ScrapeState>(
    'selects another catalog page without changing the snapshot product',
    build: () => ScrapeBloc(repository: _FakeRepository(snapshot)),
    seed: () => ScrapeState(
      selected: catalog.first,
      product: snapshot,
      status: ScrapeStatus.ready,
    ),
    act: (bloc) => bloc.add(TargetSelected(catalog[1])),
    expect: () => [
      isA<ScrapeState>()
          .having((state) => state.selected, 'selected', catalog[1])
          .having((state) => state.product, 'product', snapshot)
          .having((state) => state.showsSnapshot, 'showsSnapshot', isFalse),
    ],
  );
}
