import 'package:flutter/material.dart';

import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';

class SchulteBottomTabBar extends StatelessWidget {
  const SchulteBottomTabBar({
    required this.currentIndex,
    required this.onChanged,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final tabs = const [
      _TabItem(Icons.home_rounded, '首页', AppTestKeys.bottomHome),
      _TabItem(Icons.bar_chart_rounded, '记录', AppTestKeys.bottomRecords),
      _TabItem(Icons.person_rounded, '我的', AppTestKeys.bottomProfile),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: softCardDecoration(radius: 24),
          child: Row(
            children: List.generate(tabs.length, (index) {
              final selected = currentIndex == index;
              final item = tabs[index];
              return Expanded(
                child: Semantics(
                  identifier: AppTestKeys.semanticId(item.key),
                  selected: selected,
                  button: true,
                  label: item.label,
                  child: InkWell(
                    key: item.key,
                    onTap: () => onChanged(index),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.alpha(AppColors.primary, 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item.icon,
                            color:
                                selected ? AppColors.primary : AppColors.muted,
                            size: 25,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            style: TextStyle(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.muted,
                              fontSize: 12,
                              fontWeight:
                                  selected ? FontWeight.w900 : FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  const _TabItem(this.icon, this.label, this.key);

  final IconData icon;
  final String label;
  final ValueKey<String> key;
}
