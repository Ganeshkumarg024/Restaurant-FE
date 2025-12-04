import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/services/printing_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/models/order_model.dart';
import '../../../data/services/billing_service.dart';
import '../../../data/services/restaurant_service.dart';

class InvoiceScreen extends StatefulWidget {
  final OrderModel order;

  const InvoiceScreen({Key? key, required this.order}) : super(key: key);

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final _restaurantService = RestaurantService();
  String _restaurantName = 'Loading...';
  String _restaurantAddress = '';
  String? _logoUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRestaurantProfile();
  }

  Future<void> _loadRestaurantProfile() async {
    try {
      final profile = await _restaurantService.getRestaurantProfile();
      setState(() {
        _restaurantName = profile.name;
        _restaurantAddress = '${profile.address}, ${profile.city}, ${profile.zipCode}';
        // Load logo from local storage (base64) instead of backend URL
        _logoUrl = StorageService.getString('restaurant_logo');
        _isLoading = false;
      });
    } catch (e) {
      // Use default values if profile loading fails
      setState(() {
        _restaurantName = 'The Golden Spoon';
        _restaurantAddress = 'Restaurant Address';
        _logoUrl = StorageService.getString('restaurant_logo');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Restaurant Header
                  Text(
                    _restaurantName,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _restaurantAddress,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),

                  // Restaurant Logo
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _logoUrl != null
                        ? CachedNetworkImage(
                            imageUrl: _logoUrl!,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            errorWidget: (context, url, error) => const Icon(
                              Icons.restaurant,
                              size: 60,
                              color: AppColors.primary,
                            ),
                          )
                        : const Icon(
                            Icons.restaurant,
                            size: 60,
                            color: AppColors.primary,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _restaurantName,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Invoice Details
                  _InvoiceRow(
                    label: 'Invoice #',
                    value: widget.order.orderNumber,
                  ),
                  _InvoiceRow(
                    label: 'Date',
                    value: Formatters.date(widget.order.createdAt),
                  ),
                  _InvoiceRow(
                    label: 'Time',
                    value: Formatters.time(widget.order.createdAt),
                  ),
                  if (widget.order.tableName != null)
                    _InvoiceRow(
                      label: 'Table #',
                      value: widget.order.tableName!,
                    ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Order Items Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Item',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 40,
                        child: Text(
                          'Qty',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: Text(
                          'Price',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Order Items
                  ...widget.order.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              item.itemName,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          SizedBox(
                            width: 40,
                            child: Text(
                              '${item.quantity}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: Text(
                              Formatters.currency(item.unitPrice),
                              style: Theme.of(context).textTheme.bodyMedium,
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),

                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Totals
                  _InvoiceRow(
                    label: 'Subtotal',
                    value: Formatters.currency(widget.order.subtotal),
                  ),
                  _InvoiceRow(
                    label: 'Tax',
                    value: Formatters.currency(widget.order.taxAmount),
                  ),
                  _InvoiceRow(
                    label: 'Service Charge',
                    value: Formatters.currency(widget.order.serviceCharge),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        Formatters.currency(widget.order.totalAmount),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),
                  const Text(
                    'Thank you for your visit!',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            // Action Buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Thermal Printer Button (57mm POS Roll)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        try {
                          await PrintingService.printThermalInvoice(
                            widget.order,
                            _restaurantName,
                            _restaurantAddress,
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Sending to thermal printer...')),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Print failed: ${e.toString()}')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.print, color: Colors.white),
                      label: const Text(
                        'Print (Thermal 57mm)',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Download PDF Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        try {
                          await PrintingService.downloadInvoice(
                            widget.order,
                            _restaurantName,
                            _restaurantAddress,
                          );
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Invoice PDF ready to download')),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Download failed: ${e.toString()}')),
                            );
                          }
                        }
                      },
                      icon: const Icon(Icons.download, color: AppColors.primary),
                      label: const Text(
                        'Download PDF',
                        style: TextStyle(color: AppColors.primary, fontSize: 16),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: AppColors.primary, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InvoiceRow extends StatelessWidget {
  final String label;
  final String value;

  const _InvoiceRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
