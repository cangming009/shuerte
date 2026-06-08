import 'dart:async';

import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/buttons.dart';
import '../components/mascot_art.dart';
import '../components/schulte_scaffold.dart';
import '../testing/app_test_keys.dart';
import 'main_tabs_page.dart';
import '../theme/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _enteringHome = false;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    if (!state.storageReady) {
      return _buildLoading();
    }
    if (state.hasSeenSplash) {
      return const MainTabsPage();
    }

    return _buildFirstRun(state);
  }

  Widget _buildLoading() {
    return SchulteScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Text(
                '儿童舒尔特方格',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 18),
              const Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
              const Spacer(),
              const SizedBox(height: 54),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFirstRun(AppState state) {
    return SchulteScaffold(
      safeArea: false,
      padding: EdgeInsets.zero,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Text(
                '儿童舒尔特方格',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                '专注训练 + 成长量化报告',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 34),
              SizedBox(
                height: 260,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      bottom: 8,
                      width: 230,
                      height: 94,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.alpha(AppColors.purple, 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      top: 26,
                      child: Icon(
                        Icons.star_rounded,
                        color: AppColors.alpha(AppColors.yellow, 0.9),
                        size: 34,
                      ),
                    ),
                    const ChildMascot(size: 220),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _ValuePills(),
              const Spacer(),
              PrimaryButton(
                key: AppTestKeys.splashStart,
                label: '开始体验',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => _enterHome(state, markSeen: true),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _enterHome(
    AppState state, {
    required bool markSeen,
  }) {
    if (_enteringHome || !mounted) {
      return;
    }
    _enteringHome = true;
    if (markSeen) {
      unawaited(state.markSplashSeen());
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/main',
      (route) => false,
    );
  }
}

class _ValuePills extends StatelessWidget {
  const _ValuePills();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: const [
        _ValuePill(icon: Icons.sentiment_satisfied_rounded, label: '圆润友好'),
        _ValuePill(icon: Icons.auto_graph_rounded, label: '成长报告'),
        _ValuePill(icon: Icons.star_rounded, label: '轻量训练'),
      ],
    );
  }
}

class _ValuePill extends StatelessWidget {
  const _ValuePill({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.primary, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
