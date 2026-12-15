import 'package:crayon_assesment/global/colors.dart';
import 'package:crayon_assesment/screen/product_list_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Crayon Assessment',
      theme: ThemeData(
        primaryColor: AppColors.primaryRed,
        scaffoldBackgroundColor: AppColors.whiteColor,
        useMaterial3: true,
      ),
      home: const ProductListScreen(),
    );
  }
}
