import 'package:flutter/material.dart';
import 'appbar_screen.dart';
import 'button_screens/control_screen.dart';
import 'button_screens/home_screen.dart';
import 'button_screens/profile_screen.dart';
import 'slider_screen.dart';
import 'main_bottom_nav_bar_screen.dart';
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

    return NotificationListener<BottomNavIndexNotification>(
      onNotification: (notification) {
        // Handle navigation requests from child button_screens
        setState(() {
          _currentIndex = notification.index;
        });
        _pageController.animateToPage(
          notification.index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
        return true;
      },
      child: Scaffold(
        appBar: showAppBar
            ? PreferredSize(
                preferredSize: const Size.fromHeight(80),
                child: AppBarScreen(),
              )
            : null,
        drawer: SliderScreen(),
        body: PageView(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          physics: const NeverScrollableScrollPhysics(), // Prevents accidental swiping
          children: [
            HomeScreen(),
            ControlScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: MainBottomNavBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
        ),
      ),
    );
  }
}
