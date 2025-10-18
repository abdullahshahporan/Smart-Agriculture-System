import 'package:flutter/material.dart';
import 'appbar_screen.dart';
import 'button_screens/home_screen.dart';
import 'slider_screen.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';


class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Only show the AppBar if we're not on the Profile screen (index 2)
    final bool showAppBar = _currentIndex != 2;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: AppBarScreen(),
      ),
      drawer: SliderScreen(),
      body: HomeScreen(), // Directly call HomeScreen
    );
  }
}
