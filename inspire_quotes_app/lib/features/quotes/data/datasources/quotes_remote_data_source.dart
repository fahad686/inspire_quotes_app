import 'package:dio/dio.dart';
import 'package:inspire_quotes_app/features/quotes/data/models/quote_model.dart';

abstract class QuotesRemoteDataSource {
  Future<List<QuoteModel>> getQuotes({int page = 1});
}

class QuotesRemoteDataSourceImpl implements QuotesRemoteDataSource {
  final Dio dioClient;
  QuotesRemoteDataSourceImpl(this.dioClient);

  @override
  Future<List<QuoteModel>> getQuotes({int page = 1}) async {
    // zenquotes returns 50 quotes per call; emulate paging by page param ignored
    final response = await dioClient.get('https://zenquotes.io/api/quotes');
    if (response.statusCode == 200 && response.data is List) {
      final List data = response.data as List;
      return data
          .map((e) => QuoteModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    throw Exception('Failed to load quotes');
  }
}



