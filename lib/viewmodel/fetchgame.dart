import 'dart:convert';

import 'package:game_app/model/game.dart';
import 'package:http/http.dart' as http;

/// Mengambil daftar game dari API eksternal dan mengonversinya menjadi List<Game>.
Future<List<Game>> fetchGames() async {
  final response = await http.get(
    Uri.parse('https://www.freetogame.com/api/games'),
  );

  if (response.statusCode == 200) {
    final List<dynamic> jsonData = json.decode(response.body);
    return jsonData.map((item) => Game.fromJson(item)).toList();
  } else {
    // Tambahkan detail status agar mudah debug
    throw Exception(
      'Gagal mengambil data game (Status: ${response.statusCode})',
    );
  }
}

/// Mengambil data detail sebuah game berdasarkan idGame dari API eksternal.
/// Mengembalikan Map<String, dynamic> (hasil decode JSON) jika sukses.
Future<Map<String, dynamic>> fetchDataFromAPI(int idGame) async {
  final response = await http.get(
    Uri.parse('https://www.freetogame.com/api/game?id=$idGame'),
  );

  if (response.statusCode == 200) {
    final jsonData = json.decode(response.body);
    if (jsonData != null && jsonData is Map<String, dynamic>) {
      return jsonData;
    } else {
      throw Exception('Data dari API tidak sesuai dengan yang diharapkan');
    }
  } else {
    throw Exception(
      'Gagal mengambil data dari API (Status: ${response.statusCode})',
    );
  }
}
