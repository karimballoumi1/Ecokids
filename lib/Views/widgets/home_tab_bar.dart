import 'package:flutter/material.dart';

class HomeTabBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeTabBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabBar(
      isScrollable: true,
      tabs: [
        Tab(text: 'Home', icon: Icon(Icons.home)),
        Tab(text: 'Scan', icon: Icon(Icons.document_scanner)),
        Tab(text: 'AI Chat', icon: Icon(Icons.smart_toy)),
        Tab(text: 'Shorts Nature', icon: Icon(Icons.movie_creation)),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kTextTabBarHeight);
}
