import 'package:equatable/equatable.dart';

import '../../../domain/entities/catalog_item.dart';
import '../../../domain/entities/product.dart';

enum ScrapeStatus { initial, loadingSnapshot, ready, running, failure }

class ScrapeState extends Equatable {
  const ScrapeState({
    required this.selected,
    required this.status,
    this.product,
    this.live = false,
    this.error,
  });

  factory ScrapeState.initial() => ScrapeState(
        selected: catalog.first,
        status: ScrapeStatus.initial,
      );

  final CatalogItem selected;
  final Product? product;
  final bool live;
  final ScrapeStatus status;
  final String? error;

  bool get isRunning => status == ScrapeStatus.running;

  bool get showsSnapshot =>
      product != null && product!.url == selected.url;

  ScrapeState copyWith({
    CatalogItem? selected,
    Product? product,
    bool? live,
    ScrapeStatus? status,
    String? error,
    bool clearError = false,
  }) {
    return ScrapeState(
      selected: selected ?? this.selected,
      product: product ?? this.product,
      live: live ?? this.live,
      status: status ?? this.status,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [selected, product, live, status, error];
}
