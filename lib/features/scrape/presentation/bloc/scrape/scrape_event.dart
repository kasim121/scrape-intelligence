import 'package:equatable/equatable.dart';

import '../../../domain/entities/catalog_item.dart';

sealed class ScrapeEvent extends Equatable {
  const ScrapeEvent();

  @override
  List<Object?> get props => [];
}

final class ScrapeStarted extends ScrapeEvent {
  const ScrapeStarted();
}

final class TargetSelected extends ScrapeEvent {
  const TargetSelected(this.item);

  final CatalogItem item;

  @override
  List<Object?> get props => [item];
}

final class CollectorRunRequested extends ScrapeEvent {
  const CollectorRunRequested();
}
