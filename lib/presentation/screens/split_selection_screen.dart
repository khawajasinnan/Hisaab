import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/group_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

/// Screen for selecting how to split an expense
class SplitSelectionScreen extends StatefulWidget {
  final List<GroupMemberModel> members;
  final Map<String, String> memberNames;
  final double totalAmount;
  final String? initialSplitType;
  final Map<String, double>? initialSplits;

  const SplitSelectionScreen({
    super.key,
    required this.members,
    required this.memberNames,
    required this.totalAmount,
    this.initialSplitType,
    this.initialSplits,
  });

  @override
  State<SplitSelectionScreen> createState() => _SplitSelectionScreenState();
}

class _SplitSelectionScreenState extends State<SplitSelectionScreen> {
  String _splitType = 'equal';
  Map<String, TextEditingController> _amountControllers = {};
  Map<String, double> _customAmounts = {};

  @override
  void initState() {
    super.initState();
    _splitType = widget.initialSplitType ?? 'equal';
    
    // Initialize controllers for custom split
    for (final member in widget.members) {
      final initialAmount = widget.initialSplits?[member.userId] ?? 
                           (widget.totalAmount / widget.members.length);
      _amountControllers[member.userId] = TextEditingController(
        text: initialAmount.toStringAsFixed(2),
      );
      _customAmounts[member.userId] = initialAmount;
    }
  }

  @override
  void dispose() {
    for (final controller in _amountControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  double get _totalAllocated {
    if (_splitType == 'equal') {
      return widget.totalAmount;
    }
    return _customAmounts.values.fold(0.0, (sum, amount) => sum + amount);
  }

  double get _remaining {
    return widget.totalAmount - _totalAllocated;
  }

  bool get _isValid {
    return (_remaining.abs() < 0.01); // Allow small floating point differences
  }

  void _updateCustomAmount(String userId, String value) {
    final amount = double.tryParse(value) ?? 0.0;
    setState(() {
      _customAmounts[userId] = amount;
    });
  }

  void _saveSplit() {
    if (!_isValid && _splitType == 'custom') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Split amounts must equal ${CurrencyFormatter.format(widget.totalAmount)}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Map<String, double> splits;
    if (_splitType == 'equal') {
      final equalAmount = widget.totalAmount / widget.members.length;
      splits = {
        for (final member in widget.members)
          member.userId: equalAmount,
      };
    } else {
      splits = Map.from(_customAmounts);
    }

    Navigator.pop(context, {
      'splitType': _splitType,
      'splits': splits,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Split Expense'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacing24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Total amount display
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacing16),
                child: Column(
                  children: [
                    Text(
                      'Total Amount',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: AppConstants.spacing8),
                    Text(
                      CurrencyFormatter.format(widget.totalAmount),
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacing24),

            // Split type selector
            Text(
              'Split Method',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppConstants.spacing12),
            
            Row(
              children: [
                Expanded(
                  child: _buildSplitTypeCard(
                    'Equal',
                    'Split equally among ${widget.members.length} members',
                    Icons.people,
                    'equal',
                  ),
                ),
                const SizedBox(width: AppConstants.spacing12),
                Expanded(
                  child: _buildSplitTypeCard(
                    'Custom',
                    'Enter custom amounts',
                    Icons.edit,
                    'custom',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacing24),

            // Member list
            Text(
              _splitType == 'equal' ? 'Split Breakdown' : 'Enter Amounts',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppConstants.spacing12),

            ...widget.members.map((member) {
              final name = widget.memberNames[member.userId] ?? 'Unknown';
              final amount = _splitType == 'equal'
                  ? widget.totalAmount / widget.members.length
                  : _customAmounts[member.userId] ?? 0.0;

              return Card(
                margin: const EdgeInsets.only(bottom: AppConstants.spacing12),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacing12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primaryPurple.withOpacity(0.1),
                        child: Text(
                          name[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            if (member.isAdmin)
                              const Text(
                                'Admin',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacing8),
                      if (_splitType == 'equal')
                        Text(
                          CurrencyFormatter.format(amount),
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.primaryPurple,
                                fontWeight: FontWeight.bold,
                              ),
                        )
                      else
                        SizedBox(
                          width: 120,
                          child: CustomTextField(
                            controller: _amountControllers[member.userId]!,
                            label: 'Amount',
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.attach_money,
                            onChanged: (value) => _updateCustomAmount(member.userId, value),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),

            // Summary for custom split
            if (_splitType == 'custom') ...[
              const SizedBox(height: AppConstants.spacing16),
              Card(
                color: _isValid 
                    ? Colors.green.withOpacity(0.1) 
                    : Colors.red.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacing16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total Allocated:'),
                          Text(
                            CurrencyFormatter.format(_totalAllocated),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isValid ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacing8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Remaining:'),
                          Text(
                            CurrencyFormatter.format(_remaining.abs()),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _isValid ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      if (!_isValid) ...[
                        const SizedBox(height: AppConstants.spacing8),
                        Row(
                          children: [
                            const Icon(Icons.error, color: Colors.red, size: 16),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                _remaining > 0 
                                    ? 'Add ${CurrencyFormatter.format(_remaining)} more'
                                    : 'Reduce by ${CurrencyFormatter.format(_remaining.abs())}',
                                style: const TextStyle(color: Colors.red, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppConstants.spacing24),
            CustomButton(
              text: 'Save Split',
              onPressed: _saveSplit,
              icon: Icons.check,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitTypeCard(
    String title,
    String subtitle,
    IconData icon,
    String value,
  ) {
    final isSelected = _splitType == value;
    return InkWell(
      onTap: () => setState(() => _splitType = value),
      borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacing16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryPurple.withOpacity(0.1)
              : Colors.transparent,
          border: Border.all(
            color: isSelected ? AppColors.primaryPurple : AppColors.textSecondary,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primaryPurple : AppColors.textSecondary,
              size: 32,
            ),
            const SizedBox(height: AppConstants.spacing8),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? AppColors.primaryPurple : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppConstants.spacing4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
