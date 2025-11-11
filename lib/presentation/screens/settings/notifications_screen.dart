import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _orderNotifications = true;
  bool _paymentNotifications = true;
  bool _inventoryAlerts = false;
  bool _dailyReports = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _smsNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionTitle(title: 'Notification Types'),
          _NotificationTile(
            icon: Icons.shopping_bag,
            title: 'Order Notifications',
            subtitle: 'Get notified about new orders',
            value: _orderNotifications,
            onChanged: (val) => setState(() => _orderNotifications = val),
          ),
          _NotificationTile(
            icon: Icons.payment,
            title: 'Payment Notifications',
            subtitle: 'Payment confirmations and refunds',
            value: _paymentNotifications,
            onChanged: (val) => setState(() => _paymentNotifications = val),
          ),
          _NotificationTile(
            icon: Icons.inventory,
            title: 'Inventory Alerts',
            subtitle: 'Low stock and expiry warnings',
            value: _inventoryAlerts,
            onChanged: (val) => setState(() => _inventoryAlerts = val),
          ),
          _NotificationTile(
            icon: Icons.bar_chart,
            title: 'Daily Reports',
            subtitle: 'Daily sales summary email',
            value: _dailyReports,
            onChanged: (val) => setState(() => _dailyReports = val),
          ),
          
          const SizedBox(height: 24),
          _SectionTitle(title: 'Delivery Channels'),
          
          _NotificationTile(
            icon: Icons.email,
            title: 'Email Notifications',
            subtitle: 'Receive updates via email',
            value: _emailNotifications,
            onChanged: (val) => setState(() => _emailNotifications = val),
          ),
          _NotificationTile(
            icon: Icons.notifications_active,
            title: 'Push Notifications',
            subtitle: 'Mobile app push alerts',
            value: _pushNotifications,
            onChanged: (val) => setState(() => _pushNotifications = val),
          ),
          _NotificationTile(
            icon: Icons.sms,
            title: 'SMS Notifications',
            subtitle: 'Urgent alerts via SMS',
            value: _smsNotifications,
            onChanged: (val) => setState(() => _smsNotifications = val),
          ),
          
          const SizedBox(height: 24),
          
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notification settings saved!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: const Text('Save Preferences'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final Function(bool) onChanged;

  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primary,
        ),
      ),
    );
  }
}
