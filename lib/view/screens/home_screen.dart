import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smollan_movie_verse/providers/showsprovider.dart';
import 'package:smollan_movie_verse/view/widgets/drawer.dart';
import 'package:smollan_movie_verse/datasearch.dart';
import 'package:smollan_movie_verse/core/utils/helper.dart';
import 'package:smollan_movie_verse/view/widgets/show_tile.dart';

class HomeScreenUI extends StatefulWidget {
  const HomeScreenUI({super.key});

  @override
  State<HomeScreenUI> createState() => _HomeScreenUIState();
}

class _HomeScreenUIState extends State<HomeScreenUI> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      Provider.of<ShowsList>(context, listen: false).fetchAllMovies(isRefresh: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showsProvider = Provider.of<ShowsList>(context);
    final size = MediaQuery.of(context).size;
    final bool isTablet = size.width > 600;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
            children: [
              TextSpan(text: "MOVIE ", style: TextStyle(color: Colors.red)),
              TextSpan(text: "VERSE", style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () {
              showSearch(context: context, delegate: DataSearch());
            },
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "WELCOME TO",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    "MOVIE VERSE",
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Explore the latest movies and TV shows",
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 30),
                  _buildCategorySelector(showsProvider),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          _buildMovieGrid(showsProvider, isTablet),
          if (showsProvider.isFetchingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator(color: Colors.red)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector(ShowsList provider) {
    final categories = [
      {'label': "Trending", 'value': MovieCategory.trending},
      {'label': "Popular", 'value': MovieCategory.popular},
      {'label': "Upcoming", 'value': MovieCategory.upcoming},
    ];
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          bool isActive = provider.selectedCategory == category['value'];
          return GestureDetector(
            onTap: () {
              provider.setCategory(category['value'] as MovieCategory);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isActive ? Colors.red : Colors.grey[900],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  category['label'] as String,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMovieGrid(ShowsList provider, bool isTablet) {
    if (provider.apiStatus == ApiStatus.loading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator(color: Colors.red)),
      );
    }

    if (provider.apiStatus == ApiStatus.error) {
      return const SliverFillRemaining(
        child: Center(child: Text("Error fetching movies.", style: TextStyle(color: Colors.white))),
      );
    }

    final movies = provider.apiShows;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: isTablet ? 4 : 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 24,
          childAspectRatio: 0.6,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return ShowsTile(movie: movies[index]);
          },
          childCount: movies.length,
        ),
      ),
    );
  }
}
