import 'dart:convert';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:delivery_plus/presentation/admin/store/model/store_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../main.dart';
import '../admin/store/screens/add_store_screen.dart';
import '../admin/store/screens/store_screen.dart';
import '../user/home/screens/ads_and_product_screen.dart';
import '../user/product/screen/product_user_screen.dart';
import '../user/stores/component/store_component.dart';

class SearchStoreScreen extends StatefulWidget {
  const SearchStoreScreen({super.key});

  @override
  State<SearchStoreScreen> createState() => _SearchStoreScreenState();
}

class _SearchStoreScreenState extends State<SearchStoreScreen> {
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<StoreModel> storeList = [];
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
        storeList.clear();
        currentPage = 1;
      }
      currentQuery = query;
    });

    final response = await ApiConnect().getData(
      'user/search?q=$query&page=$currentPage',
    );

    final data = jsonDecode(response.body);

    if (data['message'] != null &&
        data['message'].toString().contains('غير موجود')) {
      Get.snackbar('خطأ', 'المتجر غير موجود.');
      setState(() => isLoading = false);
      return;
    }
    List<StoreModel> productsData = [];
    for (int i = 0; i < data['stores']['data'].length; i++) {
      productsData.add(StoreModel.fromJson(data['stores']['data'][i]));
    }

    setState(() {
      storeList.addAll(productsData);
      currentPage = data['stores']['current_page'];
      lastPage = data['stores']['last_page'];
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
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
            ),
            onSubmitted: (value) => _searchProducts(value),
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: storeList.isEmpty && !isLoading
            ? const Center(child: Text('ابدأ بالبحث عن المنتجات...'))
            : role == 'admin'
            ? StoreList(
                scrollController: scrollController,
                storeList: storeList,
                isLoading: isLoading,
              )
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: GridView.builder(
                  controller: scrollController,
                  itemCount: storeList.length + 1,
                  itemBuilder: (BuildContext context, int index) {
                    if (index < storeList.length) {
                      final store = storeList[index];
                      return GestureDetector(
                        onTap: () {
                          Get.to(() => ProductUserScreen(store: store));
                        },
                        child: StoreComponent1(store: store),
                      );
                    } else {
                      return isLoading
                          ? const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            )
                          : const SizedBox();
                    }
                  },
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                ),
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

class StoreList extends StatelessWidget {
  const StoreList({
    super.key,
    required this.scrollController,
    required this.storeList,
    required this.isLoading,
  });

  final ScrollController scrollController;
  final List<StoreModel> storeList;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      itemCount: storeList.length + 1,
      itemBuilder: (BuildContext context, int index) {
        // Get the store at index
        if (index < storeList.length) {
          var store = storeList[index];
          return GestureDetector(
            onTap: () {
              Get.to(() => AddStoreScreen(storeModel: store));
            },
            child: StoreComponent(store: store),
          );
        } else {
          return isLoading
              ? const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : const SizedBox();
        }
      },
    );
  }
}
