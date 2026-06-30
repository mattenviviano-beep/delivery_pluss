import 'package:delivery_plus/core/colors.dart';
import 'package:delivery_plus/presentation/admin/user_maneger/controller/users_controller.dart';
import 'package:delivery_plus/presentation/admin/user_maneger/model/users_model.dart';
import 'package:delivery_plus/presentation/admin/user_maneger/screens/add_user_screen.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class UserComponent extends StatelessWidget {
  const UserComponent({
    super.key,
    required this.controller,required this.userModel
  });

  final UserController controller;
final UserModel userModel;
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(5),
      decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
                offset: Offset(0, 3),
                color: AppColors.blackColor.withOpacity(0.25),
                blurRadius: 5)
          ]),
      child: ListTile(
        onTap: (){Get.to(AddUserScreen(userModel: userModel,));},
        leading: Icon(
          (userModel.role == 'admin'
              ? FontAwesomeIcons.crown // 👑 مدير
              : userModel.role == 'user'
              ? FontAwesomeIcons.user // 👤 مستخدم عادي
              : userModel.role == 'coordinator'
              ? FontAwesomeIcons.userTie // 👔 منسّق
              : userModel.role == 'store-owner'
              ? FontAwesomeIcons.store // 🏪 صاحب متجر
              : userModel.role == 'driver'
              ? FontAwesomeIcons.truck // 🚚 سائق
              : Icons.help_outline) as IconData?, // افتراضي لأي نوع غير معروف
          color: AppColors.secondColor,
        ),

        subtitle: Text(userModel.email!,style: TextStyle(color: AppColors.grey),),
        title: Text(userModel.name!,style: TextStyle(fontSize: 18),),
        trailing: IconButton(onPressed: ()async{
          await launch('https://wa.me/${userModel.phoneNumber}'); // فتح رابط WhatsApp

        },
          icon: Icon(

            FontAwesomeIcons.whatsapp as IconData?,
            color: Colors.green,
          ),
        ),
      ),
    );
  }
}