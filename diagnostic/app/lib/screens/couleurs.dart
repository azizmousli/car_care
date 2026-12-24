import 'package:flutter/material.dart';

Color couleurGravite(String g) {
  switch (g) {
    case 'urgent':
      return Colors.red;
    case 'a_surveiller':
      return Colors.orange;
    default:
      return Colors.green;
  }
}