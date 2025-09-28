import 'package:flutter/material.dart';

class Responsive {
  static const double tablet = 900; // width >= 900 considered tablet layout
  static bool isTablet(BuildContext context) => MediaQuery.of(context).size.width >= tablet;
}
