import 'package:inspire_quotes_app/features/quotes/domain/entities/quote.dart';

abstract class QuotesRepository {
  Future<List<Quote>> fetchQuotes({int page = 1});
}



