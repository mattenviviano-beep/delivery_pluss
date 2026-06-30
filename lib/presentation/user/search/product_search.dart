import 'dart:convert';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/colors.dart';
import '../../../main.dart';
import '../../../widgets/custom_image.dart';
import '../../store/product_management/model/product_management_model.dart';
import '../../user/product/components/products_component.dart';
import '../product/components/add_to_card_item.dart';
import '../product/screen/product_details_screen.dart';

int? idStore;

class SearchProductScreen1 extends StatefulWidget {
  const SearchProductScreen1({super.key, required this.id});
final int id;
  @override
  State<SearchProductScreen1> createState() => _SearchProductScreenState();
}

class _SearchProductScreenState extends State<SearchProductScreen1> {
  final TextEditingController searchController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<ProductModel> products = [];
  int currentPage = 1;
  int lastPage = 1;
  bool isLoading = false;
  bool hasMore = true;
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
    if (query.isEmpty) {
      setState(() {
        products.clear();
      });
      return;
    }

    setState(() {
      isLoading = true;
      if (reset) {
        products.clear();
        currentPage = 1;
        hasMore = true;
      }
      currentQuery = query;
    });

    try {
      final response = await ApiConnect().getData(
          'user/search?q=$query&store_id=${widget.id}&page=$currentPage');

      final data = jsonDecode(response.body);

      if (data['message'] != null &&
          data['message'].toString().contains('غير موجود')) {
        Get.snackbar('خطأ', 'المتجر غير موجود.');
        setState(() => isLoading = false);
        return;
      }

      List<ProductModel> productsData = [];
      for (int i = 0; i < data['products']['data'].length; i++) {
        productsData.add(ProductModel.fromJson(data['products']['data'][i]));
      }

      setState(() {
        if (reset) {
          products = productsData;
        } else {
          products.addAll(productsData);
        }
        currentPage = data['products']['current_page'];
        lastPage = data['products']['last_page'];
        hasMore = currentPage < lastPage;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      Get.snackbar('خطأ', 'حدث خطأ أثناء البحث');
    }
  }

  /// 📥 تحميل المزيد من الصفحات
  Future<void> _loadMore() async {
    if (currentQuery.isEmpty || isLoading || !hasMore) return;

    setState(() => isLoading = true);
    currentPage++;

    try {
      final response = await ApiConnect().getData(
          'user/search?q=$currentQuery&store_id=$idStore&page=$currentPage');

      final data = jsonDecode(response.body);

      List<ProductModel> productsData = [];
      for (int i = 0; i < data['products']['data'].length; i++) {
        productsData.add(ProductModel.fromJson(data['products']['data'][i]));
      }

      setState(() {
        products.addAll(productsData);
        currentPage = data['products']['current_page'];
        lastPage = data['products']['last_page'];
        hasMore = currentPage < lastPage;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        currentPage--;
        isLoading = false;
      });
    }
  }

  /// 🗑️ مسح البحث
  void _clearSearch() {
    searchController.clear();
    setState(() {
      products.clear();
      currentQuery = '';
    });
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
          child: Row(
            children: [
              Expanded(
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
              if (searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: _clearSearch,
                ),
            ],
          ),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // نتائج البحث
            Expanded(
              child: _buildProductList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductList() {
    if (isLoading && products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (products.isEmpty && currentQuery.isNotEmpty) {
      return const Center(
        child: Text(
          'لا توجد نتائج للبحث',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    if (products.isEmpty) {
      return const Center(
        child: Text(
          'ابدأ بالبحث عن المنتجات...',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GridView.builder(
        controller: scrollController,
        itemCount: products.length + (hasMore ? 1 : 0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.8,
        ),
        itemBuilder: (BuildContext context, int index) {
          if (index < products.length) {
            final productModel = products[index];
            return _buildProductItem(productModel);
          } else {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildProductItem(ProductModel productModel) {
    return GestureDetector(
      onTap: () {
        // افتح صفحة تفاصيل المنتج
        Get.to(() => ProductDetailsScreen(product: productModel));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المنتج
            Expanded(
              child: Stack(
                children: [
                  // الصورة الأساسية
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: ColorFiltered(
                        colorFilter: productModel.isAvailable == 1
                            ? const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.multiply,
                        )
                            : const ColorFilter.mode(
                          Colors.grey,
                          BlendMode.saturation,
                        ),
                        child: CustomImage(image: productModel.imageUrl!),
                      ),
                    ),
                  ),

                  // شارة "غير متوفر"
                  if (productModel.isAvailable != 1)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'غير متوفر',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                  // السعر
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                          color: AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(
                        productModel.offer == null
                            ? '${productModel.priceWithProfit!}'
                            : '${productModel.offer!.newPrice}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: productModel.offer == null
                              ? AppColors.primaColor
                              : Colors.redAccent,
                        ),
                      ),
                    ),
                  ),

                  // شارة "عرض خاص"
                  if (productModel.offer != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.thirdColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'عرض خاص',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),

            // معلومات المنتج
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اسم المنتج
                  Text(
                    productModel.name!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // وصف المنتج
                  Text(
                    productModel.description!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      height: 1.2,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 6),

                  // زر الإضافة إلى السلة
                  if (productModel.isAvailable == 1)
                    AddToCardItem(
                      x: false,
                      id: productModel.id!,
                      inCart: productModel.inCart??false,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }
}