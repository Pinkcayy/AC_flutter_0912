import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodels/product_viewmodel.dart';
import 'viewmodels/user_viewmodel.dart';
import 'viewmodels/cart_viewmodel.dart';
import 'views/main_view.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductViewModel()),
        ChangeNotifierProvider(create: (_) => UserViewModel()),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
      ],
      child: MaterialApp(
        title: 'Fake Store App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF8A4AF3),
            primary: const Color(0xFF8A4AF3),
            secondary: const Color(0xFFFFA41B),
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F3FF),
          useMaterial3: true,
        ),
        home: const MainView(),
      ),
    );
  }
}
