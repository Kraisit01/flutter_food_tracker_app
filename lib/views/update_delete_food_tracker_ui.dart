import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../models/food_tracker.dart';
import '../services/supabase_service.dart';

class UpdateDeleteFoodTrackerUi extends StatefulWidget {
  final FoodTracker food;
  const UpdateDeleteFoodTrackerUi({super.key, required this.food});

  @override
  State<UpdateDeleteFoodTrackerUi> createState() =>
      _UpdateDeleteFoodTrackerUiState();
}

class _UpdateDeleteFoodTrackerUiState extends State<UpdateDeleteFoodTrackerUi> {
  final SupabaseService _service = SupabaseService();
  late TextEditingController _nameCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _personCtrl;
  late TextEditingController _dateCtrl;

  late String _selectedMeal;
  final List<String> _meals = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];
  File? _newImageFile;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.food.foodName);
    _priceCtrl =
        TextEditingController(text: widget.food.foodPrice?.toString() ?? '');
    _personCtrl =
        TextEditingController(text: widget.food.foodPerson?.toString() ?? '');
    _dateCtrl = TextEditingController(text: widget.food.foodDate);
    _selectedMeal = widget.food.foodMeal ?? 'เช้า';
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() => _newImageFile = File(picked.path));
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_dateCtrl.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _updateData() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _priceCtrl.text.trim().isEmpty ||
        _personCtrl.text.trim().isEmpty ||
        _dateCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบทุกช่อง')),
      );
      return;
    }

    setState(() => _isProcessing = true);
    try {
      String? imageUrl = widget.food.foodImageUrl;

      // หากมีการถ่ายภาพใหม่ ให้อัปโหลดรูปใหม่และลบรูปเก่าออกจาก Storage
      if (_newImageFile != null) {
        if (imageUrl != null && imageUrl.isNotEmpty) {
          await _service.deleteImage(imageUrl);
        }
        imageUrl = await _service.uploadImage(_newImageFile!);
      }

      final updatedFood = FoodTracker(
        foodName: _nameCtrl.text.trim(),
        foodMeal: _selectedMeal,
        foodPrice: double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
        foodPerson: int.tryParse(_personCtrl.text.trim()) ?? 1,
        foodDate: _dateCtrl.text.trim(),
        foodImageUrl: imageUrl,
      );

      await _service.updateFoodTracker(widget.food.id!, updatedFood);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _deleteData() async {
    setState(() => _isProcessing = true);
    try {
      // ลบข้อมูลออกจาก Database และลบรูปออกจาก Storage
      await _service.deleteFoodTracker(widget.food.id!);
      await _service.deleteImage(widget.food.foodImageUrl);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกิดข้อผิดพลาด: $e')),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF04438),
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Food Tracker (แก้ไข/ลบ)',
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
                child: _newImageFile != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_newImageFile!,
                            width: 120, height: 120, fit: BoxFit.cover),
                      )
                    : (widget.food.foodImageUrl != null &&
                            widget.food.foodImageUrl!.isNotEmpty)
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(widget.food.foodImageUrl!,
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
                onPressed: _isProcessing ? null : _updateData,
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('บันทึกแก้ไข', style: TextStyle(fontSize: 16)),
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
                onPressed: _isProcessing ? null : _deleteData,
                child: const Text('ลบข้อมูล', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
