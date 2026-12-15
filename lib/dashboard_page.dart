
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'database_helper.dart';
import 'product_provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIndex = 0;
  int selectedCategory = 0;

  final TextEditingController searchController = TextEditingController();

  final List<String> categories = [
    'Semua',
    'Gelang',
    'Kalung',
    'Cincin',
    'Gantungan',
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  int? get categoryId {
    if (selectedCategory == 0) return null;
    return selectedCategory;
  }

  void searchProducts(String value) {
    context.read<ProductProvider>().loadProducts(
      search: value,
      categoryId: categoryId,
    );
  }

  void selectCategory(int index) {
    setState(() {
      selectedCategory = index;
    });

    context.read<ProductProvider>().loadProducts(
      search: searchController.text,
      categoryId: categoryId,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),

      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: const Text(
          'KADOYU',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () {
              setState(() {
                selectedIndex = 2;
              });
            },
          ),
        ],
      ),

      body: IndexedStack(
        index: selectedIndex,
        children: [
          homePage(),
          categoryPage(),
          cartPage(),
          profilePage(),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        selectedItemColor: Colors.pink,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Kategori',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Keranjang',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  // ================= BERANDA =================

  Widget homePage() {
    return Consumer<ProductProvider>(
      builder: (context, provider, child) {
        return RefreshIndicator(
          onRefresh: () => provider.loadProducts(
            search: searchController.text,
            categoryId: categoryId,
          ),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Selamat Datang di KADOYU!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text('Temukan aksesori favoritmu di sini.'),

              const SizedBox(height: 20),

              TextField(
                controller: searchController,
                onChanged: searchProducts,
                decoration: InputDecoration(
                  hintText: 'Cari produk...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      searchController.clear();
                      searchProducts('');
                    },
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Kategori Produk',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              SizedBox(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(categories[index]),
                        selected: selectedCategory == index,
                        selectedColor: Colors.pink.shade200,
                        onSelected: (_) => selectCategory(index),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Produk Pilihan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (provider.isLoading)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Colors.pink,
                    ),
                  ),
                )
              else if (provider.error != null)
                errorWidget(provider)
              else if (provider.products.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(
                    child: Text('Produk belum tersedia.'),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: provider.products.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.72,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final product = provider.products[index];
                    return productCard(product);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  // ================= KARTU PRODUK =================

  Widget productCard(Map<String, dynamic> product) {
    final int id =
        (product['id'] as num?)?.toInt() ?? 0;

    final String name =
        product['name']?.toString() ?? 'Produk';

    final int price =
        (product['price'] as num?)?.toInt() ?? 0;

    final int stock =
        (product['stock'] as num?)?.toInt() ?? 0;

    final int category =
        (product['category_id'] as num?)?.toInt() ??
        (product['categoryId'] as num?)?.toInt() ??
        0;

    IconData icon = Icons.card_giftcard;

    switch (category) {
      case 1:
        icon = Icons.circle_outlined;
        break;
      case 2:
        icon = Icons.favorite;
        break;
      case 3:
        icon = Icons.diamond;
        break;
      case 4:
        icon = Icons.key;
        break;
    }

    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 55,
              color: Colors.pink,
            ),

            const SizedBox(height: 10),

            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              formatRupiah(price),
              style: const TextStyle(
                color: Colors.pink,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              'Stok: $stock',
              style: const TextStyle(fontSize: 12),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                ),
                onPressed: stock <= 0
                    ? null
                    : () async {
                        try {
                          await DatabaseHelper.instance.addToCart(id);

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '$name ditambahkan ke keranjang',
                              ),
                            ),
                          );

                          setState(() {});
                        } catch (e) {
                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Gagal: $e'),
                            ),
                          );
                        }
                      },
                child: const Text('Tambah Keranjang'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= KATEGORI =================

  Widget categoryPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Kategori Produk',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        ...List.generate(categories.length - 1, (index) {
          final categoryIndex = index + 1;

          return Card(
            child: ListTile(
              leading: const Icon(
                Icons.category,
                color: Colors.pink,
              ),
              title: Text(categories[categoryIndex]),
              trailing: const Icon(
                Icons.arrow_forward_ios,
                size: 16,
              ),
              onTap: () {
                selectCategory(categoryIndex);

                setState(() {
                  selectedIndex = 0;
                });
              },
            ),
          );
        }),
      ],
    );
  }

  // ================= KERANJANG =================

  Widget cartPage() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: DatabaseHelper.instance.getCart(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat keranjang: ${snapshot.error}',
            ),
          );
        }

        final items = snapshot.data ?? [];

        if (items.isEmpty) {
          return const Center(
            child: Text('Keranjang kamu masih kosong.'),
          );
        }

        int total = 0;

        for (final item in items) {
          total += (item['subtotal'] as num?)?.toInt() ?? 0;
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];

                  final int price =
                      (item['price'] as num?)?.toInt() ?? 0;

                  final int quantity =
                      (item['quantity'] as num?)?.toInt() ?? 0;

                  final int productId =
                      (item['product_id'] as num?)?.toInt() ?? 0;

                  return Card(
                    child: ListTile(
                      title: Text(item['name'].toString()),
                      subtitle: Text(
                        '${formatRupiah(price)} x $quantity',
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          try {
                            await DatabaseHelper.instance
                                .removeFromCart(productId);

                            if (mounted) {
                              setState(() {});
                            }
                          } catch (e) {
                            if (!mounted) return;

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text('Gagal menghapus: $e'),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Total: ${formatRupiah(total)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        try {
                          final orderId =
                              await DatabaseHelper.instance.checkout();

                          if (!mounted) return;

                          setState(() {});

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Pesanan berhasil dibuat. ID: $orderId',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Checkout gagal: $e'),
                            ),
                          );
                        }
                      },
                      child: const Text('Checkout'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= PROFIL =================

  Widget profilePage() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_circle,
            size: 90,
            color: Colors.pink,
          ),

          SizedBox(height: 12),

          Text(
            'Profil KADOYU',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            'Profil akan dikembangkan pada tahap berikutnya.',
          ),
        ],
      ),
    );
  }

  // ================= ERROR =================

  Widget errorWidget(ProductProvider provider) {
    return Column(
      children: [
        Text(provider.error ?? 'Terjadi kesalahan'),

        ElevatedButton(
          onPressed: () {
            provider.loadProducts(
              search: searchController.text,
              categoryId: categoryId,
            );
          },
          child: const Text('Coba Lagi'),
        ),
      ],
    );
  }

  // ================= FORMAT RUPIAH =================

  String formatRupiah(int value) {
    final text = value.toString();
    final result = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      result.write(text[i]);

      final remaining = text.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        result.write('.');
      }
    }

    return 'Rp$result';
  }
}
