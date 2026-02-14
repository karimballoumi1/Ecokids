import 'package:flutter/material.dart';
import 'package:sqlite_flutter_crud/JsonModels/note_model.dart';
import 'package:sqlite_flutter_crud/SQLite/sqlite.dart';
import 'package:sqlite_flutter_crud/Views/widgets/games_section.dart';

class HomeNotesTab extends StatelessWidget {
  final Future<List<NoteModel>> notes;
  final TextEditingController keyword;
  final Future<List<NoteModel>> Function() getAllNotes;
  final Future<List<NoteModel>> Function() searchNote;
  final VoidCallback refresh;
  final DatabaseHelper db;
  final TextEditingController title;
  final TextEditingController content;
  final void Function(bool hasKeyword) onSearchChanged;

  const HomeNotesTab({
    super.key,
    required this.notes,
    required this.keyword,
    required this.getAllNotes,
    required this.searchNote,
    required this.refresh,
    required this.db,
    required this.title,
    required this.content,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return const GamesSection();
  }
}
