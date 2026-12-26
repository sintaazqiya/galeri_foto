import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/photo.dart';

class PhotoService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String _table = 'photos';
  static const String _bucket = 'photos';

  Photo _fromMap(Map<String, dynamic> map) {
    return Photo(
      id: map['id'] as int,
      title: (map['title'] ?? '') as String,
      description: map['description'] as String?,
      imageUrl: (map['image_url'] ?? '') as String,
      imagePath: (map['image_path'] ?? '') as String,
      createdAt: DateTime.parse(map['created_at'].toString()),
    );
  }

  Stream<List<Photo>> streamPhotos() {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(_fromMap).toList());
  }

  Future<List<Photo>> getPhotos({String? keyword}) async {
    try {
      var query = _client.from(_table).select();
      if (keyword != null && keyword.trim().isNotEmpty) {
        query = query.ilike('title', '%${keyword.trim()}%');
      }
      final rows = await query.order('created_at', ascending: false);
      return (rows as List)
          .map((row) => _fromMap(Map<String, dynamic>.from(row)))
          .toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar foto: $e');
    }
  }

  Future<Photo> createPhoto({
    required String title,
    String? description,
    required XFile image,
  }) async {
    try {
      final bytes = await image.readAsBytes();
      final ext = image.name.contains('.') ? image.name.split('.').last : 'jpg';
      final filePath = '${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _client.storage.from(_bucket).uploadBinary(filePath, bytes);
      final imageUrl = _client.storage.from(_bucket).getPublicUrl(filePath);

      final inserted = await _client
          .from(_table)
          .insert({
        'title': title,
        'description': description,
        'image_url': imageUrl,
        'image_path': filePath,
      })
          .select()
          .single();

      return _fromMap(Map<String, dynamic>.from(inserted));
    } catch (e) {
      throw Exception('Gagal menambahkan foto: $e');
    }
  }

  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    XFile? newImage,
  }) async {
    try {
      String imageUrl = photo.imageUrl;
      String imagePath = photo.imagePath;

      if (newImage != null) {
        final bytes = await newImage.readAsBytes();
        final ext = newImage.name.contains('.') ? newImage.name.split('.').last : 'jpg';
        final newPath = '${DateTime.now().millisecondsSinceEpoch}.$ext';

        await _client.storage.from(_bucket).uploadBinary(newPath, bytes);
        imageUrl = _client.storage.from(_bucket).getPublicUrl(newPath);

        if (photo.imagePath.isNotEmpty) {
          await _client.storage.from(_bucket).remove([photo.imagePath]);
        }
        imagePath = newPath;
      }

      final updated = await _client
          .from(_table)
          .update({
        'title': title,
        'description': description,
        'image_url': imageUrl,
        'image_path': imagePath,
      })
          .eq('id', photo.id)
          .select()
          .single();

      return _fromMap(Map<String, dynamic>.from(updated));
    } catch (e) {
      throw Exception('Gagal memperbarui foto: $e');
    }
  }

  Future<void> deletePhoto(Photo photo) async {
    try {
      if (photo.imagePath.isNotEmpty) {
        await _client.storage.from(_bucket).remove([photo.imagePath]);
      }
      await _client.from(_table).delete().eq('id', photo.id);
    } catch (e) {
      throw Exception('Gagal menghapus foto: $e');
    }
  }
}