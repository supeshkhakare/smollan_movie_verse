import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:smollan_movie_verse/data/models/shows.dart';

class ApiService {
  ApiService._instantiate();

  static final ApiService instance = ApiService._instantiate();

  final String _baseUrl = 'api.tvmaze.com';

  
  Future<List<Shows>> fetchAllShows({int page = 0}) async {
    List<Shows> showList = [];
    Uri uri = Uri.https(_baseUrl, '/shows', {'page': page.toString()});
    
    try {
      var response = await http.get(uri);
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        for (var showData in data) {
          showList.add(Shows.fromMap(showData));
        }
        return showList;
      } else {
        log("Error fetching all shows: ${response.statusCode}");
        return [];
      }
    } catch (e) {
      log("Exception fetching all shows: $e");
      return [];
    }
  }

 
  Future<List<Shows>> searchShows({required String showsName}) async {
    List<Shows> showList = [];
    Map<String, String> parameters = {'q': showsName};
    Uri uri = Uri.https(_baseUrl, '/search/shows', parameters);
    
    try {
      var response = await http.get(uri);
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        for (var showData in data) {
          showList.add(Shows.fromMap(showData['show']));
        }
        return showList;
      } else {
        return [];
      }
    } catch (e) {
      log("Error searching shows: $e");
      return [];
    }
  }

  
  Future<Shows?> fetchShow({required String id}) async {
    Uri uri = Uri.parse(
      "https://$_baseUrl/shows/$id?embed[]=episodes&embed[]=cast",
    );
    try {
      var response = await http.get(uri);
      if (response.statusCode == 200) {
        Map<String, dynamic> data = json.decode(response.body);
        Shows show = Shows.fromMap(data);
        return show;
      } else {
        return null;
      }
    } on Exception catch (e) {
      log("ERROR : $e");
      return null;
    }
  }
}
