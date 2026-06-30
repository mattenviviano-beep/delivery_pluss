import 'package:cached_network_image/cached_network_image.dart';
import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/admin/goals/controller/goals_controller.dart';
import 'package:delivery_plus/presentation/admin/goals/model/goals_model.dart';
import 'package:delivery_plus/presentation/admin/goals/screen/user_with_gift_screen.dart';
import 'package:delivery_plus/widgets/button_widget.dart';
import 'package:delivery_plus/widgets/text_field_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../main.dart';
import '../../../../widgets/custom_image.dart';
import '../../../../widgets/out_line_button.dart';
import '../../gift/screen/gift_users_screen.dart';

class GoalsScreen extends StatelessWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    GoalsController controller = Get.put(GoalsController());
    return Scaffold(
      backgroundColor: AppColors.splash,
      appBar: AppBar(
        backgroundColor: AppColors.secondColor,
        elevation: 4,
        shadowColor: AppColors.blackColor.withOpacity(0.3),
        centerTitle: true,
        title: Text(
          'الأهداف',
          style: TextStyle(
            color: AppColors.whiteColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: AppColors.primaColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: InkWell(
              onTap: () {
                Get.to(UserWithGiftScreen());
              },
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  'الفائزون',
                  style: TextStyle(
                    color: AppColors.secondColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          dialogForGoals(context, controller);
        },
        backgroundColor: AppColors.primaColor,
        foregroundColor: AppColors.secondColor,
        elevation: 4,
        child: const Icon(Icons.add, size: 28),
      ),
      body: Obx(() {
        if (controller.waitFetch.value && controller.list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppColors.primaColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'جاري تحميل الأهداف...',
                  style: TextStyle(
                    color: AppColors.secondColor,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        if (controller.list.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.flag_outlined,
                  size: 80,
                  color: AppColors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  'لا توجد أهداف حالياً',
                  style: TextStyle(
                    color: AppColors.secondColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'انقر على زر + لإضافة هدف جديد',
                  style: TextStyle(
                    color: AppColors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          );
        }

        return NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification scrollInfo) {
            if (!controller.waitFetch.value &&
                controller.hasMore &&
                scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
              controller.getAllGoals(page: controller.currentPage.value + 1);
            }
            return false;
          },
          child: RefreshIndicator(
            color: AppColors.primaColor,
            backgroundColor: AppColors.secondColor,
            onRefresh: () async {
              await controller.getAllGoals(page: 1, isRefresh: true);
            },
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.list.length + (controller.hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == controller.list.length) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(
                          color: AppColors.primaColor,
                        ),
                      ),
                    );
                  }

                  final goal = controller.list[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.blackColor.withOpacity(0.1),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: ExpansionTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color:goal.isActive==1? AppColors.thirdColor:AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.flag,
                          color: AppColors.whiteColor,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        goal.name ?? 'بدون اسم',
                        style: TextStyle(
                          color: AppColors.secondColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        "الهدف: ${goal.targetAmount}",
                        style: TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                      ),
                      trailing: SizedBox(
                        width: 108,
                        child: Row(
                          children: [
                            _buildIconButton(
                              icon: Icons.edit,
                              color: AppColors.thirdColor,
                              onPressed: () {
                                dialogForGoals(context, controller, goal: goal);
                              },
                            ),
                            _buildIconButton(
                              icon: Icons.card_giftcard,
                              color: AppColors.primaColor,
                              onPressed: () {
                                Get.to(GiftUsersScreen(id: goal.id!));
                              },
                            ),
                          ],
                        ),
                      ),
                      childrenPadding: const EdgeInsets.all(8),
                      collapsedBackgroundColor: AppColors.whiteColor,
                      backgroundColor: AppColors.splash,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Row(
                            children: [
                              Text(
                                'هدايا الهدف',
                                style: TextStyle(
                                  color: AppColors.secondColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...(goal.gifts?.map((gift) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.grey.withOpacity(0.3),
                            ),
                          ),
                          child: ListTile(
                            leading: gift.imageUrl != null
                                ? SizedBox(
                              width: 40,
                              height: 40,
                                  child: ClipRRect(
                                                                borderRadius: BorderRadius.circular(6),
                                                                child: CustomImage(
                                                                image:   gift.imageUrl!,


                                                                ),
                                                              ),
                                )
                                : Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.splash,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.card_giftcard,
                                color: AppColors.grey,
                              ),
                            ),
                            title: Text(
                              gift.name ?? 'هدية',
                              style: TextStyle(
                                color: AppColors.secondColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'السعر: ${gift.price}',
                                  style: TextStyle(
                                    color: AppColors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  'نسبة الفوز: ${gift.chancePercentage}%',
                                  style: TextStyle(
                                    color: AppColors.thirdColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            trailing: IconButton(
                              onPressed: () {
                                controller.deleteGift(context, gift.id);
                              },
                              icon: Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                                size: 20,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                            visualDensity: const VisualDensity(vertical: -2),
                          ),
                        )) ??
                            [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    'لا توجد هدايا',
                                    style: TextStyle(
                                      color: AppColors.grey,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                              )
                            ]),
                      ],
                    ),
                  );

                },
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, size: 18),
        color: color,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      ),
    );
  }
}
void dialogForGoals(context,GoalsController controller, {GoalsModel? goal}){

  showDialog(
    context: context,
    builder: (context) {
      TextEditingController nameC = TextEditingController();
      TextEditingController targetC = TextEditingController();
      if(goal!=null)
        {
          nameC.text=goal.name!;
          targetC.text=goal.targetAmount!;
        }
      return AlertDialog(
        content: SingleChildScrollView(
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                TextFieldWidget(
                  txt: 'التسمية العامة',
                  preIcon: Icons.description,
                  controller: nameC,
                ), SizedBox(height: 10,),
                TextFieldWidget(
                  txt: 'الهدف',
                  preIcon: Icons.monetization_on_outlined,
                  controller: targetC,
                ),
                SizedBox(height: 10,),
                Obx(() {
                  if (controller.wait.value)
                    return Center(child: CircularProgressIndicator());
                  if(goal!=null)
                    return   Row(children: [ Expanded(
                      child: OutLineButton(text: 'حذف', func: () {
                        controller.deleteGoal(context,goal.id, );
                      }, icn: Icons.delete,),
                    ),SizedBox(width: 5,), Expanded(
                      child: OutLineButton(text: 'تعديل', func: () {
                        controller.updateGoal(context,goal.id, name: nameC.text,
                            targetAmount: targetC.text);
                      },  icn: Icons.edit,),
                    )],);
                  else
                  return ButtonWidget(text: 'تم', onTap: () {
                    controller.addGoal(context, name: nameC.text,
                        targetAmount: targetC.text);
                  });
                }),
                SizedBox(height: 10,),
                if(goal!=null)
                  Obx(() {
                    if (controller.waitActive.value)
                      return Center(child: CircularProgressIndicator());

                      return ButtonWidget(text:goal.isActive==0? 'تفعيل':'إلغاء التفعيل', onTap: (){
                        controller.activeGoal(context,id:goal!.id!);
                      });
                  }),

              ],
            ),
          ),
        ),
      );
    },
  );
}