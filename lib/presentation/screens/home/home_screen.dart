// lib/presentation/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/order_provider.dart';
import '../../providers/reports_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/common/dashboard_card.dart';
import '../../widgets/common/quick_action_button.dart';
import '../../widgets/common/offline_indicator.dart';
import '../orders/create_order_screen.dart';
import '../reports/reports_screen.dart';
import '../menu/menu_screen.dart';
import '../settings/settings_screen.dart';
import '../orders/orders_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const _HomeContent(),
    const OrdersListScreen(),
    const MenuScreen(),
    const ReportsScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('HomeScreen: initState called, loading dashboard data');
      context.read<DashboardProvider>().loadDashboardData();
      // Note: Other providers load data when their screens are opened
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0
          ? AppBar(
              title: const Text('The Golden Spoon'),
              leading: const Padding(
                padding: EdgeInsets.all(12.0),
                child: Icon(Icons.restaurant, color: AppColors.primary),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.account_circle),
                  onPressed: () {
                    // Navigate to profile
                  },
                ),
              ],
            )
          : null,
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          
          // Reload dashboard data when home tab is selected
          if (index == 0) {
            debugPrint('HomeScreen: Home tab selected, reloading dashboard data');
            context.read<DashboardProvider>().loadDashboardData();
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardProvider>();

    debugPrint('HomeScreen: Building dashboard - Today Sales: ₹${dashboardProvider.todaySales}, Active Orders: ${dashboardProvider.activeOrdersCount}, Pending: ${dashboardProvider.pendingPaymentsCount}');

    return Column(
      children: [
        const OfflineIndicator(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              debugPrint('HomeScreen: Manual refresh triggered');
              await context.read<DashboardProvider>().loadDashboardData();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Error messages
                  if (dashboardProvider.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.error.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: AppColors.error),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Dashboard: ${dashboardProvider.errorMessage}',
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Loading indicator
                  if (dashboardProvider.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 8),
                            Text('Loading dashboard data...', style: TextStyle(color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                    ),

                  // Dashboard Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: DashboardCard(
                          title: "Today's Sales",
                          value: dashboardProvider.isLoading
                              ? 'Loading...'
                              : '₹${dashboardProvider.todaySales.toStringAsFixed(2)}',
                          subtitle: dashboardProvider.todaySales > 0 ? '+15% vs yesterday' : 'No sales yet',
                          subtitleColor: dashboardProvider.todaySales > 0 ? AppColors.success : AppColors.textSecondary,
                          icon: Icons.trending_up,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DashboardCard(
                          title: 'Active Orders',
                          value: dashboardProvider.isLoading
                              ? 'Loading...'
                              : '${dashboardProvider.activeOrdersCount}',
                          subtitle: '${dashboardProvider.activeOrdersCount} orders in progress',
                          subtitleColor: AppColors.textSecondary,
                          icon: Icons.shopping_bag,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Pending Payments Card
                  DashboardCard(
                    title: 'Pending Payments',
                    value: dashboardProvider.isLoading
                        ? 'Loading...'
                        : '${dashboardProvider.pendingPaymentsCount}',
                    subtitle: dashboardProvider.pendingPaymentsCount > 0 ? 'Requires attention' : 'All payments processed',
                    subtitleColor: dashboardProvider.pendingPaymentsCount > 0 ? AppColors.warning : AppColors.success,
                    icon: Icons.pending_actions,
                    isFullWidth: true,
                  ),
                const SizedBox(height: 24),
                // Quick Actions
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: QuickActionButton(
                        icon: Icons.add_circle_outline,
                        label: 'New Order',
                        color: AppColors.primary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CreateOrderScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickActionButton(
                        icon: Icons.bar_chart,
                        label: 'Reports',
                        color: AppColors.primary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ReportsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: QuickActionButton(
                        icon: Icons.restaurant_menu,
                        label: 'Menu',
                        color: AppColors.primary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MenuScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: QuickActionButton(
                        icon: Icons.settings,
                        label: 'Settings',
                        color: AppColors.primary,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            ),
          ),
        ),  // Close the Expanded widget
      ],
    );  // Close the outer Column
  }
}

