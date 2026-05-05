import 'package:inspire_quotes_app/features/quotes/data/datasources/quotes_remote_data_source.dart';
import 'package:inspire_quotes_app/features/quotes/domain/entities/quote.dart';
import 'package:inspire_quotes_app/features/quotes/domain/repositories/quotes_repository.dart';

class QuotesRepositoryImpl implements QuotesRepository {
  final QuotesRemoteDataSource remoteDataSource;
  QuotesRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Quote>> fetchQuotes({int page = 1}) async {
    final models = await remoteDataSource.getQuotes(page: page);
    return models.map((m) => Quote(text: m.text, author: m.author)).toList();
  }
}



