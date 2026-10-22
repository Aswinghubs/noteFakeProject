import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutterproject1/providers/note_provider.dart';

class DrawNoteScreen extends ConsumerStatefulWidget {
  const DrawNoteScreen({super.key});

  static const String drawingPrefix = 'DRAWING_NOTE_BASE64:';

  @override
  ConsumerState<DrawNoteScreen> createState() => _DrawNoteScreenState();
}

class _DrawNoteScreenState extends ConsumerState<DrawNoteScreen> {
  final TextEditingController _titleController = TextEditingController(
    text: 'My Drawing',
  );

  final List<DrawingStroke> _strokes = [];

  Color _selectedColor = const Color(0xff1565C0);
  Size _canvasSize = Size.zero;
  bool _isSaving = false;

  final List<Color> _colors = const [
    Color(0xff1565C0),
    Color(0xffE53935),
    Color(0xff00897B),
    Color(0xff7C4DFF),
    Color(0xff212121),
    Color(0xffF9A825),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _undo() {
    if (_strokes.isEmpty) return;

    setState(() => _strokes.removeLast());
  }

  void _clearCanvas() {
    if (_strokes.isEmpty) return;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear canvas?'),
        content: const Text('This will remove all your drawing strokes.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _strokes.clear());
              Navigator.pop(dialogContext);
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveDrawing() async {
    if (_strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draw something before saving!')),
      );
      return;
    }

    if (_canvasSize.width <= 0 || _canvasSize.height <= 0) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);

      // White background so the saved drawing remains visible.
      canvas.drawColor(Colors.white, BlendMode.src);

      _drawAllStrokes(canvas, _canvasSize, _strokes);

      final picture = recorder.endRecording();

      final image = await picture.toImage(
        _canvasSize.width.ceil(),
        _canvasSize.height.ceil(),
      );

      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      image.dispose();
      picture.dispose();

      if (byteData == null) {
        throw Exception('Could not convert drawing to an image.');
      }

      final encodedImage = base64Encode(byteData.buffer.asUint8List());

      final title = _titleController.text.trim().isEmpty
          ? 'My Drawing'
          : _titleController.text.trim();

      await ref
          .read(noteProvider.notifier)
          .addNote(
            title: title,
            body: '${DrawNoteScreen.drawingPrefix}$encodedImage',
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Drawing saved successfully!'),
          backgroundColor: Color(0xff00897B),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save drawing: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FB),
      appBar: AppBar(
        backgroundColor: const Color(0xffF5F7FB),
        foregroundColor: const Color(0xff17243A),
        elevation: 0,
        title: const Text(
          'Draw a Note',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: _strokes.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo_rounded),
          ),
          IconButton(
            tooltip: 'Clear canvas',
            onPressed: _strokes.isEmpty ? null : _clearCanvas,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: TextField(
                controller: _titleController,
                decoration: InputDecoration(
                  hintText: 'Give your drawing a name',
                  prefixIcon: const Icon(Icons.title_rounded),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // Drawing canvas
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xffE1E7F0)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      _canvasSize = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );

                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (details) {
                          setState(() {
                            _strokes.add(
                              DrawingStroke(
                                points: [details.localPosition],
                                color: _selectedColor,
                              ),
                            );
                          });
                        },
                        onPanUpdate: (details) {
                          if (_strokes.isEmpty) return;

                          setState(() {
                            _strokes.last.points.add(details.localPosition);
                          });
                        },
                        child: CustomPaint(
                          painter: DrawingPainter(_strokes),
                          size: Size.infinite,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Color palette
            Container(
              margin: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: _colors.map((color) {
                  final selected = _selectedColor == color;

                  return GestureDetector(
                    onTap: () {
                      setState(() => _selectedColor = color);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: selected ? 38 : 32,
                      height: selected ? 38 : 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? const Color(0xffB9C7DC)
                              : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: selected
                          ? const Icon(
                              Icons.check,
                              color: Colors.white,
                              size: 18,
                            )
                          : null,
                    ),
                  );
                }).toList(),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveDrawing,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1565C0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _isSaving ? 'Saving...' : 'Save Drawing',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DrawingStroke {
  DrawingStroke({required this.points, required this.color});

  final List<Offset> points;
  final Color color;
}

void _drawAllStrokes(Canvas canvas, Size size, List<DrawingStroke> strokes) {
  for (final stroke in strokes) {
    final paint = Paint()
      ..color = stroke.color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    if (stroke.points.isEmpty) continue;

    if (stroke.points.length == 1) {
      canvas.drawCircle(stroke.points.first, 2, Paint()..color = stroke.color);
      continue;
    }

    final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);

    for (var i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
    }

    canvas.drawPath(path, paint);
  }
}

class DrawingPainter extends CustomPainter {
  DrawingPainter(this.strokes);

  final List<DrawingStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    _drawAllStrokes(canvas, size, strokes);
  }

  @override
  bool shouldRepaint(covariant DrawingPainter oldDelegate) => true;
}
