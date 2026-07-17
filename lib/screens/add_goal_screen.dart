import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/goal_model.dart';
import '../providers/goals_provider.dart';
import '../utils/app_colors.dart';

/// نموذج إضافة هدف جديد أو تعديل هدف موجود (يُستخدم لكلا الحالتين)
class AddGoalScreen extends StatefulWidget {
  final GoalModel? existingGoal;

  const AddGoalScreen({super.key, this.existingGoal});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _targetController;
  late final TextEditingController _savedController;
  GoalPriority _priority = GoalPriority.medium;
  DateTime? _targetDate;

  bool get isEditing => widget.existingGoal != null;

  @override
  void initState() {
    super.initState();
    final g = widget.existingGoal;
    _titleController = TextEditingController(text: g?.title ?? '');
    _targetController = TextEditingController(text: g != null ? g.targetAmount.toStringAsFixed(0) : '');
    _savedController = TextEditingController(text: g != null ? g.savedAmount.toStringAsFixed(0) : '0');
    _priority = g?.priority ?? GoalPriority.medium;
    _targetDate = g?.targetDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _savedController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now.add(const Duration(days: 180)),
      firstDate: now,
      lastDate: DateTime(now.year + 15),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<GoalsProvider>();

    final title = _titleController.text.trim();
    final target = double.parse(_targetController.text.trim());
    final saved = double.tryParse(_savedController.text.trim()) ?? 0;

    if (isEditing) {
      await provider.updateGoal(
        widget.existingGoal!.id,
        title: title,
        targetAmount: target,
        savedAmount: saved,
        priority: _priority,
        targetDate: _targetDate,
      );
    } else {
      await provider.addGoal(
        title: title,
        targetAmount: target,
        savedAmount: saved,
        priority: _priority,
        targetDate: _targetDate,
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل الهدف' : 'إضافة هدف جديد'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _label('اسم الهدف'),
            TextFormField(
              controller: _titleController,
              decoration: _inputDecoration('مثال: شراء جوال'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'الرجاء إدخال اسم الهدف' : null,
            ),
            const SizedBox(height: 16),
            _label('القيمة المطلوبة (ريال)'),
            TextFormField(
              controller: _targetController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration('0'),
              validator: (v) {
                final val = double.tryParse((v ?? '').trim());
                if (val == null || val <= 0) return 'أدخل قيمة صحيحة أكبر من صفر';
                return null;
              },
            ),
            const SizedBox(height: 16),
            _label('المدخرات الحالية (ريال)'),
            TextFormField(
              controller: _savedController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration('0'),
              validator: (v) {
                final val = double.tryParse((v ?? '').trim());
                if (val == null || val < 0) return 'أدخل قيمة صحيحة';
                return null;
              },
            ),
            const SizedBox(height: 16),
            _label('الأولوية'),
            Row(
              children: GoalPriority.values.map((p) {
                final selected = _priority == p;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(p.label),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppColors.primary),
                      onSelected: (_) => setState(() => _priority = p),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _label('تاريخ مستهدف (اختياري)'),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: _inputDecoration('اختر تاريخاً'),
                child: Text(
                  _targetDate == null
                      ? 'لم يتم التحديد'
                      : '${_targetDate!.year}-${_targetDate!.month.toString().padLeft(2, '0')}-${_targetDate!.day.toString().padLeft(2, '0')}',
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _save,
                child: const Text('حفظ الهدف', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
      );

  InputDecoration _inputDecoration(String hint) => InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      );
}
