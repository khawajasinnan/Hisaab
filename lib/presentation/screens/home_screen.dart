import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/config/supabase_config.dart';
import 'login_screen.dart';

/// Home screen shown after successful login
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    try {
      await SupabaseConfig.auth.signOut();
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logout failed: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = SupabaseConfig.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('HISAB'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacing24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Success Icon
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  gradient: AppColors.successGradient,
                  borderRadius: BorderRadius.circular(AppConstants.radiusXLarge),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.success.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  size: 60,
                  color: AppColors.textOnDark,
                ),
              ),
              
              const SizedBox(height: AppConstants.spacing32),
              
              // Welcome Message
              Text(
                'Welcome to HISAB!',
                style: Theme.of(context).textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: AppConstants.spacing16),
              
              // User Email
              if (user?.email != null) ...[
                Text(
                  user!.email!,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.primaryPurple,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppConstants.spacing8),
              ],
              
              Text(
                'You are successfully logged in!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: AppConstants.spacing48),
              
              // Feature Cards
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spacing24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.construction,
                        size: AppConstants.iconXLarge,
                        color: AppColors.primaryPurple,
                      ),
                      const SizedBox(height: AppConstants.spacing16),
                      Text(
                        'Features Coming Soon',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppConstants.spacing8),
                      Text(
                        'Expense management, group creation, balance tracking, and settlement features are under development.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: AppConstants.spacing24),
              
              // Quick Info
              Wrap(
                spacing: AppConstants.spacing16,
                runSpacing: AppConstants.spacing16,
                alignment: WrapAlignment.center,
                children: [
                  _buildInfoChip(
                    context,
                    Icons.groups,
                    'Create Groups',
                  ),
                  _buildInfoChip(
                    context,
                    Icons.receipt_long,
                    'Track Expenses',
                  ),
                  _buildInfoChip(
                    context,
                    Icons.account_balance_wallet,
                    'Settle Balances',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacing16,
        vertical: AppConstants.spacing8,
      ),
      decoration: BoxDecoration(
        color: AppColors.darkSurface,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        border: Border.all(
          color: AppColors.glassBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppConstants.iconSmall, color: AppColors.primaryPurple),
          const SizedBox(width: AppConstants.spacing8),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
