import 'package:dio/dio.dart';

import '../models/note.dart';

class ApiService {
  late final Dio dio;

  ApiService() {
    dio = Dio(
      BaseOptions(
        baseUrl: "http://10.0.2.2:3000",
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {"Content-Type": "application/json"},
      ),
    );
  }

  Future<List<Note>> getNotes() async {
    try {
      final response = await dio.get("/notes");

      return (response.data as List).map((e) => Note.fromJson(e)).toList();
    } catch (e) {
      // print("Get Notes Error : $e");
      return [];
    }
  }

  Future<Note?> getNote(String id) async {
    try {
      final response = await dio.get("/notes/$id");

      return Note.fromJson(response.data);
    } catch (_) {
      return null;
    }
  }

  Future<void> createNote(Note note) async {
    try {
      await dio.post("/notes", data: note.toJson());
    } catch (e) {
      // print("Create Error : $e");
    }
  }

  Future<void> updateNote(Note note) async {
    try {
      await dio.put("/notes/${note.id}", data: note.toJson());
    } catch (e) {
      // print("Update Error : $e");
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await dio.delete("/notes/$id");
    } catch (e) {
      // print("Delete Error : $e");
    }
  }

  Future<bool> noteExists(String id) async {
    try {
      final response = await dio.get("/notes/$id");

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<void> upsert(Note note) async {
    final exists = await noteExists(note.id);

    if (exists) {
      await updateNote(note);
    } else {
      await createNote(note);
    }
  }
}
