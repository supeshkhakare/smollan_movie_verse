import 'dart:developer' as dev;

/*
* This method removes Html tags like <br> from the string
*/

String removeHTMLTag(String string) {
  RegExp exp = RegExp(r"<[^>]*>", multiLine: true, caseSensitive: true);
  string = string.replaceAll(exp, "");
  return string;
}

enum CustomTheme { light, dark, black }

enum MovieStatus { none, considering, watching, completed, dropped, favorite }

enum MovieCategory { trending, popular, upcoming }

DateTime convertStringToDate(String dateString) {
 
  return DateTime.parse("$dateString 00:00:00.000");
}


String baseTheme = 'theme';

List<String> getListOfImageUrl(List<dynamic> list) {
  List<String> urlList = [];
  dev.log(list.toString());
  for (var element in list) {
    if (element['person']['image'] != null) {
      urlList.add(element['person']['image']['medium']);
    }
  }
  return urlList;
}
