import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  List<Map<String, dynamic>> products = [];
  int totalSold = 0;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('products') ?? [];

    List<Map<String, dynamic>> loaded = [];
    int soldCount = 0;

    for (var e in data) {
      final p = json.decode(e);
      loaded.add(p);
      soldCount += (p['sold'] as num).toInt();
    }

    setState(() {
      products = loaded;
      totalSold = soldCount;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalProducts = products.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          " إحصائيات ",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xff2e7d32),
        centerTitle: true,
      ),
      body: products.isEmpty
          ? const Center(
              child: Text(
                "لا توجد بيانات بعد ",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                children: [
                  // 🔹 ملخص عام
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xffe8f5e9),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3))
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildStatCard(
                            "إجمالي المنتجات", totalProducts.toString(), Icons.inventory_2),
                        _buildStatCard(
                            "إجمالي المبيعات", totalSold.toString(), Icons.shopping_cart),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 🔹 تفاصيل المنتجات
                  Expanded(
                    child: ListView.builder(
                      itemCount: products.length,
                      itemBuilder: (context, i) {
                        final p = products[i];
                        final name = p['name'] ?? '';
                        final sold = (p['sold'] ?? 0).toInt();
                        final price = (p['price'] ?? 0).toDouble();
                        final image = p['image'] ?? '';

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(10),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: image.isNotEmpty
                                  ? Image.file(File(image),
                                      width: 60, height: 60, fit: BoxFit.cover)
                                  : Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.green.shade100,
                                      child: const Icon(Icons.image_not_supported,
                                          color: Colors.green),
                                    ),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("الكمية المباعة: $sold",
                                    style: const TextStyle(fontSize: 15)),
                                Text("إجمالي السعر: ${sold * price} جنيه",
                                    style: const TextStyle(
                                        fontSize: 15, color: Colors.grey)),
                              ],
                            ),
                            trailing: const Icon(Icons.bar_chart_rounded,
                                color: Colors.green),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.green, size: 30),
        const SizedBox(height: 6),
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
      ],
    );
  }
}
