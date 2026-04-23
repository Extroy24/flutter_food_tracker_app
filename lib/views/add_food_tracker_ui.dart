// lib/views/add_food_tracker_ui.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/food_tracker.dart';
import '../services/supabase_service.dart';

class AddFoodTrackerUi extends StatefulWidget {
  const AddFoodTrackerUi({super.key});

  @override
  State<AddFoodTrackerUi> createState() => _AddFoodTrackerUiState();
}

class _AddFoodTrackerUiState extends State<AddFoodTrackerUi> {
  final SupabaseService _supabaseService = SupabaseService();
  File? _image;
  String _selectedMeal = 'เช้า';
  bool _isSaving = false;

  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController personCtrl = TextEditingController();
  final TextEditingController dateCtrl = TextEditingController();

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _image = File(pickedFile.path));
    }
  }

  Future<void> _saveData() async {
    if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty || personCtrl.text.isEmpty || dateCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบ')));
      return;
    }

    setState(() => _isSaving = true);
    try {
      String? imageUrl;
      if (_image != null) {
        imageUrl = await _supabaseService.uploadFileToBucket(_image!);
      }

      final newFood = FoodTracker(
        foodName: nameCtrl.text,
        foodMeal: _selectedMeal,
        foodPrice: double.parse(priceCtrl.text),
        foodPerson: int.parse(personCtrl.text),
        foodDate: dateCtrl.text,
        foodImageUrl: imageUrl,
      );

      await _supabaseService.insertFood(newFood);
      Navigator.pop(context); // กลับหน้าเดิมหลังเซฟเสร็จ
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _clearData() {
    setState(() {
      _image = null;
      _selectedMeal = 'เช้า';
      nameCtrl.clear();
      priceCtrl.clear();
      personCtrl.clear();
      dateCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        title: const Text('Food Tracker (เพิ่ม)', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: _image == null
                          ? Icon(Icons.add_a_photo_rounded, size: 150, color: Colors.grey[300])
                          : Image.file(_image!, height: 150, width: 150, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('กินอะไร', style: TextStyle(fontSize: 16)),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'เช่น KFC, Pizza')),
                  const SizedBox(height: 20),
                  const Text('กินมื้อไหน', style: TextStyle(fontSize: 16)),
                  Wrap(
                    spacing: 8.0,
                    children: ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'].map((meal) {
                      return ChoiceChip(
                        label: Text(meal),
                        selected: _selectedMeal == meal,
                        onSelected: (selected) {
                          if (selected) setState(() => _selectedMeal = meal);
                        },
                        selectedColor: Colors.green,
                        labelStyle: TextStyle(color: _selectedMeal == meal ? Colors.white : Colors.black),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text('กินไปเท่าไหร่', style: TextStyle(fontSize: 16)),
                  TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'เช่น 299.50')),
                  const SizedBox(height: 20),
                  const Text('กินกับกี่คน', style: TextStyle(fontSize: 16)),
                  TextField(controller: personCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'เช่น 3')),
                  const SizedBox(height: 20),
                  const Text('กินไปวันไหน', style: TextStyle(fontSize: 16)),
                  TextField(
                    controller: dateCtrl,
                    readOnly: true,
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (pickedDate != null) {
                        setState(() => dateCtrl.text = "${pickedDate.toLocal()}".split(' ')[0]);
                      }
                    },
                    decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'เลือกวันที่', suffixIcon: Icon(Icons.calendar_month)),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _saveData,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size.fromHeight(50)),
                    child: const Text("บันทึก", style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _clearData,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size.fromHeight(50)),
                    child: const Text("ยกเลิก", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
    );
  }
}