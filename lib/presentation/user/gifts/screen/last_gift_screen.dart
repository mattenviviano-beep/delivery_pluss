import 'dart:convert';
import 'package:delivery_plus/core/api_connect.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../main.dart';
import '../../../../widgets/custom_image.dart';
import '../controller/my_gift_controller.dart';
// import 'package:intl/intl.dart';

class LastGiftScreen extends StatefulWidget {
  const LastGiftScreen({super.key});

  @override
  State<LastGiftScreen> createState() => _LastGiftScreenState();
}

class _LastGiftScreenState extends State<LastGiftScreen> {
  LastGiftModel? lastGiftModel;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadMyGifts();
  }

  Future<void> _loadMyGifts() async {
    try {
      final response = await ApiConnect().getData('user/my-gift');
      if (response.statusCode == 200) {
        setState(() {
          lastGiftModel = LastGiftModel.fromJson(jsonDecode(response.body));
          _isLoading = false;
        });
      } else {
        setState(() {
          _hasError = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffefefef),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return _buildLoadingScreen();
    if (_hasError) return _buildErrorScreen();

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverAppBar(
          expandedHeight: 200,
          collapsedHeight: 80,
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child:
                    const Icon(Icons.card_giftcard, color: Colors.white, size: 40),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'هداياي السابقة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (lastGiftModel?.currentPurchase != null)
                    Text(
                      'المشتريات الحالية: ${lastGiftModel!.currentPurchase}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 16,
                      ),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (lastGiftModel?.gifts == null ||
                      lastGiftModel!.gifts!.isEmpty)
                    _buildEmptyState(),
                  if (lastGiftModel?.gifts != null &&
                      lastGiftModel!.gifts!.isNotEmpty)
                    ...lastGiftModel!.gifts!.map(_buildGiftCard),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGiftCard(Gifts gift) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showGiftDetails(gift),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // صورة الهدية
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CustomImage(image: gift.giftImage ?? '',

                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // تفاصيل الهدية
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gift.giftName ?? 'هدية',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (gift.goalName != null)
                        Row(
                          children: [
                            const Icon(Icons.flag,
                                color: Color(0xFF667eea), size: 16),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                gift.goalName!,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (gift.goalTarget != null)
                        Row(
                          children: [
                            const Icon(Icons.track_changes,
                                color: Color(0xFF764ba2), size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'الهدف: ${gift.goalTarget!}',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      if (gift.receivedAt != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today,
                                color: Colors.amber, size: 14),
                            const SizedBox(width: 6),
                            Text(
                              formatDate(gift.receivedAt!),
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios,
                    color: Colors.grey, size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Column(
      children: [
        const SizedBox(height: 100),
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.card_giftcard,
              color: Colors.grey.shade400, size: 50),
        ),
        const SizedBox(height: 24),
        const Text(
          'لا توجد هدايا سابقة',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'استمر في العمل لجمع الهدايا والمكافآت',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _loadMyGifts,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF667eea),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('إعادة المحاولة'),
        ),
      ],
    );
  }

  Widget _buildLoadingScreen() => const Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircularProgressIndicator(color: Color(0xFF667eea)),
        SizedBox(height: 24),
        Text(
          'جاري تحميل الهدايا...',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );

  Widget _buildErrorScreen() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
        const SizedBox(height: 24),
        const Text(
          'حدث خطأ في التحميل',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'تعذر تحميل قائمة الهدايا',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _loadMyGifts,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF667eea),
            foregroundColor: Colors.white,
            padding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('إعادة المحاولة'),
        ),
      ],
    ),
  );



  void _showGiftDetails(Gifts gift) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CustomImage(
                      image: gift.giftImage ?? '',

                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  gift.giftName ?? 'هدية',
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (gift.goalName != null)
                  _buildDetailItem('الهدف', gift.goalName!, Icons.flag),
                if (gift.goalTarget != null)
                  _buildDetailItem('المستهدف', gift.goalTarget!, Icons.update),
                if (gift.receivedAt != null)
                  _buildDetailItem('تاريخ الاستلام',
                      formatDate(gift.receivedAt!), Icons.calendar_today),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF667eea),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('تم'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailItem(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF667eea), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== Models ====================

class LastGiftModel {
  String? message;
  int? currentPurchase;
  List<Gifts>? gifts;

  LastGiftModel({this.message, this.currentPurchase, this.gifts});

  LastGiftModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    currentPurchase = json['current_purchase'];
    if (json['gifts'] != null) {
      gifts = <Gifts>[];
      json['gifts'].forEach((v) {
        gifts!.add(Gifts.fromJson(v));
      });
    }
  }
}

class Gifts {
  int? giftUserId;
  String? giftName;
  String? giftImage;
  String? goalName;
  String? goalTarget;
  String? receivedAt;

  Gifts({
    this.giftUserId,
    this.giftName,
    required this.giftImage,
    this.goalName,
    this.goalTarget,
    this.receivedAt,
  });

  Gifts.fromJson(Map<String, dynamic> json) {
    giftUserId = json['gift_user_id'];
    giftName = json['gift_name'];
    giftImage = json['gift_image'];
    goalName = json['goal_name'];
    goalTarget = json['goal_target'];
    receivedAt = json['received_at'];
  }
}
