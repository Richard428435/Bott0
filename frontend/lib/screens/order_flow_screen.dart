import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/menu_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../theme.dart';
import '../models/menu_item.dart';
import '../models/order.dart';

class OrderFlowScreen extends StatefulWidget {
  const OrderFlowScreen({super.key});

  @override
  State<OrderFlowScreen> createState() => _OrderFlowScreenState();
}

class _OrderFlowScreenState extends State<OrderFlowScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _discountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuProv = Provider.of<MenuProvider>(context);
    final cartProv = Provider.of<CartProvider>(context);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Funky Branding Header
            _buildBrandingHeader(),
            const SizedBox(height: 20),

            // 1. Customer Details Pane
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withOpacity(0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, color: AppTheme.primaryGold, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Customer Details'.toUpperCase(),
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            hintText: 'Customer Name',
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          onChanged: (val) => cartProv.setCustomerDetails(val, cartProv.customerMobile),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _mobileController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            hintText: 'Mobile Number (Optional)',
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                          onChanged: (val) => cartProv.setCustomerDetails(cartProv.customerName, val),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. Styled Vertical Category Selector cards
            _buildSectionHeader('SELECT ITEM TYPE'),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: menuProv.categories.isEmpty
                  ? const Center(child: Text('Loading categories...'))
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: menuProv.categories.length,
                      itemBuilder: (context, idx) {
                        final cat = menuProv.categories[idx];
                        final isSelected = cat.id == menuProv.selectedCategoryId;
                        return _buildCategoryCard(cat, isSelected, menuProv);
                      },
                    ),
            ),
            const SizedBox(height: 24),

            // 3. Variant Choice details container
            if (cartProv.activeMenuItem != null) ...[
              _buildActiveItemCustomizer(cartProv, currencyFormat)
            ] else ...[
              // Heading based on active category
              _buildSectionHeader(_getVariantSectionHeading(menuProv.selectedCategoryId)),
              const SizedBox(height: 12),
              menuProv.filteredItems.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 36.0),
                      child: Center(child: Text('No menu variants found.')),
                    )
                  : GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.72,
                      ),
                      itemCount: menuProv.filteredItems.length,
                      itemBuilder: (context, idx) {
                        final item = menuProv.filteredItems[idx];
                        return _buildHighFidelityVariantCard(item, cartProv, currencyFormat);
                      },
                    ),
            ],
            const SizedBox(height: 28),

            // 4. Cart List Panel (Pre-checkout Summary)
            if (cartProv.cartItems.isNotEmpty) ...[
              _buildSectionHeader('BILLING CART SUMMARY'),
              const SizedBox(height: 12),
              _buildCartPanel(cartProv, currencyFormat),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildBrandingHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.local_fire_department, color: AppTheme.accentOrange, size: 32),
            const SizedBox(width: 4),
            Text(
              'BOOTTO'.toUpperCase(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'SHAWARMA+'.toUpperCase(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppTheme.primaryGold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '⚡ NEW ORDER ⚡',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppTheme.accentOrange,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryGold,
        letterSpacing: 0.8,
      ),
    );
  }

  String _getVariantSectionHeading(int? categoryId) {
    switch (categoryId) {
      case 2: return 'CHOOSE LAYS TYPE';
      case 4: return 'CHOOSE MUG TYPE';
      default: return 'CHOOSE SHARWARMA TYPE';
    }
  }

  // Categories Selector Card
  Widget _buildCategoryCard(dynamic cat, bool isSelected, MenuProvider menuProv) {
    IconData categoryIcon = Icons.restaurant;
    Color iconBg = Colors.orange.withOpacity(0.15);
    Color iconColor = Colors.orange;

    switch (cat.id) {
      case 1:
        categoryIcon = Icons.wrap_text;
        iconBg = Colors.amber.withOpacity(0.15);
        iconColor = Colors.amber;
        break;
      case 2:
        categoryIcon = Icons.breakfast_dining;
        iconBg = Colors.red.withOpacity(0.15);
        iconColor = Colors.red;
        break;
      case 4:
        categoryIcon = Icons.local_cafe;
        iconBg = Colors.brown.withOpacity(0.15);
        iconColor = Colors.brown;
        break;
      case 3:
        categoryIcon = Icons.flatware;
        iconBg = Colors.teal.withOpacity(0.15);
        iconColor = Colors.teal;
        break;
      case 5:
        categoryIcon = Icons.stars;
        iconBg = AppTheme.primaryGold.withOpacity(0.15);
        iconColor = AppTheme.primaryGold;
        break;
    }

    return GestureDetector(
      onTap: () => menuProv.selectCategory(cat.id),
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppTheme.primaryGold : Colors.grey.withOpacity(0.1),
            width: isSelected ? 2.0 : 1.0,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: iconBg,
              child: Icon(categoryIcon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              cat.name.toString().replaceAll(' Shawarma', '').toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isSelected ? AppTheme.primaryGold : AppTheme.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // Product Grid Card
  Widget _buildHighFidelityVariantCard(MenuItem item, CartProvider cartProv, NumberFormat format) {
    Color cardColor = AppTheme.surface;
    Widget illustration = const Icon(Icons.restaurant, color: Colors.grey);

    // Custom coloring and shape design for bag and cup packages
    if (item.categoryId == 2) {
      // Lays Bag illustration
      Color bagColor = Colors.yellow;
      if (item.name.contains('Spanish')) bagColor = Colors.red;
      if (item.name.contains('Cream')) bagColor = Colors.green;
      if (item.name.contains('Chili')) bagColor = Colors.lightGreen;
      if (item.name.contains('BBQ')) bagColor = Colors.brown;

      illustration = Center(
        child: CustomPaint(
          size: const Size(36, 42),
          painter: LaysBagPainter(bagColor),
        ),
      );
    } else if (item.categoryId == 4) {
      // Mug cup illustration
      Color mugColor = Colors.orange;
      if (item.name.contains('Classic')) mugColor = Colors.yellow;
      if (item.name.contains('Peri')) mugColor = Colors.red;
      if (item.name.contains('BBQ')) mugColor = Colors.brown;
      if (item.name.contains('Schezwan')) mugColor = Colors.redAccent;
      if (item.name.contains('Mexican')) mugColor = Colors.green;

      illustration = Center(
        child: CustomPaint(
          size: const Size(34, 38),
          painter: MugPainter(mugColor),
        ),
      );
    } else {
      // Standard roll wrap icon
      illustration = Container(
        width: 32,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.amber.withOpacity(0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.primaryGold.withOpacity(0.3)),
        ),
        child: const Icon(Icons.circle_outlined, color: AppTheme.primaryGold, size: 16),
      );
    }

    return Card(
      child: InkWell(
        onTap: () => cartProv.configureActiveItem(item),
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Product Picture
                  Expanded(child: illustration),
                  const SizedBox(height: 8),
                  // Variant Name
                  Text(
                    item.name.replaceAll(' Shawarma', ''),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Price Amount
                  Text(
                    format.format(item.price),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.primaryGold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Active configuration details sheet
  Widget _buildActiveItemCustomizer(CartProvider cartProv, NumberFormat format) {
    final item = cartProv.activeMenuItem!;
    return Card(
      color: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppTheme.primaryGold, width: 2.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.name.toUpperCase(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primaryGold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.grey),
                  onPressed: () => cartProv.clearCart(),
                ),
              ],
            ),
            const Divider(color: Colors.grey, height: 16),

            // Quantity selector row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('QUANTITY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textMuted)),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, color: AppTheme.primaryGold, size: 20),
                        onPressed: () => cartProv.updateActiveQuantity(cartProv.activeQuantity - 1),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          '${cartProv.activeQuantity}',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, color: AppTheme.primaryGold, size: 20),
                        onPressed: () => cartProv.updateActiveQuantity(cartProv.activeQuantity + 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Extras checks
            const Text('EXTRAS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textMuted)),
            const SizedBox(height: 8),
            Column(
              children: cartProv.availableExtras.map((extra) {
                final isChecked = cartProv.activeExtras.any((e) => e.name == extra.name);
                return GestureDetector(
                  onTap: () => cartProv.toggleActiveExtra(extra),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(extra.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                        Row(
                          children: [
                            Text(
                              '+ ${format.format(extra.price)}',
                              style: const TextStyle(color: AppTheme.primaryGold, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              isChecked ? Icons.check_box : Icons.check_box_outline_blank,
                              color: isChecked ? AppTheme.primaryGold : Colors.grey,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            // Special note
            const Text('SPECIAL INSTRUCTIONS (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textMuted)),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                hintText: 'Add note...',
              ),
              onChanged: (val) => cartProv.updateActiveSpecialInstructions(val),
            ),
            const SizedBox(height: 20),

            // Item active details summary footer
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Qty: ${cartProv.activeQuantity}   Extras: ${cartProv.activeExtras.length}',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    format.format(cartProv.activeItemTotal),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bottom pane cancel / submit actions
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: OutlinedButton(
                    onPressed: () {
                      cartProv.clearCart();
                      _notesController.clear();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryGold,
                      side: const BorderSide(color: AppTheme.primaryGold),
                    ),
                    child: const Text('CANCEL'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: () {
                      cartProv.addActiveItemToCart();
                      _notesController.clear();
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryGold),
                    child: const Text('ADD TO ORDER'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Pre-checkout summary Panel
  Widget _buildCartPanel(CartProvider cartProv, NumberFormat format) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cartProv.cartItems.length,
              itemBuilder: (context, index) {
                final item = cartProv.cartItems[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.surfaceLight,
                        child: Text(
                          '${item.quantity}x',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.itemName ?? 'MenuItem', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            if (item.extras.isNotEmpty)
                              Text(
                                'Add-ons: ${item.extras.map((e) => e.name).join(', ')}',
                                style: const TextStyle(fontSize: 12, color: AppTheme.primaryGold),
                              ),
                            if (item.specialInstructions.isNotEmpty)
                              Text(
                                'Note: "${item.specialInstructions}"',
                                style: const TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(format.format(item.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppTheme.statusCancelled, size: 20),
                        onPressed: () => cartProv.removeCartItem(item.id),
                      ),
                    ],
                  ),
                );
              },
            ),
            const Divider(color: Colors.grey, height: 20),

            // Dine-in / Take-away toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('ORDER TYPE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Row(
                  children: [
                    ChoiceChip(
                      label: const Text('Dine In'),
                      selected: cartProv.orderType == 'Dine In',
                      selectedColor: AppTheme.accentOrange,
                      onSelected: (selected) {
                        if (selected) cartProv.setOrderType('Dine In');
                      },
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('Take Away'),
                      selected: cartProv.orderType == 'Take Away',
                      selectedColor: AppTheme.accentOrange,
                      onSelected: (selected) {
                        if (selected) cartProv.setOrderType('Take Away');
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Discount Input
            Row(
              children: [
                const Expanded(
                  child: Text('DISCOUNT (INR)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                ),
                SizedBox(
                  width: 120,
                  height: 38,
                  child: TextField(
                    controller: _discountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: '0.0',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                    onChanged: (val) {
                      final discount = double.tryParse(val) ?? 0.0;
                      cartProv.setDiscount(discount);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Financial Summary Block
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Subtotal:', style: TextStyle(color: AppTheme.textMuted)),
                Text(format.format(cartProv.subtotal)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Discount:', style: TextStyle(color: AppTheme.textMuted)),
                Text('- ${format.format(cartProv.discount)}'),
              ],
            ),
            const Divider(color: Colors.grey, height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Net:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(
                  format.format(cartProv.total),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.primaryGold),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Action Buttons
            ElevatedButton(
              onPressed: () async {
                final createdOrder = await cartProv.checkout();
                if (createdOrder != null && context.mounted) {
                  _nameController.clear();
                  _mobileController.clear();
                  _discountController.clear();

                  Provider.of<OrderProvider>(context, listen: false).loadOrdersLocal();

                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Order Submitted'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order Number: ${createdOrder.orderNumber}'),
                          const SizedBox(height: 8),
                          Text('Total: ${format.format(createdOrder.total)}'),
                          const SizedBox(height: 8),
                          const Text('The order has been added to Pending list and background syncing has been triggered.'),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('OK'),
                        )
                      ],
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryGold,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('SUBMIT ORDER & PRINT RECEIPT'),
            ),
          ],
        ),
      ),
    );
  }
}

// Vector painters to draw packaging details custom shaped icons
class LaysBagPainter extends CustomPainter {
  final Color bagColor;
  LaysBagPainter(this.bagColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = bagColor
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width * 0.15, size.height * 0.1)
      ..lineTo(size.width * 0.85, size.height * 0.1)
      ..quadraticBezierTo(size.width * 0.9, size.height * 0.2, size.width * 0.82, size.height * 0.5)
      ..lineTo(size.width * 0.85, size.height * 0.9)
      ..lineTo(size.width * 0.15, size.height * 0.9)
      ..quadraticBezierTo(size.width * 0.1, size.height * 0.5, size.width * 0.18, size.height * 0.5)
      ..close();

    canvas.drawPath(path, paint);

    // Accent line/branding
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 6, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MugPainter extends CustomPainter {
  final Color mugColor;
  MugPainter(this.mugColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = mugColor
      ..style = PaintingStyle.fill;

    // Cup Body
    final cupRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, size.height * 0.15, size.width * 0.8, size.height * 0.8),
      const Radius.circular(6),
    );
    canvas.drawRRect(cupRect, paint);

    // Handle
    final handlePaint = Paint()
      ..color = mugColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    
    final handlePath = Path()
      ..moveTo(size.width * 0.8, size.height * 0.3)
      ..quadraticBezierTo(size.width * 1.05, size.height * 0.45, size.width * 0.8, size.height * 0.7);
    
    canvas.drawPath(handlePath, handlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
