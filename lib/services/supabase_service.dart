// lib/services/supabase_service.dart

import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/food_tracker.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  // ดึงข้อมูลทั้งหมดจาก food_tracker_tb
  Future<List<FoodTracker>> getAllFood() async {
    final data = await supabase.from('food_tracker_tb').select('*').order('created_at', ascending: false);
    return data.map((e) => FoodTracker.fromJson(e)).toList();
  }

  // อัปโหลดรูปไปที่ food_tracker_bk
  Future<String?> uploadFileToBucket(File file) async {
    final newFileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
    await supabase.storage.from('food_tracker_bk').upload(newFileName, file);
    return supabase.storage.from('food_tracker_bk').getPublicUrl(newFileName);
  }

  // ลบรูปออกจาก food_tracker_bk
  Future<void> deleteFileFromBucket(String imageUrl) async {
    try {
      final fileName = imageUrl.split('/').last;
      await supabase.storage.from('food_tracker_bk').remove([fileName]);
    } catch (e) {
      print('Error deleting image: $e');
    }
  }

  // เพิ่มข้อมูลลง food_tracker_tb
  Future<void> insertFood(FoodTracker food) async {
    await supabase.from('food_tracker_tb').insert(food.toJson());
  }

// แก้ไขข้อมูลใน food_tracker_tb
  Future<void> updateFood(String id, FoodTracker food) async {
    await supabase.from('food_tracker_tb').update(food.toJson()).eq('id', id);
  }

  // ลบข้อมูลจาก food_tracker_tb
  Future<void> deleteFood(String id) async {
    await supabase.from('food_tracker_tb').delete().eq('id', id);
  }
}