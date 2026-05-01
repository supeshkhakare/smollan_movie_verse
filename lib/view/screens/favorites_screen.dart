import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smollan_movie_verse/providers/showsprovider.dart';
import 'package:smollan_movie_verse/data/models/shows.dart';
import 'package:smollan_movie_verse/core/utils/helper.dart';
import 'package:smollan_movie_verse/view/widgets/show_tile.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final showsProvider = Provider.of<ShowsList>(context);
    final favoriteShows = showsProvider.showsFromDb
        .where((show) => show.status == MovieStatus.favorite)
        .toList();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Favorites",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: favoriteShows.isEmpty
          ? _buildEmptyState()
          : _buildFavoritesGrid(favoriteShows),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.favorite_border, size: 80, color: Colors.grey[800]),
          const SizedBox(height: 16),
          Text(
            "No favorites added",
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesGrid(List<Shows> shows) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
        childAspectRatio: 0.6,
      ),
      itemCount: shows.length,
      itemBuilder: (context, index) {
        return ShowsTile(movie: shows[index]);
      },
    );
  }

}
