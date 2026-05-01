import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:smollan_movie_verse/data/models/shows.dart';
import 'package:smollan_movie_verse/data/services/api_services.dart';
import 'package:smollan_movie_verse/core/utils/helper.dart';
import 'package:provider/provider.dart';
import 'package:smollan_movie_verse/providers/showsprovider.dart';

class ShowDetails extends StatefulWidget {
  final String id;
  final String title;

  const ShowDetails({super.key, required this.id, required this.title});

  @override
  ShowDetailsState createState() => ShowDetailsState();
}

class ShowDetailsState extends State<ShowDetails> {
  Shows? _show;
  Image? _showImage;
  String _firstHalfSummary = "";
  bool _offline = false;

  bool _showFullSummary = false;
  bool _summaryUnder = false;

  void _initShow() {
    ApiService.instance.fetchShow(id: widget.id).then((show) {
      if (show != null) {
        if (mounted) {
          setState(() {
            _show = show;
            if (_show!.summary.length > 201) {
              int index = 200;
              while (index < _show!.summary.length && _show!.summary[index] != " ") {
                index++;
              }
              if (index >= _show!.summary.length) index = 200;
              _firstHalfSummary = _show!.summary.substring(0, index);
            } else {
              _firstHalfSummary = _show!.summary;
              _summaryUnder = true;
            }
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _offline = true;
          });
        }
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _initShow();
  }

  Image? _getImage(String imageUrl) {
    _showImage ??= Image.network(imageUrl);
    return _showImage;
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final height = mediaQuery.size.height;
    final width = mediaQuery.size.width;

    if (_show == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: _offline
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Something went wrong !!', style: TextStyle(color: Colors.white)),
                    const Text('Check your Internet Connection', style: TextStyle(color: Colors.white)),
                    TextButton(
                      onPressed: () {
                        setState(() => _offline = false);
                        _initShow();
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              )
            : const Center(child: CircularProgressIndicator(color: Colors.amber)),
      );
    }

    final show = _show!;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                // Blurred Background
                SizedBox(
                  height: height * 0.45,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _getImage(show.imageUrl)!,
                      BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.3),
                                Colors.black,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Header Content
                Positioned(
                  top: mediaQuery.padding.top + 20,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.black45,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Hero(
                            tag: widget.id,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                height: height * 0.25,
                                width: width * 0.38,
                                child: _getImage(show.imageUrl),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  show.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  show.genres.join(', '),
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                IconButton(
                                  onPressed: () {
                                    final showsProvider = Provider.of<ShowsList>(context, listen: false);

                                    // Find current status from provider to toggle correctly
                                    final currentShowInDb = showsProvider.showsFromDb.firstWhere(
                                      (s) => s.id == show.id,
                                      orElse: () => Shows(
                                          id: show.id,
                                          name: show.name,
                                          imageUrl: show.imageUrl,
                                          rating: show.rating,
                                          summary: show.summary,
                                          status: MovieStatus.none,
                                          genres: show.genres,
                                          seasonNo: show.seasonNo,
                                          episodeNo: show.episodeNo,
                                          runtime: show.runtime,
                                          casts: show.casts),
                                    );

                                    MovieStatus newStatus = currentShowInDb.status == MovieStatus.favorite
                                        ? MovieStatus.none
                                        : MovieStatus.favorite;

                                    showsProvider.updateDatabase(show, newStatus, currentShowInDb.status);
                                  },
                                  icon: Consumer<ShowsList>(
                                    builder: (context, showsProvider, child) {
                                      final isFavorite = showsProvider.showsFromDb.any(
                                        (s) => s.id == show.id && s.status == MovieStatus.favorite,
                                      );
                                      return Icon(
                                        isFavorite ? Icons.favorite : Icons.favorite_border,
                                        color: isFavorite ? Colors.red : Colors.white,
                                        size: 32,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            // Info Row
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _infoColumn(Icons.star_rate_rounded, 'Rating:', show.rating),
                ],
              ),
            ),
            // Overview Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Overview:',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _showFullSummary ? (show.summary) : ("$_firstHalfSummary..."),
                    style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
                  ),
                  if (!_summaryUnder)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setState(() => _showFullSummary = !_showFullSummary),
                        child: Text(
                          _showFullSummary ? "show less" : "show more",
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      ),
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: Colors.white),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
