import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/colors.dart';
import '../../../../main.dart';
import '../../../../widgets/custom_image.dart';

class GoalsUserScreen extends StatefulWidget {
  const GoalsUserScreen({super.key});

  @override
  State<GoalsUserScreen> createState() => _GoalsUserScreenState();
}

class _GoalsUserScreenState extends State<GoalsUserScreen> {
  List goals = [];
  bool isLoading = true;
  bool hasMore = true;
  int currentPage = 1;

  final String baseUrl = "https://deliveryplus1.com/api/active-goals";

  @override
  void initState() {
    super.initState();
    fetchGoals();
  }

  Future<void> fetchGoals({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        currentPage = 1;
        goals.clear();
        hasMore = true;
      });
    }

    if (!hasMore) return;

    final url = Uri.parse("$baseUrl?page=$currentPage");
    final response = await http.get(url,headers: {   'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      'Authorization':
      'Bearer $token'});

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      final List newGoals = decoded['data']['data'];

      setState(() {
        goals.addAll(newGoals);
        currentPage++;
        hasMore = decoded['data']['next_page_url'] != null;
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("الأهداف"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : goals.isEmpty
          ? const Center(child: Text("لا توجد أهداف حالياً"))
          : NotificationListener<ScrollNotification>(
        onNotification: (scrollInfo) {
          if (!isLoading &&
              hasMore &&
              scrollInfo.metrics.pixels ==
                  scrollInfo.metrics.maxScrollExtent) {
            fetchGoals();
          }
          return false;
        },
        child: RefreshIndicator(
          onRefresh: () => fetchGoals(isRefresh: true),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: goals.length + (hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == goals.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
            
                final goal = goals[index];
                final gifts = goal['gifts'] ?? [];
            
                return Card(
                  elevation: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ExpansionTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primaColor,
                      child: Icon(Icons.flag, color: Colors.white),
                    ),
                    title: Text(
                      goal['name'] ?? "بدون اسم",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Text(
                      "الهدف: ${goal['target_amount']}",
                      style: const TextStyle(color: Colors.grey),
                    ),
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          "🎁 الهدايا:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaColor,
                          ),
                        ),
                      ),
                      ...gifts.map((gift) {
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              height: 40,width: 40,
                              child: CustomImage(image:  gift['image_url'] ?? '',
                                                         ),
                            ),
                          ),
                          title: Text(gift['name'] ?? 'هدية'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("السعر: ${gift['price']}"),
                              Text("نسبة الفوز: ${gift['chance_percentage']}%"),
                            ],
                          ),
                        );
                      }).toList(),
                      if (gifts.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            "لا توجد هدايا لهذا الهدف.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      const SizedBox(height: 8),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
