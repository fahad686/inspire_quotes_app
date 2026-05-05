part of 'quotes_bloc.dart';

abstract class QuotesEvent extends Equatable {
  const QuotesEvent();
  @override
  List<Object?> get props => [];
}

class QuotesFetched extends QuotesEvent {}

class QuotesRefreshed extends QuotesEvent {}



