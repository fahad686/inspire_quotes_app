import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:inspire_quotes_app/features/quotes/domain/entities/quote.dart';
import 'package:inspire_quotes_app/features/quotes/domain/repositories/quotes_repository.dart';

part 'quotes_event.dart';
part 'quotes_state.dart';

class QuotesBloc extends Bloc<QuotesEvent, QuotesState> {
  final QuotesRepository repository;

  bool _isFetching = false;
  int _page = 1;

  QuotesBloc(this.repository) : super(const QuotesState.initial()) {
    on<QuotesFetched>(_onFetched);
    on<QuotesRefreshed>(_onRefreshed);
  }

  Future<void> _onFetched(QuotesFetched event, Emitter<QuotesState> emit) async {
    if (_isFetching || state.hasReachedEnd) return;
    _isFetching = true;
    try {
      if (state.status == QuotesStatus.initial) {
        emit(state.copyWith(status: QuotesStatus.loading));
      } else {
        emit(state.copyWith(status: QuotesStatus.loadingMore));
      }

      final quotes = await repository.fetchQuotes(page: _page);
      if (quotes.isEmpty) {
        emit(state.copyWith(hasReachedEnd: true, status: QuotesStatus.success));
      } else {
        final all = List<Quote>.from(state.quotes)..addAll(quotes);
        _page += 1;
        emit(state.copyWith(quotes: all, status: QuotesStatus.success));
      }
    } catch (e) {
      emit(state.copyWith(status: QuotesStatus.failure, errorMessage: e.toString()));
    } finally {
      _isFetching = false;
    }
  }

  Future<void> _onRefreshed(QuotesRefreshed event, Emitter<QuotesState> emit) async {
    _page = 1;
    emit(const QuotesState.initial());
    add(QuotesFetched());
  }
}



