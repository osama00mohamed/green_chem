import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  double total = 0;
  List<Map<String, dynamic>> products = [];

  @override
  void initState() {
    super.initState();
    calcSales();
  }

  Future<void> calcSales() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('products') ?? [];

    double t = 0;
    List<Map<String, dynamic>> temp = [];

    for (var e in data) {
      final p = json.decode(e);
      t += (p['sold'] ?? 0) * (p['price'] ?? 0);
      temp.add(p);
    }

    setState(() {
      total = t;
      products = temp;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        title: const Text(
          " المبيعات",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xff2e7d32),
        centerTitle: true,
        elevation: 3,
      ),
      body: products.isEmpty
          ? const Center(
              child: Text(
                "لا توجد مبيعات بعد ",
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // 🔹 الكارت الرئيسي لإجمالي الأرباح
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.attach_money_rounded,
                          color: Colors.green,
                          size: 35,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "إجمالي الأرباح: ${total.toStringAsFixed(2)} ج",
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 🔹 تفاصيل الأرباح لكل منتج
                  Expanded(
                    child: ListView.builder(
                      itemCount: products.length,
                      itemBuilder: (context, i) {
                        final p = products[i];
                        final name = p['name'] ?? '';
                        final sold = (p['sold'] ?? 0).toInt();
                        final price = (p['price'] ?? 0).toDouble();
                        final image = p['image'] ?? '';

                        if (sold == 0) return const SizedBox();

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
                                  ? Image.file(
                                      File(image),
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.green.shade100,
                                      child: const Icon(
                                        Icons.image_not_supported_outlined,
                                        color: Colors.green,
                                      ),
                                    ),
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "تم بيع: $sold قطعة",
                                  style: const TextStyle(fontSize: 15),
                                ),
                                Text(
                                  "سعر الوحدة: $price ج",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  "إجمالي: ${sold * price} ج",
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                            trailing: const Icon(
                              Icons.monetization_on_rounded,
                              color: Colors.green,
                            ),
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
}
