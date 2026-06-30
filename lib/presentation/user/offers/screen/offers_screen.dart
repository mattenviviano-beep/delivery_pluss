import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:delivery_plus/core/not_found.dart';
import 'package:delivery_plus/presentation/user/product/components/add_to_card_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:shimmer/shimmer.dart';

import '../../../../core/api_connect.dart';
import '../../../../main.dart';
import '../../../../widgets/custom_image.dart';
import '../../../store/product_management/model/product_management_model.dart';
import '../last_order_model.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  List<LastOrderModel> products = [];
  int currentPage = 1;
  int lastPage = 1;
  bool isLoading = false;
  bool isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchProducts();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200 &&
          !isLoadingMore &&
          currentPage < lastPage) {
        fetchMoreProducts();
      }
    });
  }

  Future<void> fetchProducts({int page = 1}) async {
    setState(() => isLoading = true);

    try {
      final res = await ApiConnect()
          .getData("all-available-products?has_offer=true&page=$page");

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final productsData = body["products"];

        products = (productsData["data"] as List)
            .map((item) => LastOrderModel.fromJson(item))
            .toList();
        setState(() {
          currentPage = productsData["current_page"] ?? page;
          lastPage = productsData["last_page"] ?? 1;

          // تحويل كل عنصر في القائمة إلى LastOrderModel

        });
      } else {
        setState(() {
          products = [];
          currentPage = 1;
          lastPage = 1;
        });
      }
    }  finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> fetchMoreProducts() async {
    if (currentPage >= lastPage) return;

    setState(() => isLoadingMore = true);
    final nextPage = currentPage + 1;

    try {
      final res = await ApiConnect()
          .getData("all-available-products?has_offer=true&page=$nextPage");

      if (res.statusCode == 200) {
        final body = jsonDecode(res.body);
        final data = body["products"];

        setState(() {
          currentPage = data["current_page"] ?? nextPage;
          lastPage = data["last_page"] ?? lastPage;
          products.addAll((data["data"] as List)
              .map((item) => LastOrderModel.fromJson(item))
              .toList());
        });
      }
    } catch (e) {
      // ممكن تضيف لوج هنا
    } finally {
      setState(() => isLoadingMore = false);
    }
  }

  Widget _buildShimmerProductItem() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(
                  3,
                      (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        width: double.infinity,
                        height: index == 0 ? 18 : 14,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  double calculatePriceWithProfit(LastOrderModel product) {
    double basePrice;

    if (product.offer != null && product.offer!.newPrice != null) {
      basePrice = double.tryParse(product.offer!.newPrice!) ?? 0.0;
    } else {
      basePrice = double.tryParse(product.price ?? "0") ?? 0.0;
    }

    double profitPercentage = double.tryParse(product.offer!.profitPercentage! ?? "0") ?? 0.0;

    return basePrice * (1 + profitPercentage / 100);
  }

  /// Luxury Product Item with Offer
  Widget _buildLuxuryOfferProductItem(LastOrderModel product) {
    final hasOffer = product.hasActiveOffer;
    final offer = product.offer;
    final discountPercentage = hasOffer!
        ? (((double.tryParse(offer!.oldPrice ?? "0") ?? 0) -
        (double.tryParse(offer.newPrice ?? "0") ?? 0)) /
        (double.tryParse(offer.oldPrice ?? "0") ?? 1) * 100)
        .round()
        : 0;

    final finalPrice = calculatePriceWithProfit(product);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.15),
            blurRadius: 12,
            spreadRadius: 3,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Row(
            children: [
              // Product Image with Discount Badge
              Stack(
                children: [
                  SizedBox(
                    width: 120,
                    height: 140,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                      child: CustomImage(
                        image:     product.imageUrl ?? "",


                      ),
                    ),
                  ),
                  if (hasOffer)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "$discountPercentage%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 16),

              // Product Details
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name ?? "بدون اسم",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      if (product.description != null &&
                          product.description!.isNotEmpty)
                        Text(
                          product.description!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 10),

                      // Prices
                      if (hasOffer) ...[
                        Row(
                          children: [
                            Text(
                              "${offer!.oldPrice} ",
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "${offer.newPrice} ",
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFE53935),
                              ),
                            ),
                          ],
                        ),
                      ] else
                        Text(
                        "${intl.NumberFormat().format(finalPrice)} ",
    style: const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    color: Colors.green,
    ),
    ),

                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: AddToCardItem(  x: false, id: product.id!, inCart: product.inCart!,),
                      ),
                    ],
                  ),
                ),
              ),

              // Cart Icon

            ],
          ),

          // Luxury Border

        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: ListView.builder(
          itemCount: 6,
          itemBuilder: (context, index) => _buildShimmerProductItem(),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => fetchProducts(page: 1),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: products.isEmpty
            ? const NotFound(txt: 'لا توجد عروض حالياً')
            : ListView.builder(
          controller: _scrollController,
          itemCount: products.length + (isLoadingMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == products.length) {
              return const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFE53935)),
                  ),
                ),
              );
            }
            return _buildLuxuryOfferProductItem(products[index]);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
