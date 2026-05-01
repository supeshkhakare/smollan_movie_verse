import 'package:hive/hive.dart';
import 'package:smollan_movie_verse/data/models/shows.dart';

class DatabaseHelper {
  static const String boxName = 'favorites';

  Future<List<Shows>> getShowList() async {
    final box = Hive.box(boxName);
    return box.values.map((item) => Shows.fromDatabaseMap(item)).toList();
  }

  Future<Shows?> getShowById(String id) async {
    final box = Hive.box(boxName);
    final data = box.get(id);
    if (data == null) return null;
    return Shows.fromDatabaseMap(data);
  }

  Future<void> insertShow(Shows show) async {
    final box = Hive.box(boxName);
    await box.put(show.id, show.toMap());
  }

  Future<void> updateShow(Shows show) async {
    final box = Hive.box(boxName);
    await box.put(show.id, show.toMap());
  }

  Future<void> deleteShow(String id) async {
    final box = Hive.box(boxName);
    await box.delete(id);
  }
}
