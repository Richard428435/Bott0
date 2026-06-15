import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/menu_provider.dart';
import '../theme.dart';
import '../models/menu_item.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuProv = Provider.of<MenuProvider>(context);
    final currencyFormat = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    // Apply text search filtering
    final filteredItems = menuProv.menuItems.where((item) =>
        item.name.toLowerCase().contains(_searchQuery) ||
        item.description.toLowerCase().contains(_searchQuery)
    ).toList();

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Search Bar & Add Button row
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search items...',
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
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _showMenuItemForm(context, null),
                  icon: const Icon(Icons.add),
                  label: const Text('ADD'),
                ),
              ],
            ),
          ),

          // Menu Items List view
          Expanded(
            child: menuProv.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryGold))
                : filteredItems.isEmpty
                    ? const Center(child: Text('No menu items found.'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        itemCount: filteredItems.length,
                        separatorBuilder: (_, __) => const Divider(color: Colors.grey, height: 1),
                        itemBuilder: (context, idx) {
                          final item = filteredItems[idx];
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(vertical: 6),
                            title: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                ),
                                Text(
                                  currencyFormat.format(item.price),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.accentOrange,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  item.description,
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceLight,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        item.isAvailable ? 'AVAILABLE' : 'OUT OF STOCK',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: item.isAvailable ? AppTheme.statusReady : AppTheme.statusCancelled,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: AppTheme.primaryGold, size: 20),
                                  onPressed: () => _showMenuItemForm(context, item),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppTheme.statusCancelled, size: 20),
                                  onPressed: () => _confirmDeletion(context, item),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  // Edit / Creation Dialog sheet form
  void _showMenuItemForm(BuildContext context, MenuItem? existingItem) {
    final nameController = TextEditingController(text: existingItem?.name ?? '');
    final priceController = TextEditingController(text: existingItem?.price.toString() ?? '');
    final descController = TextEditingController(text: existingItem?.description ?? '');
    
    final menuProv = Provider.of<MenuProvider>(context, listen: false);
    int selectedCategoryId = existingItem?.categoryId ?? (menuProv.categories.isNotEmpty ? menuProv.categories.first.id : 1);
    bool isAvailable = existingItem?.isAvailable ?? true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existingItem == null ? 'Add Menu Variant' : 'Edit Menu Variant'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Name Field
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Variant Name'),
                    ),
                    const SizedBox(height: 12),

                    // Price Field
                    TextField(
                      controller: priceController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Price (INR)'),
                    ),
                    const SizedBox(height: 12),

                    // Category Dropdown
                    DropdownButtonFormField<int>(
                      value: selectedCategoryId,
                      decoration: const InputDecoration(labelText: 'Menu Category'),
                      items: menuProv.categories.map((cat) {
                        return DropdownMenuItem<int>(
                          value: cat.id,
                          child: Text(cat.name),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCategoryId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // Description Field
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(labelText: 'Short Description'),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),

                    // Availability Toggle
                    if (existingItem != null)
                      SwitchListTile(
                        title: const Text('Available', style: TextStyle(fontSize: 14)),
                        activeColor: AppTheme.primaryGold,
                        value: isAvailable,
                        onChanged: (val) {
                          setDialogState(() {
                            isAvailable = val;
                          });
                        },
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final price = double.tryParse(priceController.text) ?? -1.0;
                    final desc = descController.text.trim();

                    if (name.isEmpty || price < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter valid fields')),
                      );
                      return;
                    }

                    bool success;
                    if (existingItem == null) {
                      success = await menuProv.addMenuItem(name, price, desc, selectedCategoryId);
                    } else {
                      success = await menuProv.updateMenuItem(existingItem.id, name, price, desc, selectedCategoryId, isAvailable);
                    }

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(success ? 'Menu updated successfully' : 'Failed to update menu')),
                      );
                    }
                  },
                  child: const Text('SAVE'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeletion(BuildContext context, MenuItem item) {
    final menuProv = Provider.of<MenuProvider>(context, listen: false);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Variant'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await menuProv.deleteMenuItem(item.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(success ? 'Deleted item' : 'Failed deletion')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.statusCancelled),
            child: const Text('DELETE', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
