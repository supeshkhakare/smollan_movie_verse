import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smollan_movie_verse/providers/showsprovider.dart';
import 'package:smollan_movie_verse/view/screens/home_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:smollan_movie_verse/providers/themeprovider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('favorites');
  await Hive.openBox('settings');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ShowsList()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Movie Verse',
            debugShowCheckedModeBanner: false,
            theme: themeProvider.themeData,
            home: const HomeScreenUI(),
          );
        },
      ),
    );
  }
}
