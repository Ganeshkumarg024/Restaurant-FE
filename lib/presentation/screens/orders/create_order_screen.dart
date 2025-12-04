import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../providers/order_provider.dart';
import '../../providers/menu_provider.dart';
import '../../widgets/common/custom_text_field.dart';
import '../menu/widgets/menu_item_card.dart';
import '../orders/order_summary_screen.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({Key? key}) : super(key: key);

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _tableNumberController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _selectedOrderType = AppConstants.orderDineIn;

  @override
  void initState() {
    super.initState();
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    _tabController = TabController(length: menuProvider.categories.length, vsync: this);
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      menuProvider.loadMenu();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _tableNumberController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final menuProvider = context.watch<MenuProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Order'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Order Type Tabs
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _OrderTypeTab(
                    label: 'Dine-in',
                    isSelected: _selectedOrderType == AppConstants.orderDineIn,
                    onTap: () {
                      setState(() {
                        _selectedOrderType = AppConstants.orderDineIn;
                      });
                      orderProvider.setOrderType(AppConstants.orderDineIn);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _OrderTypeTab(
                    label: 'Takeaway',
                    isSelected: _selectedOrderType == AppConstants.orderTakeaway,
                    onTap: () {
                      setState(() {
                        _selectedOrderType = AppConstants.orderTakeaway;
                      });
                      orderProvider.setOrderType(AppConstants.orderTakeaway);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _OrderTypeTab(
                    label: 'Delivery',
                    isSelected: _selectedOrderType == AppConstants.orderDelivery,
                    onTap: () {
                      setState(() {
                        _selectedOrderType = AppConstants.orderDelivery;
                      });
                      orderProvider.setOrderType(AppConstants.orderDelivery);
                    },
                  ),
                ),
              ],
            ),
          ),

          // Table Number (if Dine-in)
          if (_selectedOrderType == AppConstants.orderDineIn)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Table Number',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomTextField(
                    controller: _tableNumberController,
                    hintText: 'T-12',
                    onChanged: (value) {
                      orderProvider.setTableNumber(value);
                    },
                  ),
                ],
              ),
            ),

          // Search Bar
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: CustomTextField(
              controller: _searchController,
              hintText: 'Search for food or drinks',
              prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
              onChanged: (value) {
                // Implement search functionality
              },
            ),
          ),

          // Category Tabs
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              labelStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              tabs: menuProvider.categories
                  .map((category) => Tab(text: category.name))
                  .toList(),
              onTap: (index) {
                menuProvider.setSelectedCategory(menuProvider.categories[index].id);
              },
            ),
          ),

          // Menu Items
          Expanded(
            child: menuProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: menuProvider.menuItems.length,
                    itemBuilder: (context, index) {
                      final item = menuProvider.menuItems[index];
                      final cartItem = orderProvider.currentOrderItems
                          .where((orderItem) => orderItem.menuItemId == item.id)
                          .firstOrNull;

                      return MenuItemCard(
                        menuItem: item,
                        quantity: cartItem?.quantity ?? 0,
                        onAdd: () => orderProvider.addItem(item),
                        onRemove: () => orderProvider.removeItem(cartItem!.id),
                        onQuantityChanged: (qty) => orderProvider.updateItemQuantity(cartItem!.id, qty),
                      );
                    },
                  ),
          ),

          // Cart Summary
          if (orderProvider.currentOrderItems.isNotEmpty)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      Text(
                        '₹${orderProvider.subtotal.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () {
                          _showDiscountDialog(context, orderProvider);
                        },
                        child: const Text('Add Discount'),
                      ),
                      Text(
                        '₹${orderProvider.discount.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  // Tax row commented out - will be added back with tax settings feature
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //   children: [
                  //     Text(
                  //       'Tax (10%)',
                  //       style: Theme.of(context).textTheme.bodyMedium,
                  //     ),
                  //     Text(
                  //       '₹${orderProvider.taxAmount.toStringAsFixed(2)}',
                  //       style: Theme.of(context).textTheme.bodyMedium,
                  //     ),
                  //   ],
                  // ),
                  const Divider(height: 24),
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
                        '₹${orderProvider.total.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const OrderSummaryScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        'Review Order (${orderProvider.currentOrderItems.length} items)',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showDiscountDialog(BuildContext context, OrderProvider orderProvider) {
    final discountController = TextEditingController(
      text: orderProvider.discount.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Discount'),
        content: CustomTextField(
          controller: discountController,
          hintText: 'Enter discount amount',
          keyboardType: TextInputType.number,
          prefixText: '₹',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final discount = double.tryParse(discountController.text) ?? 0.0;
              orderProvider.setDiscount(discount);
              Navigator.pop(context);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}

class _OrderTypeTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _OrderTypeTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
