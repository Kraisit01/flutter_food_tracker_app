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
  final SupabaseService _service = SupabaseService();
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
      final data = await _service.getAllFoodTrackers();
      setState(() {
        _foodList = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF04438),
        title: const Text('Food Tracker', style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Image.asset(
            'assets/images/logo.png',
            width: 110,
            errorBuilder: (context, error, stackTrace) =>
                const Icon(Icons.fastfood, size: 90, color: Color(0xFFF04438)),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _foodList.isEmpty
                    ? const Center(child: Text('ยังไม่มีข้อมูลรายการอาหาร'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _foodList.length,
                        itemBuilder: (context, index) {
                          final item = _foodList[index];
                          return Card(
                            color: const Color(0xFFE8F5E9),
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ListTile(
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        UpdateDeleteFoodTrackerUi(food: item),
                                  ),
                                );
                                _loadData();
                              },
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: (item.foodImageUrl != null &&
                                        item.foodImageUrl!.isNotEmpty)
                                    ? Image.network(
                                        item.foodImageUrl!,
                                        width: 55,
                                        height: 55,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 55,
                                        height: 55,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.fastfood),
                                      ),
                              ),
                              title: Text(
                                'กิน: ${item.foodName}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                'วันที่: ${item.foodDate} มื้อ: ${item.foodMeal}',
                                style: const TextStyle(fontSize: 12),
                              ),
                              trailing: const Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.red,
                                size: 16,
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF04438),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddFoodTrackerUi()),
          );
          _loadData();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
