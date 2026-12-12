import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/food_tracker.dart';
import '../services/supabase_service.dart';

class AddFoodTrackerUi extends StatefulWidget {
  const AddFoodTrackerUi({super.key});

  @override
  State<AddFoodTrackerUi> createState() => _AddFoodTrackerUiState();
}

class _AddFoodTrackerUiState extends State<AddFoodTrackerUi> {
  final SupabaseService _service = SupabaseService();
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _personCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();

  String _selectedMeal = 'เช้า';
  final List<String> _meals = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];
  File? _imageFile;
  bool _isSaving = false;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    // เปิดกล้องถ่ายภาพ (เปลี่ยนเป็น ImageSource.gallery ได้หากทดสอบใน Emulator)
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _clearForm() {
    setState(() {
      _nameCtrl.clear();
      _priceCtrl.clear();
      _personCtrl.clear();
      _dateCtrl.clear();
      _selectedMeal = 'เช้า';
      _imageFile = null;
    });
  }

  Future<void> _saveData() async {
    // Validate ข้อมูลก่อนบันทึก
    if (_nameCtrl.text.trim().isEmpty ||
        _priceCtrl.text.trim().isEmpty ||
        _personCtrl.text.trim().isEmpty ||
        _dateCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบทุกช่อง')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      String? imageUrl = '';
      if (_imageFile != null) {
        imageUrl = await _service.uploadImage(_imageFile!);
      }

      final newFood = FoodTracker(
        foodName: _nameCtrl.text.trim(),
        foodMeal: _selectedMeal,
        foodPrice: double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
        foodPerson: int.tryParse(_personCtrl.text.trim()) ?? 1,
        foodDate: _dateCtrl.text.trim(),
        foodImageUrl: imageUrl,
      );

      await _service.insertFoodTracker(newFood);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF04438),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Food Tracker (เพิ่ม)',
            style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: GestureDetector(
                onTap: _pickImage,
                child: _imageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_imageFile!,
                            width: 120, height: 120, fit: BoxFit.cover),
                      )
                    : Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.camera_alt,
                            size: 60, color: Colors.grey),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('กินอะไร'),
            const SizedBox(height: 5),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                hintText: 'เช่น KFC, Pizza',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            const Text('กินมื้อไหน'),
            const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _meals.map((meal) {
                final isSelected = _selectedMeal == meal;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isSelected ? Colors.green : Colors.grey[400],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      onPressed: () => setState(() => _selectedMeal = meal),
                      child: Text(meal, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 15),
            const Text('กินไปเท่าไหร่'),
            const SizedBox(height: 5),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'เช่น 299.50',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            const Text('กินกันกี่คน'),
            const SizedBox(height: 5),
            TextField(
              controller: _personCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'เช่น 3',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            const Text('กินไปวันไหน'),
            const SizedBox(height: 5),
            TextField(
              controller: _dateCtrl,
              readOnly: true,
              onTap: _selectDate,
              decoration: const InputDecoration(
                hintText: 'เช่น 2020-01-31',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(),
                suffixIcon: Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                onPressed: _isSaving ? null : _saveData,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('บันทึก', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF04438),
                  foregroundColor: Colors.white,
                ),
                onPressed: _clearForm,
                child: const Text('ยกเลิก', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
