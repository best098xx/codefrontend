import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note.dart';
import '../models/user.dart';

// ❗️❗️ **สำคัญ**:
// - ใช้ 'http://10.0.2.2:3000' สำหรับ Android Emulator
// - ใช้ 'http://localhost:3000' สำหรับ iOS Simulator/Web
const String _baseUrl = "http://10.0.2.2:3000/api";

class ApiService {
  // ฟังก์ชันสำหรับ Login
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    return null;
  }

  // ฟังก์ชันสำหรับ Register
  Future<User?> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'name': name,
        'email': email,
        'password': password,
      }),
    );
    if (response.statusCode == 201) {
      return User.fromJson(json.decode(response.body));
    }
    return null;
  }

  // --- ฟังก์ชันสำหรับ Note ---

  Future<List<Note>> getNotes(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/notes'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Note.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load notes');
    }
  }

  Future<void> addNote(Note note, String token) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/notes'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(note.toJson()),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to add note');
    }
  }

  Future<void> updateNote(String id, Note note, String token) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/notes/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(note.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to update note');
    }
  }

  Future<void> deleteNote(String id, String token) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/notes/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to delete note');
    }
  }
}