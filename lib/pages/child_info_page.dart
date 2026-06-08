import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/app_header.dart';
import '../components/buttons.dart';
import '../components/schulte_scaffold.dart';
import '../components/soft_card.dart';
import '../theme/app_theme.dart';

class ChildInfoPage extends StatefulWidget {
  const ChildInfoPage({super.key});

  @override
  State<ChildInfoPage> createState() => _ChildInfoPageState();
}

class _ChildInfoPageState extends State<ChildInfoPage> {
  late final TextEditingController _nicknameController;
  int _age = 8;

  @override
  void initState() {
    super.initState();
    _nicknameController = TextEditingController(text: '小星星');
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SchulteScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            title: '孩子信息',
            subtitle: '完善信息，生成个性化训练节奏',
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 24),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 106,
                    height: 106,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(36),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Image.asset(AppAssets.astronaut),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  '昵称',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nicknameController,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.pageTop,
                    hintText: '请输入昵称',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  '年龄',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [6, 7, 8, 9, 10, 11, 12].map((age) {
                    final selected = _age == age;
                    return ChoiceChip(
                      selected: selected,
                      label: Text('$age岁'),
                      onSelected: (_) => setState(() => _age = age),
                      selectedColor: AppColors.primary,
                      backgroundColor: AppColors.pageTop,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.ink,
                        fontWeight: FontWeight.w900,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                        side: BorderSide(
                          color:
                              selected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            label: '保存并继续',
            icon: Icons.check_rounded,
            onPressed: () {
              final name = _nicknameController.text.trim();
              AppStateScope.of(context).updateProfile(
                nickname: name.isEmpty ? '小星星' : name,
                age: _age,
              );
              Navigator.pushNamed(context, '/baseline-intro');
            },
          ),
        ],
      ),
    );
  }
}
