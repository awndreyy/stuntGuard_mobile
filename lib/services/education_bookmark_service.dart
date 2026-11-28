import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/informasi.dart';
import 'auth_service.dart';

class EducationBookmarkService {
  final AuthService _auth = AuthService();

  Future<String> _storageKey() async {
    final accountId = await _auth.localAccountId();
    final encodedAccountId = base64Url.encode(utf8.encode(accountId));
    return 'stuntguard_education_bookmarks_$encodedAccountId';
  }

  Future<List<Informasi>> list() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(await _storageKey());
    if (encoded == null) return [];

    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Data artikel tersimpan tidak valid.');
    }

    return decoded.map((record) {
      if (record is! Map) {
        throw const FormatException('Data artikel tersimpan tidak valid.');
      }
      return Informasi.fromJson(Map<String, dynamic>.from(record));
    }).toList();
  }

  Future<void> save(Informasi article) async {
    final preferences = await SharedPreferences.getInstance();
    final key = await _storageKey();
    final articles = await list();
    articles.removeWhere((saved) => saved.id == article.id);
    articles.insert(0, article);
    final saved = await preferences.setString(
      key,
      jsonEncode(articles.map(_toJson).toList()),
    );
    if (!saved) {
      throw StateError('Artikel belum berhasil disimpan secara lokal.');
    }
  }

  Future<void> remove(String articleId) async {
    final preferences = await SharedPreferences.getInstance();
    final key = await _storageKey();
    final articles = await list();
    articles.removeWhere((article) => article.id == articleId);
    final saved = await preferences.setString(
      key,
      jsonEncode(articles.map(_toJson).toList()),
    );
    if (!saved) {
      throw StateError('Artikel belum berhasil dihapus dari simpanan.');
    }
  }

  Map<String, dynamic> _toJson(Informasi article) => {
    'id_informasi': article.id,
    'judul': article.judul,
    'category': article.kategori,
    'summary': article.ringkasan,
    'content': article.content,
    'thumbnail_url': article.thumbnailUrl,
    'created_at': article.createdAt?.toIso8601String(),
  };
}
