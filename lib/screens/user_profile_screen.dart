import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/goals_provider.dart';
import '../utils/app_colors.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  late final TextEditingController _incomeController;
  late final TextEditingController _expensesController;
  late final TextEditingController _savingsController;
  double? _resultAvailable;

  @override
  void initState() {
    super.initState();
    final data = context.read<GoalsProvider>().userData;
    _incomeController = TextEditingController(text: data.monthlyIncome == 0 ? '' : data.monthlyIncome.toStringAsFixed(0));
    _expensesController = TextEditingController(text: data.monthlyExpenses == 0 ? '' : data.monthlyExpenses.toStringAsFixed(0));
    _savingsController = TextEditingController(text: data.currentSavings == 0 ? '' : data.currentSavings.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _incomeController.dispose();
    _expensesController.dispose();
    _savingsController.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    final income = double.tryParse(_incomeController.text.trim()) ?? 0;
    final expenses = double.tryParse(_expensesController.text.trim()) ?? 0;
    final savings = double.tryParse(_savingsController.text.trim()) ?? 0;

    await context.read<GoalsProvider>().updateUserData(
          monthlyIncome: income,
          monthlyExpenses: expenses,
          currentSavings: savings,
        );

    setState(() => _resultAvailable = (income - expenses).clamp(0, double.infinity));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('بياناتك المالية'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _label('الدخل الشهري (ريال)'),
          TextField(controller: _incomeController, keyboardType: TextInputType.number, decoration: _dec('0')),
          const SizedBox(height: 16),
          _label('المصاريف الشهرية (ريال)'),
          TextField(controller: _expensesController, keyboardType: TextInputType.number, decoration: _dec('0')),
          const SizedBox(height: 16),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _analyze,
              child: const Text('تحليل', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          if (_resultAvailable != null) ...[
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  const Text('المبلغ المتاح للادخار شهرياً', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('${_resultAvailable!.toStringAsFixed(0)} ريال',
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppColors.success)),
                  const SizedBox(height: 6),
                  const Text('سيتم توزيع هذا المبلغ تلقائياً على أهدافك حسب الأولوية', style: TextStyle(fontSize: 12, color: AppColors.grey)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
      );

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );
}
