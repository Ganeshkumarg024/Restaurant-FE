import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/constants/app_constants.dart';

class PaymentGatewaysScreen extends StatefulWidget {
  const PaymentGatewaysScreen({Key? key}) : super(key: key);

  @override
  State<PaymentGatewaysScreen> createState() => _PaymentGatewaysScreenState();
}

class _PaymentGatewaysScreenState extends State<PaymentGatewaysScreen> {
  final List<PaymentGateway> _gateways = [
    PaymentGateway(
      id: 'razorpay',
      name: 'Razorpay',
      icon: Icons.payment,
      description: 'Accept UPI, cards, and net banking',
      isEnabled: true,
      isConfigured: true,
    ),
    PaymentGateway(
      id: 'stripe',
      name: 'Stripe',
      icon: Icons.credit_card,
      description: 'International card payments',
      isEnabled: false,
      isConfigured: false,
    ),
    PaymentGateway(
      id: 'paytm',
      name: 'Paytm',
      icon: Icons.account_balance_wallet,
      description: 'Paytm wallet and UPI',
      isEnabled: true,
      isConfigured: true,
    ),
    PaymentGateway(
      id: 'phonepe',
      name: 'PhonePe',
      icon: Icons.phone_android,
      description: 'PhonePe payments',
      isEnabled: false,
      isConfigured: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Gateways'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _gateways.length,
        itemBuilder: (context, index) {
          final gateway = _gateways[index];
          return _PaymentGatewayCard(
            gateway: gateway,
            onToggle: (value) async {
              setState(() {
                _gateways[index] = gateway.copyWith(isEnabled: value);
              });
              // Save gateway settings locally
              await _saveGatewaySettings();
            },
            onConfigure: () {
              _showConfigDialog(gateway);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _showAddGatewayDialog();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Gateway'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _showConfigDialog(PaymentGateway gateway) {
    final apiKeyController = TextEditingController();
    final apiSecretController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Configure ${gateway.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: apiKeyController,
              decoration: const InputDecoration(
                labelText: 'API Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: apiSecretController,
              decoration: const InputDecoration(
                labelText: 'API Secret',
                border: OutlineInputBorder(),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Save API credentials locally
              final credentials = {
                'apiKey': apiKeyController.text,
                'apiSecret': apiSecretController.text,
              };
              await StorageService.setObject('${AppConstants.keyPaymentGateways}_${gateway.id}', credentials);

              // Update gateway as configured
              final index = _gateways.indexWhere((g) => g.id == gateway.id);
              if (index != -1) {
                setState(() {
                  _gateways[index] = gateway.copyWith(isConfigured: true);
                });
                await _saveGatewaySettings();
              }

              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${gateway.name} configured successfully!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveGatewaySettings() async {
    final gatewaySettings = <String, dynamic>{};
    for (var gateway in _gateways) {
      gatewaySettings[gateway.id] = {
        'isEnabled': gateway.isEnabled,
        'isConfigured': gateway.isConfigured,
      };
    }

    await StorageService.setObject(AppConstants.keyPaymentGateways, gatewaySettings);
  }

  void _showAddGatewayDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Payment Gateway'),
        content: const Text('Contact support to add more payment gateways.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class PaymentGateway {
  final String id;
  final String name;
  final IconData icon;
  final String description;
  final bool isEnabled;
  final bool isConfigured;

  PaymentGateway({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.isEnabled,
    required this.isConfigured,
  });

  PaymentGateway copyWith({
    String? id,
    String? name,
    IconData? icon,
    String? description,
    bool? isEnabled,
    bool? isConfigured,
  }) {
    return PaymentGateway(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      description: description ?? this.description,
      isEnabled: isEnabled ?? this.isEnabled,
      isConfigured: isConfigured ?? this.isConfigured,
    );
  }
}

class _PaymentGatewayCard extends StatelessWidget {
  final PaymentGateway gateway;
  final Function(bool) onToggle;
  final VoidCallback onConfigure;

  const _PaymentGatewayCard({
    required this.gateway,
    required this.onToggle,
    required this.onConfigure,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        elevation: 2,
        shadowColor: AppColors.shadow,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: gateway.isEnabled
                      ? AppColors.primary.withOpacity(0.1)
                      : AppColors.textSecondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  gateway.icon,
                  color: gateway.isEnabled ? AppColors.primary : AppColors.textSecondary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          gateway.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (gateway.isConfigured)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.success.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Configured',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      gateway.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: onConfigure,
                      icon: const Icon(Icons.settings, size: 16),
                      label: const Text('Configure'),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: gateway.isEnabled,
                onChanged: onToggle,
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
