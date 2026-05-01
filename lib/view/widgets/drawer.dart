import 'package:flutter/material.dart';
import 'package:smollan_movie_verse/view/screens/favorites_screen.dart';
import 'package:smollan_movie_verse/providers/themeprovider.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDark;
        final bgColor = isDark ? Colors.black : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black;
        final iconColor = isDark ? Colors.white70 : Colors.black54;

        return Drawer(
          backgroundColor: bgColor,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 60, left: 20, bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.redAccent, bgColor],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Movie Verse",
                      style: TextStyle(
                        color: textColor,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Explore Movies & TV Shows",
                      style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontSize: 14),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

             
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                leading: Icon(isDark ? Icons.nightlight_round : Icons.wb_sunny, color: iconColor),
                title: Text(
                  "Dark Mode",
                  style: TextStyle(color: textColor, fontSize: 18),
                ),
                trailing: Switch(
                  value: isDark,
                  onChanged: (value) => themeProvider.toggleTheme(),
                  activeColor: Colors.red,
                ),
              ),

              _drawerItem(
                context: context,
                icon: Icons.favorite_border,
                title: "Favorites",
                textColor: textColor,
                iconColor: iconColor,
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const FavoritesScreen()),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  
  Widget _drawerItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color textColor,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(color: textColor, fontSize: 18),
      ),
      onTap: onTap,
      hoverColor: Colors.white10,
    );
  }
}
