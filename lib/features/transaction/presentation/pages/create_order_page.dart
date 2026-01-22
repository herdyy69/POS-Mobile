import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../customer/providers/customer_provider.dart';
import '../../../product/providers/product_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../../../core/utils/currency_formatter.dart';

class CreateOrderPage extends ConsumerStatefulWidget {
  const CreateOrderPage({super.key});

  @override
  ConsumerState<CreateOrderPage> createState() => _CreateOrderPageState();
}

class _CreateOrderPageState extends ConsumerState<CreateOrderPage> {
  int _currentStep = 0;
  Customer? _selectedCustomer;
  final Map<String, CartItem> _cart = {};
  final TextEditingController _productSearchController =
      TextEditingController();
  String _productSearchQuery = '';

  @override
  void dispose() {
    _productSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Create Order',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: _handleStepContinue,
          onStepCancel: _handleStepCancel,
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  if (details.stepIndex > 0)
                    OutlinedButton(
                      onPressed: details.onStepCancel,
                      child: const Text('Back'),
                    ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: details.onStepContinue,
                    child: Text(_currentStep == 2 ? 'Submit Order' : 'Next'),
                  ),
                ],
              ),
            );
          },
          steps: [
            Step(
              title: const Text('Select Customer'),
              content: _buildCustomerSelection(),
              isActive: _currentStep >= 0,
              state: _currentStep > 0
                  ? StepState.complete
                  : (_selectedCustomer != null
                        ? StepState.complete
                        : StepState.indexed),
            ),
            Step(
              title: const Text('Select Products'),
              content: _buildProductSelection(),
              isActive: _currentStep >= 1,
              state: _currentStep > 1
                  ? StepState.complete
                  : (_cart.isNotEmpty ? StepState.complete : StepState.indexed),
            ),
            Step(
              title: const Text('Review Order'),
              content: _buildOrderReview(),
              isActive: _currentStep >= 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSelection() {
    final customersAsync = ref.watch(customerListProvider);

    return customersAsync.when(
      data: (customers) {
        if (customers.isEmpty) {
          return Column(
            children: [
              const Text(
                'No customers available. Please add a customer first.',
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.push('/customers/add'),
                icon: const Icon(Icons.add),
                label: const Text('Add Customer'),
              ),
            ],
          );
        }

        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<Customer>(
                value: _selectedCustomer,
                decoration: InputDecoration(
                  labelText: 'Select Customer',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                items: customers.map((customer) {
                  return DropdownMenuItem<Customer>(
                    value: customer,
                    child: Text(
                      customer.name,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCustomer = value);
                },
                validator: (value) {
                  if (value == null) {
                    return 'Please select a customer';
                  }
                  return null;
                },
              ),
              if (_selectedCustomer != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              size: 20,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Selected Customer',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _selectedCustomer!.name,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (_selectedCustomer!.address.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            _selectedCustomer!.address,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        if (_selectedCustomer!.phone != null &&
                            _selectedCustomer!.phone!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.phone,
                                size: 16,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _selectedCustomer!.phone!,
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Text('Error: ${error.toString()}'),
    );
  }

  Widget _buildProductSelection() {
    final productsAsync = ref.watch(productListProvider);

    return productsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return Column(
            children: [
              const Text('No products available. Please add a product first.'),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => context.push('/products/add'),
                icon: const Icon(Icons.add),
                label: const Text('Add Product'),
              ),
            ],
          );
        }

        final filteredProducts = _productSearchQuery.isEmpty
            ? products
            : products.where((product) {
                return product.name.toLowerCase().contains(
                  _productSearchQuery.toLowerCase(),
                );
              }).toList();

        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _productSearchController,
                decoration: InputDecoration(
                  labelText: 'Search Products',
                  hintText: 'Type product name...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _productSearchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            setState(() {
                              _productSearchController.clear();
                              _productSearchQuery = '';
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
                onChanged: (value) {
                  setState(() {
                    _productSearchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              if (filteredProducts.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 48,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No products found',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try a different search term',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredProducts.map((product) {
                  final cartItem = _cart[product.id];
                  final quantity = cartItem?.quantity ?? 0;

                  return FutureBuilder<double>(
                    future: ref
                        .read(transactionProvider)
                        .calculateDisplayPrice(product.costPrice),
                    builder: (context, snapshot) {
                      final displayPrice = snapshot.data ?? product.costPrice;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(product.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Stock: ${product.stock}'),
                              Text(
                                'Harga: ${CurrencyFormatter.formatRupiah(displayPrice)}',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: quantity > 0
                                    ? () {
                                        setState(() {
                                          if (quantity == 1) {
                                            _cart.remove(product.id);
                                          } else {
                                            _cart[product.id] = CartItem(
                                              product: product,
                                              quantity: quantity - 1,
                                              displayPrice: displayPrice,
                                            );
                                          }
                                        });
                                      }
                                    : null,
                              ),
                              Text(
                                quantity.toString(),
                                style: GoogleFonts.poppins(fontSize: 16),
                              ),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: product.stock > quantity
                                    ? () {
                                        setState(() {
                                          _cart[product.id] = CartItem(
                                            product: product,
                                            quantity: quantity + 1,
                                            displayPrice: displayPrice,
                                          );
                                        });
                                      }
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Text('Error: ${error.toString()}'),
    );
  }

  Widget _buildOrderReview() {
    double total = 0;
    for (var item in _cart.values) {
      total += item.displayPrice * item.quantity;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer: ${_selectedCustomer?.name ?? 'N/A'}',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 16),
        Text(
          'Items:',
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ..._cart.values.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${item.product.name} x ${item.quantity}',
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ),
                Text(
                  CurrencyFormatter.formatRupiah(
                    item.displayPrice * item.quantity,
                  ),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Total:',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              CurrencyFormatter.formatRupiah(total),
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleStepContinue() {
    if (_currentStep == 0) {
      if (_selectedCustomer == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a customer')),
        );
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (_cart.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one product')),
        );
        return;
      }
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      _submitOrder();
    }
  }

  void _handleStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    } else {
      context.pop();
    }
  }

  Future<void> _submitOrder() async {
    try {
      final transactionItems = _cart.values.map((item) {
        return TransactionItem(
          productId: item.product.id,
          quantity: item.quantity,
          priceAtTransaction: item.displayPrice,
        );
      }).toList();

      await ref
          .read(transactionProvider)
          .createTransaction(
            customerId: _selectedCustomer!.id,
            items: transactionItems,
          );

      ref.invalidate(transactionListProvider);
      ref.invalidate(productListProvider);

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order created successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }
}

class CartItem {
  final Product product;
  final int quantity;
  final double displayPrice;

  CartItem({
    required this.product,
    required this.quantity,
    required this.displayPrice,
  });
}
