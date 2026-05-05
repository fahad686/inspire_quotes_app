part of 'quotes_bloc.dart';

enum QuotesStatus { initial, loading, loadingMore, success, failure }

class QuotesState extends Equatable {
  final QuotesStatus status;
  final List<Quote> quotes;
  final bool hasReachedEnd;
  final String? errorMessage;

  const QuotesState({
    required this.status,
    required this.quotes,
    required this.hasReachedEnd,
    this.errorMessage,
  });

  const QuotesState.initial()
      : status = QuotesStatus.initial,
        quotes = const [],
        hasReachedEnd = false,
        errorMessage = null;

  QuotesState copyWith({
    QuotesStatus? status,
    List<Quote>? quotes,
    bool? hasReachedEnd,
    String? errorMessage,
  }) {
    return QuotesState(
      status: status ?? this.status,
      quotes: quotes ?? this.quotes,
      hasReachedEnd: hasReachedEnd ?? this.hasReachedEnd,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, quotes, hasReachedEnd, errorMessage];
}



