import 'dart:developer' as dev;
import 'package:smollan_movie_verse/core/utils/helper.dart';

class Shows {
  final String id;
  final String name;
  final String language;
  final List<String> genres;
  final DateTime? premieredOn;
  final String summary;
  final String rating;
  final String imageUrl;
  final String runtime;
  final String seasonNo;
  final String episodeNo;
  final List<String> casts;
  MovieStatus status = MovieStatus.none;

  Shows({
    required this.id,
    required this.name,
    this.imageUrl = '',
    this.genres = const [],
    this.language = '',
    this.premieredOn,
    this.summary = '',
    this.rating = '-',
    this.runtime = 'N/A',
    this.seasonNo = 'N/A',
    this.episodeNo = 'N/A',
    this.casts = const [],
    this.status = MovieStatus.none,
  });

  factory Shows.fromMap(Map<String, dynamic> show) {
   
    var showId = show['id'].toString();
    var showName = show['name'];
    var showLanguage = show['language'];
    String? showImageUrl;
    var showGenres = show['genres'];
    var showPremiered = show['premiered'];
    var showSummary = show['summary'];
    var showRating = show['rating']['average'];
    var showRuntime = show['runtime'];
    dynamic showCasts;
    dynamic showEpisodeNo;
    dynamic showSeasonNo;

    
    if (show['_embedded'] != null) {
      showEpisodeNo = show['_embedded']['episodes'];
    }
    if (show['_embedded'] != null) {
      showCasts = show['_embedded']['cast'];
    }
    if (show['_embedded'] != null) {
      if (show['_embedded']['episodes'].length > 0) {
        showSeasonNo =
            show['_embedded']['episodes'][show['_embedded']['episodes'].length -
                1]['season'];
      }
    }
    if (show['image'] != null) {
      showImageUrl = show['image']['medium'];
    }
   
    var placeHolderUrl =
        "https://static.tvmaze.com/images/no-img/no-img-portrait-text.png";
    return Shows(
      id: showId,
      name: showName,
      language: showLanguage,
      genres: showGenres == null ? [] : showGenres.cast<String>(),
      premieredOn: showPremiered != null
          ? convertStringToDate(showPremiered)
          : null,
      imageUrl: showImageUrl ?? placeHolderUrl,
      rating: showRating?.toString() ?? '-',
      summary: showSummary == null
          ? 'Not Available'
          : removeHTMLTag(showSummary),
      runtime: showRuntime?.toString() ?? 'N/A',
      episodeNo: showEpisodeNo?.length.toString() ?? 'N/A',
      seasonNo: showSeasonNo?.toString() ?? 'N/A',
      casts: showCasts != null ? getListOfImageUrl(showCasts) : [],
    );
  }

  void displayShowData() {
    dev.log("Shows name : $name");
    dev.log("Shows imageUrl : $imageUrl");
    dev.log("Shows language : $language");
    dev.log("Shows rating : $rating");
    dev.log("Shows premieredOn : ${premieredOn.toString()}");
    dev.log("Shows summary : $summary");
    dev.log("Shows runtime : $runtime");
    dev.log("Shows season : $seasonNo");
    dev.log("Shows episode : $episodeNo");
  
  }

  factory Shows.fromDatabaseMap(Map<dynamic, dynamic> map) {
    return Shows(
      id: map['id'].toString(),
      name: map['name'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      rating: map['rating'] ?? '-',
      genres: map['genres'] != null ? List<String>.from(map['genres']) : [],
      summary: map['summary'] ?? '',
      runtime: map['runtime'] ?? 'N/A',
      seasonNo: map['seasonNo'] ?? 'N/A',
      episodeNo: map['episodeNo'] ?? 'N/A',
      casts: map['casts'] != null ? List<String>.from(map['casts']) : [],
      status: MovieStatus.values[map['status'] ?? 0],
      premieredOn: map['premieredOn'] != null ? DateTime.parse(map['premieredOn']) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'imageUrl': imageUrl,
      'rating': rating,
      'genres': genres,
      'summary': summary,
      'runtime': runtime,
      'seasonNo': seasonNo,
      'episodeNo': episodeNo,
      'casts': casts,
      'status': status.index,
      'premieredOn': premieredOn?.toIso8601String(),
    };
  }
}
