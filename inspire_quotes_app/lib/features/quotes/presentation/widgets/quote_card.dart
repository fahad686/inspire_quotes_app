import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:gal/gal.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:inspire_quotes_app/features/quotes/domain/entities/quote.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
  import 'package:shimmer/shimmer.dart';
  import 'package:url_launcher/url_launcher.dart';
  // import 'package:image_gallery_saver/image_gallery_saver.dart';



  class QuoteCard extends StatefulWidget {
  final Quote quote;
  final VoidCallback? onDownload;
  final VoidCallback? onShare;
  final int variant;
  final String? backgroundImageUrl;
  final String? backgroundBlurHash;
  final String? photographerName;
  final String? photographerLink;
  final String? photoLink;

  const QuoteCard({
    super.key,
    required this.quote,
    this.onDownload,
    this.onShare,
    this.variant = 0,
    this.backgroundImageUrl,
    this.backgroundBlurHash,
    this.photographerName,
    this.photographerLink,
    this.photoLink,
  });

  @override
  State<QuoteCard> createState() => _QuoteCardState();
}

class _QuoteCardState extends State<QuoteCard> {
  final GlobalKey _captureKey = GlobalKey();
  bool _busy = false;

  Future<Uint8List?> _capturePng() async {
    try {
      final renderObject = _captureKey.currentContext?.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) {
        return null;
      }
      final boundary = renderObject as RenderRepaintBoundary;
      // Ensure the boundary has painted before capturing
      if (boundary.debugNeedsPaint) {
        await Future.delayed(const Duration(milliseconds: 20));
        await WidgetsBinding.instance.endOfFrame;
      }
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      // ignore: avoid_print
      print('[QuoteCard] capture error: $e');
      return null;
    }
  }

  Future<void> _saveToGallery(Uint8List bytes) async {
    // Request photos/media permission where applicable.
    var status = await Permission.photos.request();
    if (status.isDenied || status.isPermanentlyDenied) {
      // On some Android versions, storage permission may be needed as a fallback.
      await Permission.storage.request();
    }

    // Save bytes to gallery using Gal (avoids http dependency conflicts).
    const album = 'InspireQuotes';
    await Gal.putImageBytes(bytes, album: album);
  }

  Future<File> _writeTempFile(Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/quote_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes);
    return file;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradients = <List<Color>>[
      [theme.colorScheme.primary.withOpacity(0.85), theme.colorScheme.secondary.withOpacity(0.85)],
      [Colors.pinkAccent.withOpacity(0.85), Colors.amber.withOpacity(0.85)],
      [Colors.teal.withOpacity(0.85), Colors.indigo.withOpacity(0.85)],
    ];
    final gradient = gradients[widget.variant % gradients.length];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: RepaintBoundary(
        key: _captureKey,
        child: Card(
          elevation: 8,
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          child: Stack(
              children: [
                // Background image (Unsplash) or fallback blurhash
                Positioned.fill(
                  child: widget.backgroundImageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: widget.backgroundImageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) {
                            // Shimmer placeholder while loading
                            return Shimmer.fromColors(
                              baseColor: Colors.grey.shade800,
                              highlightColor: Colors.grey.shade600,
                              child: Container(color: Colors.black26),
                            );
                          },
                          errorWidget: (context, url, error) => Container(color: Colors.black26),
                        )
                      : const BlurHash(hash: 'LEHV6nWB2yk8pyo0adR*.7kCMdnj'),
                ),
                // Subtle overlay for readability
                Positioned.fill(
                  child: Container(color: Colors.black.withOpacity(0.12)),
                ),
                // Busy overlay
                if (_busy)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black26,
                      alignment: Alignment.center,
                      child: const SizedBox(
                        height: 36,
                        width: 36,
                        child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '“${widget.quote.text}”',
                        style: GoogleFonts.playfairDisplay(
                          textStyle: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 22,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '— ${widget.quote.author}',
                        style: GoogleFonts.lato(
                          textStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () async {
                              widget.onDownload?.call();
                              setState(() => _busy = true);
                              try {
                                final bytes = await _capturePng();
                                if (bytes == null) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Could not capture image. Please try again.')),
                                    );
                                  }
                                  return;
                                }
                                await _saveToGallery(bytes);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Saved to gallery')),
                                  );
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Save failed: $e')),
                                  );
                                }
                              } finally {
                                if (mounted) setState(() => _busy = false);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: theme.colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.download_rounded),
                            label: const Text('Download'),
                          ),
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () async {
                              widget.onShare?.call();
                              setState(() => _busy = true);
                              try {
                                final bytes = await _capturePng();
                                if (bytes == null) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Could not capture image. Please try again.')),
                                    );
                                  }
                                  return;
                                }
                                final file = await _writeTempFile(bytes);
                                await Share.shareXFiles([XFile(file.path)], text: 'InspireQuotes');
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Share failed: $e')),
                                  );
                                }
                              } finally {
                                if (mounted) setState(() => _busy = false);
                              }
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white70),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.share_rounded),
                            label: const Text('Share'),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                // Attribution (required by Unsplash)
                if ((widget.photographerName ?? '').isNotEmpty)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: InkWell(
                            onTap: () async {
                              final link = widget.photoLink ?? widget.photographerLink;
                              if (link != null) {
                                final uri = Uri.parse(link);
                                if (await canLaunchUrl(uri)) {
                                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                                }
                              }
                            },
                            child: Text(
                              'Photo by ${widget.photographerName} on Unsplash',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Colors.white70),
                              textAlign: TextAlign.right,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),

    );
  }
}
