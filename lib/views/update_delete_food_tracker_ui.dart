// lib/views/update_delete_food_tracker_ui.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/food_tracker.dart';
import '../services/supabase_service.dart';

class UpdateDeleteFoodTrackerUi extends StatefulWidget {
  final FoodTracker foodData;
  const UpdateDeleteFoodTrackerUi({super.key, required this.foodData});

  @override
  State<UpdateDeleteFoodTrackerUi> createState() => _UpdateDeleteFoodTrackerUiState();
}

class _UpdateDeleteFoodTrackerUiState extends State<UpdateDeleteFoodTrackerUi> {
  final SupabaseService _supabaseService = SupabaseService();
  File? _newImage;
  late String _selectedMeal;
  bool _isProcessing = false;

  late TextEditingController nameCtrl;
  late TextEditingController priceCtrl;
  late TextEditingController personCtrl;
  late TextEditingController dateCtrl;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.foodData.foodName);
    priceCtrl = TextEditingController(text: widget.foodData.foodPrice?.toString());
    personCtrl = TextEditingController(text: widget.foodData.foodPerson?.toString());
    dateCtrl = TextEditingController(text: widget.foodData.foodDate);
    _selectedMeal = widget.foodData.foodMeal ?? 'เช้า';
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _newImage = File(pickedFile.path));
    }
  }

  Future<void> _updateData() async {
    setState(() => _isProcessing = true);
    try {
      String? imageUrl = widget.foodData.foodImageUrl;
      
      // ถ้ามีการเลือกรูปใหม่
      if (_newImage != null) {
        // อัปโหลดรูปใหม่
        imageUrl = await _supabaseService.uploadFileToBucket(_newImage!);
        // ลบรูปเก่าออกจาก Storage (ถ้ามี)
        if (widget.foodData.foodImageUrl != null) {
          await _supabaseService.deleteFileFromBucket(widget.foodData.foodImageUrl!);
        }
      }

      final updatedFood = FoodTracker(
        id: widget.foodData.id,
        foodName: nameCtrl.text,
        foodMeal: _selectedMeal,
        foodPrice: double.tryParse(priceCtrl.text),
        foodPerson: int.tryParse(personCtrl.text),
        foodDate: dateCtrl.text,
        foodImageUrl: imageUrl,
      );

      await _supabaseService.updateFood(widget.foodData.id!, updatedFood);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  Future<void> _deleteData() async {
    setState(() => _isProcessing = true);
    try {
      // ลบรูปภาพใน Storage ก่อน
      if (widget.foodData.foodImageUrl != null) {
        await _supabaseService.deleteFileFromBucket(widget.foodData.foodImageUrl!);
      }
      // ลบข้อมูลใน Database
      await _supabaseService.deleteFood(widget.foodData.id!);
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFE53935),
        title: const Text('Food Tracker (แก้ไข/ลบ)', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
      ),
      body: _isProcessing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: _newImage != null
                          ? Image.file(_newImage!, height: 150, width: 150, fit: BoxFit.cover)
                          : (widget.foodData.foodImageUrl != null
                              ? Image.network(widget.foodData.foodImageUrl!, height: 150, width: 150, fit: BoxFit.cover)
                              : Icon(Icons.add_a_photo_rounded, size: 150, color: Colors.grey[300])),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('กินอะไร', style: TextStyle(fontSize: 16)),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(border: OutlineInputBorder())),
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
                  TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder())),
                  const SizedBox(height: 20),
                  const Text('กินกับกี่คน', style: TextStyle(fontSize: 16)),
                  TextField(controller: personCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(border: OutlineInputBorder())),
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
                    decoration: const InputDecoration(border: OutlineInputBorder(), suffixIcon: Icon(Icons.calendar_month)),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _updateData,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size.fromHeight(50)),
                    child: const Text("บันทึกแก้ไข", style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _deleteData,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red, minimumSize: const Size.fromHeight(50)),
                    child: const Text("ลบข้อมูล", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ),
    );
  }
}