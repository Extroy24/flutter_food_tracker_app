// lib/views/show_all_food_tracker_ui.dart

import 'package:flutter/material.dart';
import '../models/food_tracker.dart';
import '../services/supabase_service.dart';
import 'add_food_tracker_ui.dart';
import 'update_delete_food_tracker_ui.dart';

class ShowAllFoodTrackerUi extends StatefulWidget {
  const ShowAllFoodTrackerUi({super.key});

  @override
  State<ShowAllFoodTrackerUi> createState() => _ShowAllFoodTrackerUiState();
}

class _ShowAllFoodTrackerUiState extends State<ShowAllFoodTrackerUi> {
  final SupabaseService _supabaseService = SupabaseService();
  List<FoodTracker> _foodList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _supabaseService.getAllFood();
      setState(() {
        _foodList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        title: const Text('Food Tracker', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _foodList.isEmpty
              ? const Center(child: Text('ยังไม่มีข้อมูล'))
              : ListView.builder(
                  itemCount: _foodList.length,
                  itemBuilder: (context, index) {
                    final food = _foodList[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      child: ListTile(
                        leading: food.foodImageUrl != null
                            ? Image.network(food.foodImageUrl!, width: 60, height: 60, fit: BoxFit.cover)
                            : const Icon(Icons.fastfood, size: 50, color: Colors.grey),
                        title: Text('กิน: ${food.foodName ?? ""}'),
                        subtitle: Text('วันที่: ${food.foodDate ?? ""} มื้อ: ${food.foodMeal ?? ""}'),
                        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UpdateDeleteFoodTrackerUi(foodData: food),
                            ),
                          ).then((value) => _loadData()); // โหลดใหม่เมื่อกลับมา
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE53935),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddFoodTrackerUi()),
          ).then((value) => _loadData());
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}