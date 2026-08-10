import 'package:flutter/material.dart';

class ColorUtils {
  static Color getStatusColor(String status) {
    if (status.contains('جيد')) return Colors.green;
    if (status == 'مفقود') return Colors.red;
    if (status == 'جديد بالكرتون') return Colors.blue;
    if (status.contains('عاطل')) return Colors.orange;
    return Colors.grey;
  }
  
  static Color getStatusBackgroundColor(String status) {
    return getStatusColor(status).withOpacity(0.1);
  }
}
