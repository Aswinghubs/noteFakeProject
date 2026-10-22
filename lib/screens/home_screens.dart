import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/providers/note_provider.dart';
import 'package:flutterproject1/screens/edit_note_screen/.dart';
import 'package:flutterproject1/screens/not_screen.dart';
import 'package:intl/intl.dart';
import 'package:flutterproject1/screens/draw_note_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _showNoteOptions = false;

  Color getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.green;
      case 1:
        return Colors.orange;
      case 2:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String getStatusText(int status) {
    switch (status) {
      case 0:
        return "Synced";
      case 1:
        return "Pending";
      case 2:
        return "Conflict";
      default:
        return "";
    }
  }

  String formatDate(DateTime dateTime) {
    return DateFormat("dd MMM yyyy • h:mm a").format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final notes = ref.watch(noteProvider);

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      appBar: AppBar(
        backgroundColor: const Color(0xff1565C0),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "My Notes",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedSlide(
            offset: _showNoteOptions ? Offset.zero : const Offset(0, 0.5),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _showNoteOptions ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: IgnorePointer(
                ignoring: !_showNoteOptions,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FloatingActionButton.extended(
                    heroTag: 'drawNote',
                    backgroundColor: const Color(0xff7C4DFF),
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.draw_rounded),
                    label: const Text('Draw a Note'),
                    onPressed: () {
                      setState(() => _showNoteOptions = false);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DrawNoteScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          AnimatedSlide(
            offset: _showNoteOptions ? Offset.zero : const Offset(0, 0.5),
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: _showNoteOptions ? 1 : 0,
              duration: const Duration(milliseconds: 140),
              child: IgnorePointer(
                ignoring: !_showNoteOptions,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: FloatingActionButton.extended(
                    heroTag: 'writeNote',
                    backgroundColor: const Color(0xff00897B),
                    foregroundColor: Colors.white,
                    icon: const Icon(Icons.edit_note_rounded),
                    label: const Text('Write a Note'),
                    onPressed: () {
                      setState(() => _showNoteOptions = false);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddNoteScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // Main animated + button
          FloatingActionButton(
            heroTag: 'mainNoteFab',
            backgroundColor: const Color(0xff1565C0),
            foregroundColor: Colors.white,
            tooltip: _showNoteOptions ? 'Close note options' : 'Create a note',
            onPressed: () {
              setState(() {
                _showNoteOptions = !_showNoteOptions;
              });
            },
            child: AnimatedRotation(
              turns: _showNoteOptions ? 0.125 : 0,
              duration: const Duration(milliseconds: 220),
              child: Icon(
                _showNoteOptions ? Icons.close_rounded : Icons.add_rounded,
                size: 30,
              ),
            ),
          ),
        ],
      ),

      body: notes.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.sticky_note_2_outlined,
                    size: 90,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    "No Notes Yet",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Tap + to create your first note",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withValues(alpha: 0.15),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditNoteScreen(note: note),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// Top Row
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  note.title.isEmpty ? "Untitled" : note.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: getStatusColor(
                                    note.syncStatus,
                                  ).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  getStatusText(note.syncStatus),
                                  style: TextStyle(
                                    color: getStatusColor(note.syncStatus),
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Text(
                            note.body.startsWith(DrawNoteScreen.drawingPrefix)
                                ? '🎨 Drawing note'
                                : note.body,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                              height: 1.4,
                            ),
                          ),

                          const SizedBox(height: 18),

                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: Colors.grey[600],
                              ),
                              const SizedBox(width: 5),

                              Text(
                                formatDate(note.updatedAt),
                                style: TextStyle(
                                  color: Colors.grey[700],
                                  fontSize: 12,
                                ),
                              ),

                              const Spacer(),

                              IconButton(
                                tooltip: "Edit",
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditNoteScreen(note: note),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blue,
                                ),
                              ),

                              IconButton(
                                tooltip: "Delete",
                                onPressed: () async {
                                  final delete = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Delete Note"),
                                      content: const Text(
                                        "Are you sure you want to delete this note?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text("Cancel"),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text(
                                            "Delete",
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );

                                  if (delete == true) {
                                    ref
                                        .read(noteProvider.notifier)
                                        .deleteNote(note.id);
                                  }
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
