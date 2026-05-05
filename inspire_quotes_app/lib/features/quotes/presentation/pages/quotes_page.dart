import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:inspire_quotes_app/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:inspire_quotes_app/features/quotes/data/datasources/quotes_remote_data_source.dart';
import 'package:inspire_quotes_app/features/quotes/data/repositories/quotes_repository_impl.dart';
import 'package:inspire_quotes_app/features/quotes/presentation/bloc/quotes_bloc.dart';
import 'package:inspire_quotes_app/features/quotes/presentation/widgets/quote_card.dart';
import 'package:inspire_quotes_app/core/unsplash/unsplash_service.dart';

import '../../../../core/network/dio_client.dart';

class QuotesPage extends StatefulWidget {
  const QuotesPage({super.key});

  @override
  State<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends State<QuotesPage> {
  final ScrollController _scrollController = ScrollController();

  // --- Ads (optional) ---
  // BannerAd? _bannerAd;
  // InterstitialAd? _interstitialAd;

  int _downloadCount = 0;

  /// Unsplash background photos
  final UnsplashService _unsplash = UnsplashService();
  List<UnsplashPhoto> _photos = [];
  bool _photosErrorShown = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);

    /// Load Unsplash photos for background
    _loadUnsplashPhotos();

    // --- Ads ---
    // _loadBanner();
    // _loadInterstitial();
  }

  /// Fetch random nature photos from Unsplash
  Future<void> _loadUnsplashPhotos() async {
    try {
      // Debug: indicate fetch started
      // ignore: avoid_print
      print('[Unsplash] Fetching random nature photos...');

      final photos = await _unsplash.fetchRandomNaturePhotos(count: 30);

      // Debug: log result summary
      if (photos.isNotEmpty) {
        // ignore: avoid_print
        print('[Unsplash] Received ${photos.length} photos. First regularUrl: ${photos.first.regularUrl}');
      } else {
        // ignore: avoid_print
        print('[Unsplash] Received 0 photos');
      }
      if (mounted) {
        setState(() {
          _photos = photos;
        });
      }
    } catch (e) {
      // Debug: log error
      // ignore: avoid_print
      print('[Unsplash] Error fetching photos: $e');
      if (!_photosErrorShown && mounted) {
        setState(() {
          _photosErrorShown = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unsplash backgrounds unavailable. Set UNSPLASH_ACCESS_KEY.'),
          ),
        );
      }
    }
  }

  /// Trigger Bloc event when user scrolls near the bottom
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final threshold = _scrollController.position.maxScrollExtent - 300;
    if (_scrollController.position.pixels >= threshold) {
      context.read<QuotesBloc>().add(QuotesFetched());
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    // --- Dispose ads ---
    // _bannerAd?.dispose();
    // _interstitialAd?.dispose();

    super.dispose();
  }

  // -------------------------------------------------------------------------
  // --- Google Ads Section (commented out, enable if needed later) ---
  // -------------------------------------------------------------------------

  /*
  /// Load a banner ad
  void _loadBanner() {
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/6300978111'
          : 'ca-app-pub-3940256099942544/2934735716',
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() {}),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    );
    ad.load();
    _bannerAd = ad;
  }

  /// Load an interstitial ad
  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: Platform.isAndroid
          ? 'ca-app-pub-3940256099942544/1033173712'
          : 'ca-app-pub-3940256099942544/4411468910',
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  /// Show interstitial ad after every 3 downloads
  void _maybeShowInterstitial() {
    _downloadCount++;
    if (_downloadCount % 3 == 0 && _interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadInterstitial();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _loadInterstitial();
        },
      );
      _interstitialAd!.show();
      _interstitialAd = null;
    }
  }
  */

  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => QuotesBloc(
        QuotesRepositoryImpl(
          QuotesRemoteDataSourceImpl(DioClient.instance.dio),
        ),
      )..add(QuotesFetched()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('InspireQuotes'),
          actions: [
            IconButton(
              onPressed: () => context.push('/profile'),
              icon: const Icon(Icons.person_outline),
              tooltip: 'Profile',
            ),
          ],
        ),
        body: BlocListener<QuotesBloc, QuotesState>(
          listener: (context, state) {
            if (state.status == QuotesStatus.failure && state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
          child: BlocBuilder<QuotesBloc, QuotesState>(
            builder: (context, state) {
              // --- Loading state ---
              if (state.status == QuotesStatus.loading || state.status == QuotesStatus.initial) {
                return ListView.builder(
                  controller: _scrollController,
                  itemCount: 6,
                  itemBuilder: (context, index) => const _ShimmerQuotePlaceholder(),
                );
              }

              // --- Failure state ---
              if (state.status == QuotesStatus.failure) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Failed to load quotes'),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => context.read<QuotesBloc>().add(QuotesRefreshed()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              // --- Success state ---
              return RefreshIndicator(
                onRefresh: () async => context.read<QuotesBloc>().add(QuotesRefreshed()),
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: state.quotes.length + 2,
                  itemBuilder: (context, index) {
                    if (index == state.quotes.length + 1) {
                      // Extra space for banner ad
                      return const SizedBox(height: 40);
                      // return SizedBox(
                      //   height: _bannerAd == null ? 0 : _bannerAd!.size.height.toDouble(),
                      // );
                    }

                    if (index >= state.quotes.length) {
                      return state.hasReachedEnd
                          ? const SizedBox(height: 80)
                          : const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final q = state.quotes[index];
                    final photo = _photos.isNotEmpty ? _photos[index % _photos.length] : null;

                    return QuoteCard(
                      quote: q,
                      variant: index,
                      backgroundImageUrl: photo?.regularUrl,
                      backgroundBlurHash: photo?.blurHash,
                      // authorName: photo?.authorName,
                      // authorLink: photo?.authorLink,
                      photoLink: photo?.photoLink,
                      onDownload: () {
                        // Optional: _maybeShowInterstitial(); // when ads are active
                      },
                      onShare: () {
                        // No sign-in requirement in debug mode
                      },
                    );
                  },
                ),
              );
            },
          ),
        // Uncomment if using banner ads:
        /*
        bottomNavigationBar: _bannerAd == null
            ? null
            : SizedBox(
                height: _bannerAd!.size.height.toDouble(),
                child: AdWidget(ad: _bannerAd!),
              ),
        */
      ),
    ));
  }
}

// -----------------------------------------------------------------------------
// --- Loading Placeholder Widgets ---
// -----------------------------------------------------------------------------
class _ShimmerQuotePlaceholder extends StatelessWidget {
  const _ShimmerQuotePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const _AnimatedShimmer(),
      ),
    );
  }
}

class _AnimatedShimmer extends StatefulWidget {
  const _AnimatedShimmer();

  @override
  State<_AnimatedShimmer> createState() => _AnimatedShimmerState();
}

class _AnimatedShimmerState extends State<_AnimatedShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (rect) {
            return LinearGradient(
              colors: [
                Colors.white.withOpacity(0.1),
                Colors.white.withOpacity(0.3),
                Colors.white.withOpacity(0.1),
              ],
              stops: const [0.1, 0.3, 0.4],
              begin: Alignment(-1.0 - 2 * _controller.value, 0),
              end: const Alignment(1.0, 0),
            ).createShader(rect);
          },
          blendMode: BlendMode.srcATop,
          child: Container(color: Colors.white),
        );
      },
    );
  }
}
