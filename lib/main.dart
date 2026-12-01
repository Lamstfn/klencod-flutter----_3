import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LamsetFanApp());
}

const Color cream = Color(0xFFF7F3EB);
const Color beige = Color(0xFFE8DDCC);
const Color gold = Color(0xFFB69A65);
const Color charcoal = Color(0xFF252525);
const Color olive = Color(0xFF72745B);
const Color whatsappGreen = Color(0xFF258D55);

const List<String> categories = [
  'الكل',
  'غرف النوم',
  'الدواليب',
  'الطاولات',
  'التسريحات',
  'الديكورات',
  'كوش المناسبات',
  'الحديد والخشب',
];

IconData categoryIcon(String category) {
  switch (category) {
    case 'غرف النوم':
      return Icons.bed_outlined;
    case 'الدواليب':
      return Icons.door_sliding_outlined;
    case 'الطاولات':
      return Icons.table_restaurant_outlined;
    case 'التسريحات':
      return Icons.desk_outlined;
    case 'الديكورات':
      return Icons.chair_outlined;
    case 'كوش المناسبات':
      return Icons.local_florist_outlined;
    case 'الحديد والخشب':
      return Icons.handyman_outlined;
    default:
      return Icons.grid_view_rounded;
  }
}

class LamsetFanApp extends StatelessWidget {
  const LamsetFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'لمسة فن',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        fontFamily: 'Cairo',
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          surface: cream,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  String selectedCategory = 'الكل';
  bool isLoading = true;

  final ImagePicker picker = ImagePicker();

  List<Map<String, dynamic>> products = [
    {
      'id': '1',
      'name': 'غرف نوم عصرية',
      'category': 'غرف النوم',
      'description': 'غرف نوم بتصاميم عصرية وأنيقة.',
      'image': '',
      'icon': 'bed',
    },
    {
      'id': '2',
      'name': 'دواليب مودرن',
      'category': 'الدواليب',
      'description': 'دواليب بتصاميم عملية وجميلة.',
      'image': '',
      'icon': 'wardrobe',
    },
    {
      'id': '3',
      'name': 'طاولات استقبال',
      'category': 'الطاولات',
      'description': 'طاولات استقبال بتصاميم مميزة.',
      'image': '',
      'icon': 'table',
    },
    {
      'id': '4',
      'name': 'تسريحات أنيقة',
      'category': 'التسريحات',
      'description': 'تسريحات أنيقة وعملية.',
      'image': '',
      'icon': 'desk',
    },
    {
      'id': '5',
      'name': 'ديكورات منزلية',
      'category': 'الديكورات',
      'description': 'ديكورات تضيف لمسة جمال لمنزلك.',
      'image': '',
      'icon': 'chair',
    },
    {
      'id': '6',
      'name': 'كوش مناسبات',
      'category': 'كوش المناسبات',
      'description': 'تصميم وتنفيذ كوش المناسبات.',
      'image': '',
      'icon': 'flower',
    },
    {
      'id': '7',
      'name': 'أعمال الحديد والخشب',
      'category': 'الحديد والخشب',
      'description': 'أعمال احترافية من الحديد والخشب.',
      'image': '',
      'icon': 'tools',
    },
  ];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('lamset_products');

    if (saved != null) {
      try {
        final List data = jsonDecode(saved);
        products = data
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } catch (_) {}
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> saveProducts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'lamset_products',
      jsonEncode(products),
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
        ),
        backgroundColor: charcoal,
      ),
    );
  }

  Future<String?> storeImage(XFile file) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final extension = file.path.contains('.')
          ? file.path.split('.').last
          : 'jpg';

      final newPath =
          '${directory.path}/product_${DateTime.now().microsecondsSinceEpoch}.$extension';

      final copiedFile = await File(file.path).copy(newPath);
      return copiedFile.path;
    } catch (_) {
      showMessage('تعذر حفظ الصورة');
      return null;
    }
  }

  Future<void> deleteUnusedImage(String? path) async {
    if (path == null || path.isEmpty) return;

    final stillUsed = products.any(
      (p) => p['image'] == path,
    );

    if (!stillUsed) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
  }

  Future<void> pickProductImage(
    Function(String) onSelected,
  ) async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1600,
      );

      if (image == null) return;

      final path = await storeImage(image);
      if (path != null) {
        onSelected(path);
      }
    } catch (_) {
      showMessage('تعذر فتح معرض الصور');
    }
  }

  Future<void> openWhatsApp() async {
    final uri = Uri.parse(
      'https://wa.me/967730772670?text=${Uri.encodeComponent('مرحباً لمسة فن، أريد الاستفسار عن منتجاتكم')}',
    );

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened) {
        showMessage('تعذر فتح واتساب');
      }
    } catch (_) {
      showMessage('تعذر فتح واتساب');
    }
  }

  Future<void> openInstagram() async {
    final uri = Uri.parse(
      'https://www.instagram.com/Lamst_fn77/',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  List<Map<String, dynamic>> get visibleProducts {
    if (selectedCategory == 'الكل') {
      return products;
    }

    return products
        .where((p) => p['category'] == selectedCategory)
        .toList();
  }

  Future<void> showProductDialog({
    Map<String, dynamic>? product,
  }) async {
    final isEditing = product != null;

    final nameController = TextEditingController(
      text: product?['name'] ?? '',
    );

    final descriptionController = TextEditingController(
      text: product?['description'] ?? '',
    );

    String category = product?['category'] ?? 'غرف النوم';
    String imagePath = product?['image'] ?? '';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cream,
              title: Text(
                isEditing ? 'تعديل المنتج' : 'إضافة منتج جديد',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: charcoal,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await pickProductImage((path) {
                          setDialogState(() {
                            imagePath = path;
                          });
                        });
                      },
                      child: Container(
                        height: 165,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: beige,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: gold),
                        ),
                        child: imagePath.isNotEmpty &&
                                File(imagePath).existsSync()
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.file(
                                  File(imagePath),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_outlined,
                                    size: 48,
                                    color: gold,
                                  ),
                                  SizedBox(height: 8),
                                  Text('اضغط لإضافة صورة من المعرض'),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: nameController,
                      textAlign: TextAlign.right,
                      decoration: const InputDecoration(
                        labelText: 'اسم المنتج',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      textAlign: TextAlign.right,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'وصف المنتج',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: category,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'قسم المنتج',
                        border: OutlineInputBorder(),
                      ),
                      items: categories
                          .where((c) => c != 'الكل')
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            category = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('إلغاء'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    if (nameController.text.trim().isEmpty) {
                      showMessage('يرجى كتابة اسم المنتج');
                      return;
                    }

                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('حفظ المنتج'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == true) {
      final oldImage = product?['image'] as String?;

      final newProduct = <String, dynamic>{
        'id': product?['id'] ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        'name': nameController.text.trim(),
        'description': descriptionController.text.trim(),
        'category': category,
        'image': imagePath,
      };

      setState(() {
        if (isEditing) {
          final index = products.indexWhere(
            (p) => p['id'] == product['id'],
          );

          if (index != -1) {
            products[index] = newProduct;
          }
        } else {
          products.insert(0, newProduct);
        }
      });

      await saveProducts();

      if (oldImage != null && oldImage != imagePath) {
        await deleteUnusedImage(oldImage);
      }

      showMessage(
        isEditing ? 'تم تعديل المنتج بنجاح' : 'تمت إضافة المنتج بنجاح',
      );
    }

    nameController.dispose();
    descriptionController.dispose();
  }

  Future<void> deleteProduct(
    Map<String, dynamic> product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cream,
        title: const Text('حذف المنتج'),
        content: Text('هل تريد حذف ${product['name']}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final oldImage = product['image'] as String?;

      setState(() {
        products.removeWhere((p) => p['id'] == product['id']);
      });

      await saveProducts();
      await deleteUnusedImage(oldImage);

      showMessage('تم حذف المنتج');
    }
  }

  void showProductDetails(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cream,
        title: Text(
          product['name'] ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            productImage(product, height: 190),
            const SizedBox(height: 15),
            Text(
              product['category'] ?? '',
              style: const TextStyle(
                color: olive,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              (product['description'] ?? '').toString().isEmpty
                  ? 'لا يوجد وصف لهذا المنتج'
                  : product['description'],
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              showProductDialog(product: product);
            },
            child: const Text('تعديل'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteProduct(product);
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: Colors.red),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Widget productImage(
    Map<String, dynamic> product, {
    double height = 150,
  }) {
    final path = product['image']?.toString() ?? '';

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: path.isNotEmpty && File(path).existsSync()
          ? Image.file(
              File(path),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.image_not_supported_outlined,
                color: gold,
                size: 55,
              ),
            )
          : Icon(
              categoryIcon(product['category'] ?? ''),
              size: 65,
              color: gold,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: cream,
          elevation: 0,
          title: Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: gold, width: 1.5),
                ),
                child: const Center(
                  child: Text(
                    'LF',
                    style: TextStyle(
                      color: gold,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'لمسة فن',
                    style: TextStyle(
                      color: charcoal,
                      fontWeight: FontWeight.bold,
                      fontSize: 21,
                    ),
                  ),
                  Text(
                    'للحديد والخشب والديكورات',
                    style: TextStyle(color: olive, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: gold),
              )
            : IndexedStack(
                index: selectedTab,
                children: [
                  buildHome(),
                  buildProducts(),
                  buildContact(),
                ],
              ),
        floatingActionButton: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selectedTab == 1)
              FloatingActionButton(
                heroTag: 'addProduct',
                backgroundColor: gold,
                foregroundColor: Colors.white,
                onPressed: () => showProductDialog(),
                child: const Icon(Icons.add, size: 30),
              ),
            if (selectedTab == 1)
              const SizedBox(height: 12),
            FloatingActionButton(
              heroTag: 'whatsapp',
              backgroundColor: whatsappGreen,
              foregroundColor: Colors.white,
              onPressed: openWhatsApp,
              child: const Icon(Icons.chat, size: 28),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: beige,
          selectedIndex: selectedTab,
          onDestinationSelected: (index) {
            setState(() => selectedTab = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: gold),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view, color: gold),
              label: 'المنتجات',
            ),
            NavigationDestination(
              icon: Icon(Icons.contact_page_outlined),
              selectedIcon: Icon(Icons.contact_page, color: gold),
              label: 'تواصل معنا',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHome() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF34332E),
                Color(0xFF20201D),
              ],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'لمسة فن',
                style: TextStyle(
                  color: Color(0xFFD5BD8B),
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'نصنع الجمال.. ونصمم التفاصيل',
                style: TextStyle(color: Colors.white, fontSize: 15),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    selectedTab = 1;
                    selectedCategory = 'الكل';
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: gold),
                ),
                child: const Text('اكتشف منتجاتنا'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        sectionTitle('أقسام المنتجات'),
        const SizedBox(height: 13),
        SizedBox(
          height: 105,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = categories[index];
              final active = selectedCategory == category;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedCategory = category;
                    selectedTab = 1;
                  });
                },
                child: Container(
                  width: 88,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: active ? beige : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active ? gold : const Color(0xFFE7E1D8),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        categoryIcon(category),
                        color: olive,
                        size: 29,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        category,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 25),
        sectionTitle('منتجاتنا المميزة'),
        const SizedBox(height: 13),
        productGrid(visibleProducts),
        const SizedBox(height: 22),
        contactBanner(),
      ],
    );
  }

  Widget buildProducts() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        sectionTitle('معرض منتجات لمسة فن'),
        const SizedBox(height: 15),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            return ChoiceChip(
              label: Text(category),
              selected: selectedCategory == category,
              selectedColor: beige,
              onSelected: (_) {
                setState(() => selectedCategory = category);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'عدد المنتجات: ${visibleProducts.length}',
              style: const TextStyle(color: olive),
            ),
            TextButton.icon(
              onPressed: () => showProductDialog(),
              icon: const Icon(Icons.add, color: gold),
              label: const Text(
                'إضافة منتج',
                style: TextStyle(color: charcoal),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (visibleProducts.isEmpty)
          const Padding(
            padding: EdgeInsets.all(30),
            child: Text(
              'لا توجد منتجات في هذا القسم',
              textAlign: TextAlign.center,
            ),
          )
        else
          productGrid(visibleProducts),
      ],
    );
  }

  Widget productGrid(List<Map<String, dynamic>> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.78,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final product = items[index];

        return GestureDetector(
          onTap: () => showProductDetails(product),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE8E0D4)),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    margin: const EdgeInsets.all(7),
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: productImage(
                              product,
                              height: double.infinity,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 5,
                          left: 5,
                          child: PopupMenuButton<String>(
                            color: Colors.white,
                            onSelected: (value) {
                              if (value == 'edit') {
                                showProductDialog(product: product);
                              } else if (value == 'delete') {
                                deleteProduct(product);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('تعديل المنتج'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('حذف المنتج'),
                              ),
                            ],
                            child: const CircleAvatar(
                              radius: 17,
                              backgroundColor: Colors.white,
                              child: Icon(
                                Icons.more_vert,
                                color: charcoal,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(5, 4, 5, 4),
                  child: Text(
                    product['name'] ?? '',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Text(
                    product['category'] ?? '',
                    style: const TextStyle(
                      color: olive,
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget buildContact() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 20),
        const Icon(Icons.diamond_outlined, color: gold, size: 65),
        const SizedBox(height: 12),
        const Text(
          'تواصل مع لمسة فن',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: charcoal,
          ),
        ),
        const SizedBox(height: 25),
        contactTile(
          Icons.phone,
          'واتساب / اتصال',
          '00967730772670',
          openWhatsApp,
        ),
        contactTile(
          Icons.camera_alt_outlined,
          'Instagram',
          'Lamst_fn77',
          openInstagram,
        ),
        contactTile(
          Icons.facebook,
          'Facebook',
          'لمسة فن',
          () => showMessage('صفحة فيسبوك لم يتم ربطها بعد'),
        ),
        contactTile(
          Icons.location_on_outlined,
          'موقعنا',
          'تعز - الحوبان - شارع البريد',
          () => showMessage('أهلاً بكم في لمسة فن'),
        ),
        const SizedBox(height: 25),
        contactBanner(),
      ],
    );
  }

  Widget contactTile(
    IconData icon,
    String title,
    String value,
    VoidCallback onTap,
  ) {
    return Card(
      color: Colors.white,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: gold, size: 28),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(value),
        trailing: const Icon(
          Icons.arrow_back_ios_new,
          size: 15,
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 19,
        color: charcoal,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget contactBanner() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: beige,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Text(
            'لمسة فن',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: charcoal,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'للحديد والخشب والديكورات',
            style: TextStyle(color: olive),
          ),
          SizedBox(height: 8),
          Text(
            'تعز - الحوبان - شارع البريد',
            style: TextStyle(fontSize: 12, color: charcoal),
          ),
        ],
      ),
    );
  }
}