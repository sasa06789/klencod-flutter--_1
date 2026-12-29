import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'قطع الغيار',
      theme: ThemeData(
        colorSchemeSeed: Colors.orange,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class Item {
  String name;
  double price;
  int qty;

  Item({required this.name, required this.price, required this.qty});

  Map<String, dynamic> toJson() => {
        'name': name,
        'price': price,
        'qty': qty,
      };

  factory Item.fromJson(Map<String, dynamic> json) => Item(
        name: json['name'],
        price: (json['price'] as num).toDouble(),
        qty: json['qty'],
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Item> items = [];
  String search = '';

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  Future<void> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('items');
    if (data != null) {
      final List decoded = jsonDecode(data);
      setState(() {
        items = decoded.map((e) => Item.fromJson(e)).toList();
      });
    }
  }

  Future<void> saveItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'items',
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  void showForm({Item? item}) {
    final nameCtrl = TextEditingController(text: item?.name ?? '');
    final priceCtrl =
        TextEditingController(text: item?.price.toString() ?? '');
    final qtyCtrl =
        TextEditingController(text: item?.qty.toString() ?? '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(item == null ? 'إضافة قطعة' : 'تعديل قطعة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'اسم القطعة',
                hintText: 'مثال: تيل فرامل',
              ),
            ),
            TextField(
              controller: priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'السعر بالجنيه',
              ),
            ),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الكمية',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty ||
                  priceCtrl.text.isEmpty ||
                  qtyCtrl.text.isEmpty) {
                return;
              }

              setState(() {
                if (item == null) {
                  items.add(Item(
                    name: nameCtrl.text.trim(),
                    price: double.parse(priceCtrl.text),
                    qty: int.parse(qtyCtrl.text),
                  ));
                } else {
                  item.name = nameCtrl.text.trim();
                  item.price = double.parse(priceCtrl.text);
                  item.qty = int.parse(qtyCtrl.text);
                }
              });

              saveItems();
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void sell(Item item) {
    if (item.qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('القطعة دي خلصت من المخزن')),
      );
      return;
    }

    setState(() => item.qty--);
    saveItems();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('اتباعت قطعة من ${item.name}')),
    );
  }

  void deleteItem(Item item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('حذف القطعة؟'),
        content: Text('هتحذف ${item.name} خالص من البضاعة'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('لأ'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => items.remove(item));
              saveItems();
              Navigator.pop(context);
            },
            child: const Text('احذف'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shown = items
        .where((e) => e.name.toLowerCase().contains(search.toLowerCase()))
        .toList();

    final totalMoney =
        items.fold<double>(0, (sum, e) => sum + e.price * e.qty);
    final totalQty = items.fold<int>(0, (sum, e) => sum + e.qty);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('🏍️ قطع غيار الموتوسيكلات'),
          centerTitle: true,
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showForm(),
          icon: const Icon(Icons.add),
          label: const Text('إضافة بضاعة'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text('أنواع البضاعة'),
                          Text(
                            '${items.length}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('كل القطع'),
                          Text(
                            '$totalQty',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('قيمة البضاعة'),
                          Text(
                            '$totalMoney جنيه',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => search = v),
                decoration: const InputDecoration(
                  labelText: 'دور على قطعة',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: shown.isEmpty
                    ? const Center(
                        child: Text(
                          'مفيش بضاعة لسه\nدوس إضافة بضاعة تحت',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 18),
                        ),
                      )
                    : ListView.builder(
                        itemCount: shown.length,
                        itemBuilder: (context, i) {
                          final item = shown[i];
                          final low = item.qty <= 2;

                          return Card(
                            child: ListTile(
                              leading: Icon(
                                Icons.build,
                                color: low ? Colors.red : Colors.orange,
                              ),
                              title: Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              subtitle: Text(
                                'السعر: ${item.price} جنيه\n'
                                'الكمية: ${item.qty}'
                                '${low ? '  ⚠️ قربت تخلص' : ''}\n'
                                'الإجمالي: ${item.price * item.qty} جنيه',
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.shopping_cart,
                                      color: Colors.green,
                                    ),
                                    onPressed: () => sell(item),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => showForm(item: item),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () => deleteItem(item),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }
}