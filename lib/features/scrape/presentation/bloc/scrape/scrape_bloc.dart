import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/product_repository.dart';
import 'scrape_event.dart';
import 'scrape_state.dart';

class ScrapeBloc extends Bloc<ScrapeEvent, ScrapeState> {
  ScrapeBloc({required ProductRepository repository})
      : _repository = repository,
        super(ScrapeState.initial()) {
    on<ScrapeStarted>(_onStarted);
    on<TargetSelected>(_onTargetSelected);
    on<CollectorRunRequested>(_onRunRequested);
  }

  final ProductRepository _repository;

  Future<void> _onStarted(
    ScrapeStarted event,
    Emitter<ScrapeState> emit,
  ) async {
    emit(state.copyWith(status: ScrapeStatus.loadingSnapshot, clearError: true));
    try {
      final product = await _repository.loadVerifiedSnapshot();
      emit(
        state.copyWith(
          product: product,
          live: false,
          status: ScrapeStatus.ready,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ScrapeStatus.failure,
          error: error.toString(),
        ),
      );
    }
  }

  void _onTargetSelected(
    TargetSelected event,
    Emitter<ScrapeState> emit,
  ) {
    if (state.isRunning || event.item == state.selected) return;
    emit(state.copyWith(selected: event.item, clearError: true));
  }

  Future<void> _onRunRequested(
    CollectorRunRequested event,
    Emitter<ScrapeState> emit,
  ) async {
    emit(state.copyWith(status: ScrapeStatus.running, clearError: true));
    try {
      final product = await _repository.scrape(state.selected.url);
      emit(
        state.copyWith(
          product: product,
          live: true,
          status: ScrapeStatus.ready,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ScrapeStatus.failure,
          error: error.toString(),
        ),
      );
    }
  }
}
