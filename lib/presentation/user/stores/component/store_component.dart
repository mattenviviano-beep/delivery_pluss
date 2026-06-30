import 'package:flutter/material.dart';

import '../../../../core/colors.dart';
import '../../../../widgets/custom_image.dart';
import '../../../admin/store/model/store_model.dart';

class StoreComponent1 extends StatelessWidget {
  const StoreComponent1({super.key, required this.store});

  final StoreModel store;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'store-${store.id}',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 10,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة المتجر
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: SizedBox(
                  // height: 140,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      // صورة المتجر
                      CustomImage(image: store.imageUrl!),

                      // شريط الحالة العلوي (اختياري)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'مفتوح',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // معلومات المتجر
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // اسم المتجر
                  Text(
                    store.name!,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 8),

                  // التصنيفات
                  if (store.categories != null && store.categories!.isNotEmpty)
                    _buildCategoriesRow(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // بناء صف التصنيفات مع تحديد العدد الأقصى
  Widget _buildCategoriesRow() {
    final displayedCategories = store.categories!.take(2).toList();
    final extraCount = store.categories!.length - displayedCategories.length;

    return Wrap(
      spacing: 6,
      children: [
        for (final category in displayedCategories)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaColor.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Text(
              category.name!,
              style: TextStyle(
                color: AppColors.primaColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),

        // عدد التصنيفات الإضافية إن وجدت
        if (extraCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '+$extraCount',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}