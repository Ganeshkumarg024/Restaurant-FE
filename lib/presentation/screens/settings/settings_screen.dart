import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../menu/categories_screen.dart';
import 'restaurant_profile_screen.dart';
import 'payment_gateways_screen.dart';
import 'tax_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Home / Settings',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    "Manage your restaurant's configuration and preferences.",
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            _SettingsCard(
              icon: Icons.store,
              title: 'Restaurant Profile',
              subtitle: 'Update your business name, address, and contact details.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RestaurantProfileScreen(),
                  ),
                );
              },
            ),
            _SettingsCard(
              icon: Icons.category,
              title: 'Menu Categories',
              subtitle: 'Create, edit, and manage your menu categories.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CategoriesScreen(),
                  ),
                );
              },
            ),
            _SettingsCard(
              icon: Icons.payment,
              title: 'Payment Gateways',
              subtitle: 'Connect and manage your payment processing options.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaymentGatewaysScreen(),
                  ),
                );
              },
            ),
            _SettingsCard(
              icon: Icons.calculate,
              title: 'Tax Settings',
              subtitle: 'Configure tax calculation and percentage.',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TaxSettingsScreen(),
                  ),
                );
              },
            ),
            _SettingsCard(
              icon: Icons.people,
              title: 'User Permissions',
              subtitle: 'Define roles and access levels for your staff.',
              onTap: () {
                // Navigate to user permissions
              },
            ),
            _SettingsCard(
              icon: Icons.notifications,
              title: 'Notifications',
              subtitle: 'Configure email and push notification settings.',
              onTap: () {
                // Navigate to notifications
              },
            ),
            _SettingsCard(
              icon: Icons.receipt_long,
              title: 'Billing & Subscription',
              subtitle: 'Manage your subscription plan and view payment history.',
              onTap: () {
                // Navigate to billing
              },
            ),
            _SettingsCard(
              icon: Icons.api,
              title: 'API & Integrations',
              subtitle: 'Connect with third-party services and manage API keys.',
              onTap: () {
                // Navigate to API settings
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        shadowColor: AppColors.shadow,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
