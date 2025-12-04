import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/payment_gateway_service.dart';

class PaymentGatewaysScreen extends StatefulWidget {
  const PaymentGatewaysScreen({Key? key}) : super(key: key);

  @override
  State<PaymentGatewaysScreen> createState() => _PaymentGatewaysScreenState();
}

class _PaymentGatewaysScreenState extends State<PaymentGatewaysScreen> {
  final _paymentGatewayService = PaymentGatewayService();
  List<PaymentGatewayDto> _gateways = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadGateways();
  }

  Future<void> _loadGateways() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final gateways = await _paymentGatewayService.getPaymentGateways();
      setState(() {
        _gateways = gateways;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load payment gateways: ${e.toString()}';
      });
    }
  }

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
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: AppColors.error),
                      SizedBox(height: 16),
                      Text(_errorMessage!, style: TextStyle(color: AppColors.error)),
                      SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadGateways,
                        icon: Icon(Icons.refresh),
                        label: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _gateways.length,
        itemBuilder: (context, index) {
          final gateway = _gateways[index];
          return _PaymentGatewayCard(
            gateway: gateway,
            onToggle: (value) async {
              try {
                await _paymentGatewayService.toggleGateway(gateway.id, value);
                await _loadGateways(); // Reload to get updated state
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${gateway.name} ${value ? "enabled" : "disabled"}'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update gateway: ${e.toString()}'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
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

  void _showConfigDialog(PaymentGatewayDto gateway) {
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
              try {
                final request = UpdateGatewayConfigRequest(
                  apiKey: apiKeyController.text,
                  apiSecret: apiSecretController.text,
                );
                
                await _paymentGatewayService.updateGatewayConfig(gateway.id, request);
                await _loadGateways(); // Reload to get updated state

                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${gateway.name} configured successfully!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                Navigator.pop(context);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to configure: ${e.toString()}'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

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

// Helper function to map gateway type to icon
IconData _getGatewayIcon(String type) {
  switch (type.toLowerCase()) {
    case 'razorpay':
      return Icons.payment;
    case 'stripe':
      return Icons.credit_card;
    case 'paytm':
      return Icons.account_balance_wallet;
    case 'phonepe':
      return Icons.phone_android;
    default:
      return Icons.payment;
  }
}

// Helper function to get gateway description
String _getGatewayDescription(String type) {
  switch (type.toLowerCase()) {
    case 'razorpay':
      return 'Accept UPI, cards, and net banking';
    case 'stripe':
      return 'International card payments';
    case 'paytm':
      return 'Paytm wallet and UPI';
    case 'phonepe':
      return 'PhonePe payments';
    default:
      return 'Payment gateway';
  }
}

class _PaymentGatewayCard extends StatelessWidget {
  final PaymentGatewayDto gateway;
  final Function(bool) onToggle;
  final VoidCallback onConfigure;

  const _PaymentGatewayCard({
    required this.gateway,
    required this.onToggle,
    required this.onConfigure,
  });

  @override
  Widget build(BuildContext context) {
    final icon = _getGatewayIcon(gateway.type);
    final description = _getGatewayDescription(gateway.type);
    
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
                  icon,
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
                      description,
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
