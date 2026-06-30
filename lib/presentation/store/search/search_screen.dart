import 'dart:convert';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../../user/product/components/products_component.dart';
import '../product_management/model/product_management_model.dart';
import '../product_management/screen/add_product_screen.dart';
import '../product_management/screen/product_management_screen.dart';

int? idStore;

class SearchProductScreen extends StatefulWidget {
  const SearchProductScreen({super.key});

  @override
  State<SearchProductScreen> createState() => _SearchProductScreenState();
}

class _SearchProductScreenState extends State<SearchProductScreen> {
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<ProductModel> products = [];
  int currentPage = 1;
  int lastPage = 1;
  bool isLoading = false;
  String currentQuery = '';

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 100 &&
        !isLoading &&
        currentPage < lastPage) {
      _loadMore();
    }
  }

  /// 🔍 تنفيذ البحث
  Future<void> _searchProducts(String query, {bool reset = true}) async {
    if (query.isEmpty) return;

    setState(() {
      isLoading = true;
      if (reset) {
        products.clear();
        currentPage = 1;
      }
      currentQuery = query;
    });

    final response = await ApiConnect()
        .getData('user/search?q=$query&store_id=$idStore&page=$currentPage');

    final data = jsonDecode(response.body);

    if (data['message'] != null &&
        data['message'].toString().contains('غير موجود')) {
      Get.snackbar('خطأ', 'المتجر غير موجود.');
      setState(() => isLoading = false);
      return;
    }
    List<ProductModel> productsData=[];
for(int i=0;i<data['products']['data'].length;i++)
  {
    productsData.add(ProductModel.fromJson(data['products']['data'][i]));
  }

    setState(() {
      products.addAll(productsData);
      currentPage = data['products']['current_page'];
      lastPage = data['products']['last_page'];
      isLoading = false;
    });
  }

  /// 📥 تحميل المزيد من الصفحات
  Future<void> _loadMore() async {
    if (currentQuery.isEmpty) return;
    setState(() => isLoading = true);
    currentPage++;
    await _searchProducts(currentQuery, reset: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextField(
            controller: searchController,
            autofocus: true,
            textInputAction: TextInputAction.search,
            decoration: const InputDecoration(
              hintText: 'ابحث ...',
              prefixIcon: Icon(Icons.search, color: Colors.grey),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            ),
            onSubmitted: (value) => _searchProducts(value),
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: products.isEmpty && !isLoading
            ? const Center(
          child: Text('ابدأ بالبحث عن المنتجات...'),
        )
            :role=='user'?ProductComponent(): ListView.builder(
          controller: scrollController,
          itemCount: products.length + 1,
          itemBuilder: (context, index) {
            if (index < products.length) {
              final product = products[index];
              return InkWell(
                onTap: () => Get.to(AddProductScreen(
                  productModel: product, isSearch: true, // تمرير النموذج
                )),
                child: ProductCard(
                  productModel: product,
                ),
              );
            } else {
              return isLoading
                  ? const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                    child: CircularProgressIndicator(
                        strokeWidth: 2)),
              )
                  : const SizedBox();
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }
}
