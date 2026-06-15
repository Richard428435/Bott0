import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/order_provider.dart';
import '../theme.dart';
import '../models/order.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProv = Provider.of<OrderProvider>(context);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    // Apply text search filtering
    List<Order> filterOrders(List<Order> orderList) {
      if (_searchQuery.isEmpty) return orderList;
      return orderList.where((o) =>
          (o.orderNumber != null && o.orderNumber!.toLowerCase().contains(_searchQuery)) ||
          (o.customerName != null && o.customerName!.toLowerCase().contains(_searchQuery)) ||
          (o.customerMobile != null && o.customerMobile!.contains(_searchQuery))
      ).toList();
    }

    final pendingFiltered = filterOrders(orderProv.pendingOrders);
    final readyFiltered = filterOrders(orderProv.readyOrders);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Search Bar Input
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search order number or customer...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.primaryGold),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
            ),
            onChanged: (val) {
              setState(() {
                _searchQuery = val.toLowerCase();
              });
            },
          ),
        ),

        // 2. Tab Bar Header
        TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'PENDING (${pendingFiltered.length})'),
            Tab(text: 'READY (${readyFiltered.length})'),
          ],
        ),

        // 3. Tab Views Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildOrderList(pendingFiltered, currencyFormat),
              _buildOrderList(readyFiltered, currencyFormat),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOrderList(List<Order> orderList, NumberFormat format) {
    if (orderList.isEmpty) {
      return const Center(child: Text('No orders found matching criteria.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: orderList.length,
      itemBuilder: (context, idx) {
        final order = orderList[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.orderNumber ?? 'Order ID: ${order.id.substring(0, 8)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryGold),
                ),
                Text(
                  format.format(order.total),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppTheme.accentOrange),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      order.orderType == 'Dine In' ? Icons.restaurant : Icons.takeout_dining,
                      size: 16,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${order.orderType} • ${DateFormat('hh:mm a').format(order.createdAt)}',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  order.items.map((item) => '${item.itemName} x${item.quantity}').join(', '),
                  style: const TextStyle(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(
                      label: Text(
                        order.status.toUpperCase(),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      backgroundColor: order.status == 'pending' 
                          ? AppTheme.statusPending.withOpacity(0.3)
                          : AppTheme.statusReady.withOpacity(0.3),
                      side: BorderSide(
                        color: order.status == 'pending' ? AppTheme.statusPending : AppTheme.statusReady,
                        width: 1,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    if (!order.synced)
                      const Row(
                        children: [
                          Icon(Icons.sync_problem, color: AppTheme.statusPending, size: 16),
                          SizedBox(width: 4),
                          Text('Unsynced', style: TextStyle(color: AppTheme.statusPending, fontSize: 11)),
                        ],
                      ),
                  ],
                )
              ],
            ),
            onTap: () => _showOrderDetailDialog(context, order, format),
          ),
        );
      },
    );
  }

  // Visual dialog modal representing custom billing receipt
  void _showOrderDetailDialog(BuildContext context, Order order, NumberFormat format) {
    showDialog(
      context: context,
      builder: (context) {
        final orderProv = Provider.of<OrderProvider>(context, listen: false);
        return Dialog(
          backgroundColor: AppTheme.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppTheme.primaryGold, width: 1.5),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title Block
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.orderNumber ?? 'INVOICE',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.print, color: AppTheme.primaryGold),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Printing receipt...')),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      )
                    ],
                  ),
                  const Divider(color: Colors.grey, height: 20),

                  // Metadata Info
                  _buildInvoiceRow('Order Type:', order.orderType),
                  _buildInvoiceRow('Order Time:', DateFormat('dd MMM yyyy, hh:mm a').format(order.createdAt)),
                  _buildInvoiceRow('Customer:', order.customerName ?? 'Walk-in Customer'),
                  _buildInvoiceRow('Mobile:', order.customerMobile ?? '-'),
                  const SizedBox(height: 16),

                  // Invoice Line Items Headers
                  const Text('ITEMS LIST', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold, fontSize: 13)),
                  const SizedBox(height: 8),
                  const Row(
                    children: [
                      Expanded(flex: 3, child: Text('Item & Extras', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                      Expanded(flex: 1, child: Text('Qty', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center)),
                      Expanded(flex: 1, child: Text('Price', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.right)),
                    ],
                  ),
                  const Divider(color: Colors.grey),
                  
                  // Invoice Line Items Rows
                  ...order.items.map((item) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.itemName ?? 'MenuItem', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              if (item.extras.isNotEmpty)
                                Text(
                                  '+ ${item.extras.map((e) => e.name).join(', ')}',
                                  style: const TextStyle(fontSize: 11, color: AppTheme.accentOrange),
                                ),
                              if (item.specialInstructions.isNotEmpty)
                                Text(
                                  'Instructions: "${item.specialInstructions}"',
                                  style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text('${item.quantity}', style: const TextStyle(fontSize: 13), textAlign: TextAlign.center),
                        ),
                        Expanded(
                          flex: 1,
                          child: Text(format.format(item.total), style: const TextStyle(fontSize: 13), textAlign: TextAlign.right),
                        ),
                      ],
                    ),
                  )),
                  const Divider(color: Colors.grey),

                  // Financial calculations block
                  _buildFinanceRow('Subtotal:', format.format(order.subtotal)),
                  _buildFinanceRow('Discount:', '- ${format.format(order.discount)}'),
                  const Divider(color: Colors.grey, thickness: 1.5),
                  _buildFinanceRow(
                    'Total Invoice:', 
                    format.format(order.total),
                    isBold: true,
                    valueColor: AppTheme.primaryGold
                  ),
                  const SizedBox(height: 24),

                  // Action Button Options
                  Row(
                    children: [
                      if (order.status == 'pending') ...[
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await orderProv.updateStatus(order.id, 'ready');
                              if (context.mounted) Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusReady),
                            child: const Text('MARK READY', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ] else if (order.status == 'ready') ...[
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await orderProv.updateStatus(order.id, 'completed');
                              if (context.mounted) Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                            child: const Text('MARK COMPLETED', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                      if (order.status != 'completed' && order.status != 'cancelled') ...[
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () async {
                            await orderProv.updateStatus(order.id, 'cancelled');
                            if (context.mounted) Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.statusCancelled,
                            side: const BorderSide(color: AppTheme.statusCancelled),
                          ),
                          child: const Text('CANCEL ORDER'),
                        ),
                      ]
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInvoiceRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildFinanceRow(String label, String value, {bool isBold = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 14 : 12,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? Colors.white : AppTheme.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isBold ? 16 : 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: valueColor ?? Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
