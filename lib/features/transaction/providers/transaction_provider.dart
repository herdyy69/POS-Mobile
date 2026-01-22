import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase_client.dart';
import '../../settings/providers/settings_provider.dart';
import '../../product/providers/product_provider.dart';

enum TransactionStatus {
  pending('pending', 'Pending'),
  unpaid('unpaid', 'Masih Belum dibayar'),
  completed('completed', 'Selesai'),
  cancelled('cancelled', 'Batal');

  final String value;
  final String label;

  const TransactionStatus(this.value, this.label);

  static TransactionStatus fromString(String? value) {
    if (value == null) return TransactionStatus.pending;
    return TransactionStatus.values.firstWhere(
      (status) => status.value == value.toLowerCase(),
      orElse: () => TransactionStatus.pending,
    );
  }
}

final transactionListProvider = FutureProvider<List<Transaction>>((ref) async {
  try {
    final response = await SupabaseService.client
        .from('transactions')
        .select('''
          *,
          customers(name),
          transaction_items(
            quantity,
            price_at_transaction,
            products(name)
          )
        ''')
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Transaction.fromJson(json))
        .toList();
  } catch (e) {
    throw Exception('Failed to load transactions: ${e.toString()}');
  }
});

final transactionProvider = Provider<TransactionProvider>(
  (ref) => TransactionProvider(ref),
);

class TransactionProvider {
  final Ref ref;

  TransactionProvider(this.ref);

  Future<void> createTransaction({
    required String customerId,
    required List<TransactionItem> items,
  }) async {
    try {
      double totalPrice = 0;
      for (var item in items) {
        totalPrice += item.priceAtTransaction * item.quantity;
      }

      final transactionResponse = await SupabaseService.client
          .from('transactions')
          .insert({
            'customer_id': customerId,
            'total_price': totalPrice,
            'status': TransactionStatus.pending.value,
          })
          .select()
          .single();

      final transactionId = transactionResponse['id'].toString();
      final productProviderInstance = ref.read(productProvider);

      for (var item in items) {
        await SupabaseService.client.from('transaction_items').insert({
          'transaction_id': transactionId,
          'product_id': item.productId,
          'quantity': item.quantity,
          'price_at_transaction': item.priceAtTransaction,
        });

        await productProviderInstance.decreaseStock(
          item.productId,
          item.quantity,
        );
      }
    } catch (e) {
      throw Exception('Failed to create transaction: ${e.toString()}');
    }
  }

  Future<double> calculateDisplayPrice(double costPrice) async {
    try {
      final marginAsync = await ref.read(globalMarginProvider.future);
      return costPrice + (costPrice * marginAsync / 100);
    } catch (e) {
      return costPrice + (costPrice * 20 / 100);
    }
  }

  Future<void> updateTransactionStatus(
    String transactionId,
    TransactionStatus status,
  ) async {
    try {
      await SupabaseService.client
          .from('transactions')
          .update({'status': status.value})
          .eq('id', transactionId);
    } catch (e) {
      throw Exception('Failed to update transaction status: ${e.toString()}');
    }
  }
}

class Transaction {
  final String id;
  final String customerId;
  final String? customerName;
  final double totalPrice;
  final DateTime createdAt;
  final List<TransactionItem> items;
  final TransactionStatus status;

  Transaction({
    required this.id,
    required this.customerId,
    this.customerName,
    required this.totalPrice,
    required this.createdAt,
    required this.items,
    required this.status,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    final customerData = json['customers'];
    final itemsData = json['transaction_items'] as List<dynamic>? ?? [];

    return Transaction(
      id: json['id'].toString(),
      customerId: json['customer_id'].toString(),
      customerName: customerData != null && customerData is Map
          ? customerData['name']
          : null,
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['created_at']),
      items: itemsData.map((item) => TransactionItem.fromJson(item)).toList(),
      status: TransactionStatus.fromString(json['status']),
    );
  }
}

class TransactionItem {
  final String productId;
  final String? productName;
  final int quantity;
  final double priceAtTransaction;

  TransactionItem({
    required this.productId,
    this.productName,
    required this.quantity,
    required this.priceAtTransaction,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    final productData = json['products'];
    return TransactionItem(
      productId: json['product_id'].toString(),
      productName: productData != null && productData is Map
          ? productData['name']
          : null,
      quantity: json['quantity'] ?? 0,
      priceAtTransaction: (json['price_at_transaction'] ?? 0).toDouble(),
    );
  }
}
