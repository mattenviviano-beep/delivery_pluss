import 'package:delivery_plus/core/cache_helper.dart';
import 'package:flutter/material.dart';
import 'package:delivery_plus/presentation/auth/screens/login_screens.dart';
import 'package:lottie/lottie.dart';

import 'core/colors.dart';

class OnboardingScreens extends StatefulWidget {
  @override
  _OnboardingScreensState createState() => _OnboardingScreensState();
}

class _OnboardingScreensState extends State<OnboardingScreens> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: _currentPage < 2
                    ? TextButton(
                  onPressed: () {
                    _goToLogin();
                  },
                  child: Text(
                    'تخطي',
                    style: TextStyle(
                      color: AppColors.secondColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                    : SizedBox(height: 50,),
              ),
            ),

            // PageView
            Expanded(
              flex: 4,
              child: PageView(
                controller: _pageController,
                onPageChanged: (int page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                children: [
                  _buildOnboardingPage(
                    image: 'assets/images/3.json', // سيتم استبدالها
                    title: 'توصيل سريع وآمن',
                    subtitle: 'نوصل طلباتك في أسرع وقت مع أعلى معايير الجودة والأمان',
                  ),
                  _buildOnboardingPage(
                    image: 'assets/images/1.json', // سيتم استبدالها
                    title: 'تتبع مباشر',
                    subtitle: 'تابع طلباتك خطوة بخطوة من المطعم حتى عتبة منزلك',
                  ),
                  _buildOnboardingPage(
                    image: 'assets/images/2.json', // سيتم استبدالها
                    title: 'ابدأ رحلتك معنا',
                    subtitle: 'انضم إلى آلاف العملاء الذين يثقون بخدماتنا المتميزة',
                  ),
                ],
              ),
            ),

            // Indicators and Next Button
            Expanded(
              flex: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                child: Column(
                  children: [
                    // Page Indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        return AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          margin: EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? AppColors.primaColor
                                : AppColors.grey.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),

                    Spacer(),

                    // Next/Get Started Button
                    Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaColor,
                            AppColors.thirdColor,
                          ],
                          begin: Alignment.centerRight,
                          end: Alignment.centerLeft,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaColor.withOpacity(0.3),
                            blurRadius: 15,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            if (_currentPage < 2) {
                              _pageController.nextPage(
                                duration: Duration(milliseconds: 500),
                                curve: Curves.ease,
                              );
                            } else {
                              _goToLogin();
                            }
                          },
                          child: Center(
                            child: Text(
                              _currentPage < 2 ? 'التالي' : 'ابدأ الآن',
                              style: TextStyle(
                                color: AppColors.whiteColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOnboardingPage({
    required String image,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image Container with professional design
          Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppColors.primaColor.withOpacity(0.1),
                  AppColors.thirdColor.withOpacity(0.1),
                ],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.whiteColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 20,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 240,
                    height: 240,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaColor.withOpacity(0.05),
                          AppColors.thirdColor.withOpacity(0.05),
                        ],
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: AppColors.splash,
                          // هذه المساحة للصورة - سيتم استبدالها بالصورة الفعلية
                        ),
                        child: Lottie.asset(image),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 60),

          // Title
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.secondColor,
              height: 1.3,
            ),
          ),

          SizedBox(height: 20),

          // Subtitle
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.grey,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  void _goToLogin() {
    CacheHelper.saveData(key: 'onboarding', value: true);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreens()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}