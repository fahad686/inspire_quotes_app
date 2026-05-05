import 'package:dio/dio.dart';
import 'package:inspire_quotes_app/core/network/dio_client.dart';

class UnsplashPhoto {
  final String id;
  final String? blurHash;
  final String regularUrl;
  final String authorName;
  final String authorLink;
  final String photoLink;

  UnsplashPhoto({
    required this.id,
    required this.blurHash,
    required this.regularUrl,
    required this.authorName,
    required this.authorLink,
    required this.photoLink,
  });
}

class UnsplashService {
  UnsplashService._internal();
  static final UnsplashService _instance = UnsplashService._internal();
  factory UnsplashService() => _instance;

  // Use shared Dio client
  final Dio _dio = DioClient.instance.dio;

  // Provide your key via --dart-define=UNSPLASH_ACCESS_KEY=LPQ9cGmbfcbcKPa1WWy3qORQPc1xEZzw-Y_-2WAWd-4
  // static const String _accessKey = String.fromEnvironment('LPQ9cGmbfcbcKPa1WWy3qORQPc1xEZzw-Y_-2WAWd-4 ');
  static const String _accessKey = "LPQ9cGmbfcbcKPa1WWy3qORQPc1xEZzw-Y_-2WAWd-4";

  Future<List<UnsplashPhoto>> fetchRandomNaturePhotos({int count = 20}) async {
    if (_accessKey.isEmpty) {
      throw Exception('UNSPLASH_ACCESS_KEY not set. Pass via --dart-define or add to your run config.');
    }
    // count max 30 per request by Unsplash API
    final capped = count.clamp(1, 30);
    final res = await _dio.get(
      'https://api.unsplash.com/photos/random',
      queryParameters: {
        'query': 'nature',
        'orientation': 'landscape',
        'count': capped,
        'content_filter': 'high',
        'client_id': _accessKey,
      },
    );

    final data = res.data as List<dynamic>;
    return data.map((json) {
      final user = json['user'] as Map<String, dynamic>;
      final links = json['links'] as Map<String, dynamic>;
      final urls = json['urls'] as Map<String, dynamic>;
      final userLinks = user['links'] as Map<String, dynamic>;
      final authorName = user['name'] as String? ?? 'Photographer';
      // Add utm to comply with guidelines
      final authorLink = '${userLinks['html'] as String? ?? links['html'] as String? ?? ''}?utm_source=inspire_quotes_app&utm_medium=referral';
      final photoLink = '${links['html'] as String? ?? ''}?utm_source=inspire_quotes_app&utm_medium=referral';
      return UnsplashPhoto(
        id: json['id'] as String,
        blurHash: json['blur_hash'] as String?,
        regularUrl: urls['regular'] as String,
        authorName: authorName,
        authorLink: authorLink,
        photoLink: photoLink,
      );
    }).toList();
  }
}
