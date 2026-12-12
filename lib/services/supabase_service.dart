import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/food_tracker.dart';

class SupabaseService {
  final _supabase = Supabase.instance.client;
  final String _tableName = 'food_tracker_tb';
  final String _bucketName = 'food_tracker_bk';

  // ดึงข้อมูลทั้งหมด (Read)
  Future<List<FoodTracker>> getAllFoodTrackers() async {
    final response = await _supabase
        .from(_tableName)
        .select()
        .order('created_at', ascending: false);

    return (response as List)
        .map((item) => FoodTracker.fromJson(item))
        .toList();
  }

  // เพิ่มข้อมูล (Create)
  Future<void> insertFoodTracker(FoodTracker food) async {
    await _supabase.from(_tableName).insert(food.toJson());
  }

  // แก้ไขข้อมูล (Update)
  Future<void> updateFoodTracker(String id, FoodTracker food) async {
    await _supabase.from(_tableName).update(food.toJson()).eq('id', id);
  }

  // ลบข้อมูล (Delete)
  Future<void> deleteFoodTracker(String id) async {
    await _supabase.from(_tableName).delete().eq('id', id);
  }

  // อัปโหลดรูปภาพลง Storage
  Future<String> uploadImage(File file) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    await _supabase.storage.from(_bucketName).upload(fileName, file);
    final publicUrl = _supabase.storage.from(_bucketName).getPublicUrl(fileName);
    return publicUrl;
  }

  // ลบรูปภาพออกจาก Storage (ตามเงื่อนไขโจทย์เมื่อแก้ไขรูปใหม่หรือลบข้อมูล)
  Future<void> deleteImage(String? imageUrl) async {
    if (imageUrl == null || imageUrl.isEmpty) return;
    try {
      final uri = Uri.parse(imageUrl);
      final fileName = uri.pathSegments.last;
      await _supabase.storage.from(_bucketName).remove([fileName]);
    } catch (e) {
      // ข้ามหากไม่พบไฟล์
    }
  }
}
