class ShowsData {
  List<String> ids;
  List<String> titles;
  List<String> imageUrls;
  List<String> ratings;

  ShowsData({
    required this.ids,
    required this.titles,
    required this.imageUrls,
    required this.ratings,
  });

  void addData({
    required List<String> ids,
    required List<String> titles,
    required List<String> imageUrls,
    required List<String> ratings,
  }) {
    this.ids.addAll(ids);
    this.titles.addAll(titles);
    this.imageUrls.addAll(imageUrls);
    this.ratings.addAll(ratings);
  }

  int getLength() {
    return ids.length;
  }
}
