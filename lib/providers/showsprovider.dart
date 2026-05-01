import 'package:flutter/foundation.dart';
import 'package:smollan_movie_verse/data/models/shows.dart';
import 'package:smollan_movie_verse/data/services/api_services.dart';
import 'package:smollan_movie_verse/data/locals/db_helper.dart';
import 'package:smollan_movie_verse/core/utils/helper.dart';

enum ApiStatus { initial, loading, loaded, error }

class ShowsList with ChangeNotifier {
  List<Shows> _showsList = [];
  List<Shows> _apiShows = [];
  MovieCategory _selectedCategory = MovieCategory.trending;
  ApiStatus _apiStatus = ApiStatus.initial;
  
  DatabaseHelper databaseHelper = DatabaseHelper();
  final ApiService _apiService = ApiService.instance;

  List<Shows> get showsFromDb => [..._showsList];
  
  List<Shows> get apiShows {
    List<Shows> shows = [..._apiShows];
    switch (_selectedCategory) {
      case MovieCategory.trending:
       
        shows.sort((a, b) {
          double rA = double.tryParse(a.rating) ?? 0.0;
          double rB = double.tryParse(b.rating) ?? 0.0;
          return rB.compareTo(rA);
        });
        break;
      case MovieCategory.popular:
       
        break;
      case MovieCategory.upcoming:
       
        shows.sort((a, b) {
          DateTime dA = a.premieredOn ?? DateTime(1900);
          DateTime dB = b.premieredOn ?? DateTime(1900);
          return dB.compareTo(dA);
        });
        break;
    }
    return shows;
  }

  int _currentPage = 0;
  bool _isFetchingMore = false;
  bool _hasMore = true;

  ApiStatus get apiStatus => _apiStatus;
  MovieCategory get selectedCategory => _selectedCategory;
  bool get isFetchingMore => _isFetchingMore;
  bool get hasMore => _hasMore;

  void setCategory(MovieCategory category) {
    _selectedCategory = category;
    _currentPage = 0;
    _hasMore = true;
    fetchAllMovies();
  }

  ShowsList() {
    _initDb();
    fetchAllMovies();
  }

  _initDb() async {
    _showsList = await databaseHelper.getShowList();
    notifyListeners();
  }

  Future<void> fetchAllMovies({bool isRefresh = true}) async {
    if (isRefresh) {
      _apiStatus = ApiStatus.loading;
      _currentPage = 0;
      _hasMore = true;
      _apiShows = [];
    } else {
      if (_isFetchingMore || !_hasMore) return;
      _isFetchingMore = true;
    }
    
    notifyListeners();
    
    try {
      List<Shows> newShows = await _apiService.fetchAllShows(page: _currentPage);
      if (newShows.isEmpty) {
        _hasMore = false;
      } else {
        _apiShows.addAll(newShows);
        _currentPage++;
      }
      _apiStatus = ApiStatus.loaded;
    } catch (e) {
      _apiStatus = ApiStatus.error;
    }
    
    _isFetchingMore = false;
    notifyListeners();
  }

 
  Future<void> removeFromDatabase(String showId) async {
    _showsList.removeWhere((currShow) => currShow.id == showId);
    await databaseHelper.deleteShow(showId);
    notifyListeners();
  }

  Future<void> updateDatabase(Shows show, MovieStatus status, MovieStatus prevStatus) async {
    if (status == MovieStatus.none) {
      _showsList.removeWhere((currShow) => currShow.id == show.id);
      await databaseHelper.deleteShow(show.id);
    } else {
      show.status = status;
      if (prevStatus == MovieStatus.none) {
        _showsList.add(show);
        await databaseHelper.insertShow(show);
      } else {
        _showsList.firstWhere((sh) => sh.id == show.id).status = show.status;
        await databaseHelper.updateShow(show);
      }
    }
    notifyListeners();
  }
}
