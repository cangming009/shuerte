import 'package:flutter/material.dart';

import '../components/bottom_tab_bar.dart';
import '../components/schulte_scaffold.dart';
import '../models/training_type.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'record_page.dart';

class MainTabsPage extends StatefulWidget {
  const MainTabsPage({
    this.initialIndex = 0,
    this.initialRecordType = TrainingType.number,
    super.key,
  });

  final int initialIndex;
  final TrainingType initialRecordType;

  @override
  State<MainTabsPage> createState() => _MainTabsPageState();
}

class _MainTabsPageState extends State<MainTabsPage> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    return SchulteScaffold(
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
      bottomNavigationBar: SchulteBottomTabBar(
        currentIndex: _currentIndex,
        onChanged: (index) => setState(() => _currentIndex = index),
      ),
      child: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(
            onOpenRecords: () => setState(() => _currentIndex = 1),
          ),
          RecordPage(initialType: widget.initialRecordType),
          const ProfilePage(),
        ],
      ),
    );
  }
}
