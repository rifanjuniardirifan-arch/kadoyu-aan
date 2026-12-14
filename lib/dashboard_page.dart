
import 'package:flutter/material.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIndex = 0;
  String selectedCategory = 'Semua';
  String searchQuery = '';

  final searchController = TextEditingController();

  final List<String> categories = [
    'Semua',
    'Gelang',
    'Kalung',
    'Cincin',
    'Gantungan',
  ];

  final List<Map<String, dynamic>> products = [
    {
      'id': 1,
      'name': 'Gelang Minimalis',
      'price': 15000,
      'category': 'Gelang',
      'icon': Icons.circle,
      'description': 'Gelang minimalis cocok untuk penggunaan sehari-hari.',
    },
    {
      'id': 2,
      'name': 'Kalung Cantik',
      'price': 25000,
      'category': 'Kalung',
      'icon': Icons.favorite,
      'description': 'Kalung cantik dengan desain sederhana dan elegan.',
    },
    {
      'id': 3,
      'name': 'Cincin Fashion',
      'price': 20000,
      'category': 'Cincin',
      'icon': Icons.diamond,
      'description': 'Cincin fashion untuk melengkapi penampilan.',
    },
    {
      'id': 4,
      'name': 'Gantungan Kunci',
      'price': 10000,
      'category': 'Gantungan',
      'icon': Icons.key,
      'description': 'Gantungan kunci lucu untuk tas dan kunci.',
    },
    {
      'id': 5,
      'name': 'Gelang Couple',
      'price': 30000,
      'category': 'Gelang',
      'icon': Icons.auto_awesome,
      'description': 'Gelang pasangan dengan desain menarik.',
    },
    {
      'id': 6,
      'name': 'Kalung Heart',
      'price': 35000,
      'category': 'Kalung',
      'icon': Icons.heart_broken,
      'description': 'Kalung dengan bentuk hati yang manis.',
    },
  ];

  final List<Map<String, dynamic>> cart = [];

  String formatRupiah(int price) {
    return 'Rp${price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (match) => '${match[1]}.',
    )}';
  }

  List<Map<String, dynamic>> get filteredProducts {
    return products.where((product) {
      final categoryMatch = selectedCategory == 'Semua' ||
          product['category'] == selectedCategory;

      final nameMatch = product['name']
          .toString()
          .toLowerCase()
          .contains(searchQuery.toLowerCase());

      return categoryMatch && nameMatch;
    }).toList();
  }

  void addToCart(Map<String, dynamic> product) {
    final index = cart.indexWhere((item) => item['id'] == product['id']);

    setState(() {
      if (index >= 0) {
        cart[index]['qty']++;
      } else {
        cart.add({
          ...product,
          'qty': 1,
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product['name']} ditambahkan ke keranjang'),
      ),
    );
  }

  void removeFromCart(int index) {
    setState(() {
      cart.removeAt(index);
    });
  }

  int get cartCount {
    return cart.fold<int>(
      0,
      (sum, item) => sum + (item['qty'] as int),
    );
  }

  int get cartTotal {
    return cart.fold<int>(
      0,
      (sum, item) =>
          sum + ((item['price'] as int) * (item['qty'] as int)),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      categoryPage(),
      cartPage(),
      profilePage(),
    ];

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
            tooltip: 'Keranjang',
            icon: Badge(
              label: Text('$cartCount'),
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            onPressed: () {
              setState(() => selectedIndex = 2);
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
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

  Widget homePage() {
    final displayedProducts = filteredProducts;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Cari produk...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        setState(() {
                          searchQuery = '';
                        });
                      },
                    )
                  : null,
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
                final category = categories[index];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedCategory == category,
                    selectedColor: Colors.pink.shade200,
                    onSelected: (_) {
                      setState(() {
                        selectedCategory = category;
                      });
                    },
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

          if (displayedProducts.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text('Produk tidak ditemukan'),
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayedProducts.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                return productCard(displayedProducts[index]);
              },
            ),
        ],
      ),
    );
  }

  Widget productCard(Map<String, dynamic> product) {
    return Card(
      color: Colors.white,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  product['icon'] as IconData,
                  size: 65,
                  color: Colors.pink,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              product['name'],
              textAlign: TextAlign.center,
              maxLines: 2,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              formatRupiah(product['price']),
              style: const TextStyle(
                color: Colors.pink,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => showProductDetail(product),
                child: const Text('Detail'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void showProductDetail(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(product['name']),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                product['icon'] as IconData,
                size: 90,
                color: Colors.pink,
              ),
              const SizedBox(height: 15),
              Text(product['description']),
              const SizedBox(height: 10),
              Text(
                formatRupiah(product['price']),
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.pink,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup'),
            ),
            ElevatedButton(
              onPressed: () {
                addToCart(product);
                Navigator.pop(context);
              },
              child: const Text('Tambah Keranjang'),
            ),
          ],
        );
      },
    );
  }

  Widget categoryPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Kategori Produk',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        ...categories.where((c) => c != 'Semua').map((category) {
          final count = products
              .where((product) => product['category'] == category)
              .length;

          return Card(
            child: ListTile(
              leading: const Icon(Icons.category, color: Colors.pink),
              title: Text(category),
              subtitle: Text('$count produk'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                setState(() {
                  selectedCategory = category;
                  selectedIndex = 0;
                });
              },
            ),
          );
        }),
      ],
    );
  }

  Widget cartPage() {
    if (cart.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_cart_outlined,
                size: 80, color: Colors.pink),
            SizedBox(height: 15),
            Text(
              'Keranjang masih kosong',
              style: TextStyle(fontSize: 18),
            ),
            Text('Silakan pilih produk terlebih dahulu.'),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: cart.length,
            itemBuilder: (context, index) {
              final item = cart[index];

              return Card(
                child: ListTile(
                  leading: Icon(
                    item['icon'] as IconData,
                    color: Colors.pink,
                    size: 35,
                  ),
                  title: Text(item['name']),
                  subtitle: Text(
                    '${formatRupiah(item['price'])} x ${item['qty']}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => removeFromCart(index),
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Belanja',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    formatRupiah(cartTotal),
                    style: const TextStyle(
                      color: Colors.pink,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Fitur checkout akan dikembangkan berikutnya.',
                        ),
                      ),
                    );
                  },
                  child: const Text('Checkout'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget profilePage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 55,
              backgroundColor: Colors.pink,
              child: Icon(
                Icons.person,
                size: 65,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Pengguna KADOYU',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text('Selamat berbelanja di KADOYU'),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
              ),
              onPressed: logout,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Apakah kamu yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    }
  }
}
