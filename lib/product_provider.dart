
import 'package:flutter/material.dart';
import 'database_helper.dart';

class ProductProvider extends ChangeNotifier {
  final DatabaseHelper db = DatabaseHelper.instance;

  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> categories = [];

  bool isLoading = false;
  String searchText = '';
  int? selectedCategoryId;
  String errorMessage = '';

  String? get error =>
      errorMessage.isEmpty ? null : errorMessage;

  Future<void> loadData() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      categories = await db.getCategories();

      products = await db.getProducts(
        search: searchText,
        categoryId: selectedCategoryId,
      );
    } catch (e) {
      errorMessage = 'Gagal memuat data: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadProducts({
    String? search,
    int? categoryId,
  }) async {
    if (search != null) {
      searchText = search;
    }

    selectedCategoryId = categoryId;

    await loadData();
  }

  Future<void> searchProducts(String value) async {
    searchText = value;
    await loadData();
  }

  Future<void> filterCategory(int? categoryId) async {
    selectedCategoryId = categoryId;
    await loadData();
  }

  Future<void> refreshProducts() async {
    await loadData();
  }

  Future<void> addProductToCart(int productId) async {
    await db.addToCart(productId);
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> loadCart() async {
    return await db.getCart();
  }
}
