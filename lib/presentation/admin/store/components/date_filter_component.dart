import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

Widget buildDateText(DateTime? date) {
  if (date == null) return const Text("اختر التاريخ");

  return Text(DateFormat('yyyy/MM/dd').format(date));
}