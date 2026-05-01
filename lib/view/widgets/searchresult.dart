import 'package:flutter/material.dart';
import 'package:smollan_movie_verse/data/models/shows.dart';
import 'package:smollan_movie_verse/data/services/api_services.dart';
import 'package:smollan_movie_verse/view/screens/showdetail_screen.dart';

class SearchResultScreen extends StatefulWidget {
  final String searchedShow;

  const SearchResultScreen(this.searchedShow, {super.key});

  @override
  SearchResultScreenState createState() => SearchResultScreenState();
}

class SearchResultScreenState extends State<SearchResultScreen> {
  List<Shows> _searchResultList = [];
  bool _isLoading = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initSearchResult();
  }

  @override
  void didUpdateWidget(SearchResultScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchedShow != widget.searchedShow) {
      _initSearchResult();
    }
  }

  Future<void> _initSearchResult() async {
    if (widget.searchedShow.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      List<Shows> list = await ApiService.instance.searchShows(
        showsName: widget.searchedShow,
      );
      if (mounted) {
        setState(() {
          _searchResultList = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.amber));
    }

    if (_hasError) {
      return const Center(
        child: Text(
          "Something went wrong while searching.",
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    if (_searchResultList.isEmpty && widget.searchedShow.isNotEmpty) {
      return const Center(
        child: Text(
          "No shows found for this search.",
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    return Container(
      color: Colors.black,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _searchResultList.length,
        itemBuilder: (context, index) {
          var show = _searchResultList[index];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ShowDetails(id: show.id, title: show.name),
                ),
              );
            },
            leading: Hero(
              tag: show.id,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  show.imageUrl,
                  width: 60,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 60,
                    height: 90,
                    color: Colors.grey[900],
                    child: const Icon(Icons.movie, color: Colors.white24),
                  ),
                ),
              ),
            ),
            title: Text(
              show.name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: Text(
              show.genres.join(", "),
              style: TextStyle(color: Colors.grey[400], fontSize: 13),
            ),
            trailing: const Icon(Icons.chevron_right, color: Colors.white24),
          );
        },
      ),
    );
  }
}
