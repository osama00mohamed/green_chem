import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  List<Map<String, dynamic>> products = [];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('products') ?? [];
    products = data.map((e) => json.decode(e)).cast<Map<String, dynamic>>().toList();
    setState(() {});
  }

  Future<void> saveProducts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'products',
      products.map((e) => json.encode(e)).toList(),
    );
  }

  Future<int?> quantityDialog(String title) async {
    final controller = TextEditingController();
    int? value;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'أدخل العدد',
            prefixIcon: Icon(Icons.numbers, color: Colors.green),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              if (controller.text.isNotEmpty) {
                value = int.tryParse(controller.text);
              }
              Navigator.pop(context);
            },
            child: const Text("تم"),
          )
        ],
      ),
    );
    return value;
  }

  void addQuantity(int index) async {
    final qtyToAdd = await quantityDialog("إضافة كمية");
    if (qtyToAdd != null && qtyToAdd > 0) {
      products[index]['qty'] += qtyToAdd;
      saveProducts();
      setState(() {});
    }
  }

  void sellProduct(int index) async {
    final qtyToSell = await quantityDialog("بيع كمية");
    if (qtyToSell != null &&
        qtyToSell > 0 &&
        products[index]['qty'] >= qtyToSell) {
      products[index]['qty'] -= qtyToSell;
      products[index]['sold'] += qtyToSell;
      saveProducts();
      setState(() {});
    }
  }

  void deleteProduct(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("تأكيد الحذف"),
        content: Text("هل تريد حذف المنتج '${products[index]['name']}'؟"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          TextButton(
            onPressed: () {
              products.removeAt(index);
              saveProducts();
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text("حذف", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> editProduct(int index) async {
    final nameController = TextEditingController(text: products[index]['name']);
    final priceController =
        TextEditingController(text: products[index]['price'].toString());
    XFile? image;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("تعديل المنتج", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "اسم المنتج",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: "السعر",
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () async {
                final picker = ImagePicker();
                final picked = await picker.pickImage(source: ImageSource.gallery);
                if (picked != null) setState(() => image = picked);
              },
              icon: const Icon(Icons.image, color: Colors.white),
              label: const Text("تغيير الصورة", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () {
              products[index]['name'] = nameController.text;
              products[index]['price'] = double.parse(priceController.text);
              if (image != null) products[index]['image'] = image!.path;
              saveProducts();
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text("حفظ"),
          ),
        ],
      ),
    );
  }

  Future<void> addProductDialog() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final qtyController = TextEditingController();
    XFile? image;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Column(
            children: const [
              Icon(Icons.local_florist_rounded, color: Colors.green, size: 50),
              SizedBox(height: 8),
              Text("إضافة منتج جديد",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked =
                        await picker.pickImage(source: ImageSource.gallery);
                    if (picked != null) {
                      setStateDialog(() => image = picked);
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.green),
                      image: image != null
                          ? DecorationImage(
                              image: FileImage(File(image!.path)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: image == null
                        ? const Center(
                            child: Text("اضغط لاختيار صورة",
                                style: TextStyle(color: Colors.green)),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.shopping_bag_outlined, color: Colors.green),
                    labelText: 'اسم المنتج',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.attach_money, color: Colors.green),
                    labelText: 'السعر',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: qtyController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.format_list_numbered, color: Colors.green),
                    labelText: 'الكمية',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () {
                if (nameController.text.isNotEmpty &&
                    priceController.text.isNotEmpty &&
                    qtyController.text.isNotEmpty) {
                  products.add({
                    'name': nameController.text,
                    'price': double.parse(priceController.text),
                    'qty': int.parse(qtyController.text),
                    'sold': 0,
                    'image': image?.path ?? '',
                  });
                  saveProducts();
                  Navigator.pop(context);
                  setState(() {});
                }
              },
              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
              label: const Text("إضافة", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(
          child: Text(" المنتجات",
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white)),
        ),
        backgroundColor: const Color(0xff2e7d32),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xff388e3c),
        onPressed: addProductDialog,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("إضافة منتج", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: products.isEmpty
          ? const Center(
              child: Text("🌿 لا توجد منتجات بعد",
                  style: TextStyle(fontSize: 18, color: Colors.grey)))
          : ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, i) {
                final p = products[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: p['image'] != ''
                                  ? Image.file(File(p['image']),
                                      width: 80, height: 80, fit: BoxFit.cover)
                                  : Container(
                                      width: 80,
                                      height: 80,
                                      color: Colors.green.shade100,
                                      child: const Icon(Icons.local_florist,
                                          color: Colors.green, size: 35),
                                    ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p['name'],
                                      style: GoogleFonts.tajawal(
                                          fontWeight: FontWeight.bold, fontSize: 18)),
                                  const SizedBox(height: 5),
                                  Text("السعر: ${p['price']} ج",
                                      style: const TextStyle(fontSize: 14)),
                                  Text("الكمية: ${p['qty']} | تم بيع: ${p['sold']}",
                                      style: const TextStyle(fontSize: 14)),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 15),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 10,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.add_circle, color: Colors.blue),
                              tooltip: "إضافة كمية",
                              onPressed: () => addQuantity(i),
                            ),
                            IconButton(
                              icon: const Icon(Icons.sell, color: Colors.green),
                              tooltip: "بيع منتج",
                              onPressed: () => sellProduct(i),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              tooltip: "تعديل المنتج",
                              onPressed: () => editProduct(i),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: "حذف المنتج",
                              onPressed: () => deleteProduct(i),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
