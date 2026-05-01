import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smollan_movie_verse/data/models/shows.dart';
import 'package:smollan_movie_verse/providers/showsprovider.dart';
import 'package:smollan_movie_verse/core/utils/helper.dart';

class LibraryDialog extends StatelessWidget {
  final Shows show;
  final MovieStatus currentStatus;

  const LibraryDialog(this.show, this.currentStatus, {super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Manage ${show.name}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: MovieStatus.values.map((status) {
          return ListTile(
            title: Text(status.name.toUpperCase()),
            leading: Radio<MovieStatus>(
              value: status,
              groupValue: currentStatus,
              onChanged: (MovieStatus? value) {
                if (value != null) {
                  Provider.of<ShowsList>(context, listen: false)
                      .updateDatabase(show, value, currentStatus);
                  Navigator.pop(context);
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }
}
