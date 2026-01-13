import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase_client.dart';

final productListProvider = FutureProvider<List<Product>>((ref) async {
  try {
    final response = await SupabaseService.client
        .from('products')
        .select()
        .order('name');
    
    return (response as List)
        .map((json) => Product.fromJson(json))
        .toList();
  } catch (e) {
    throw Exception('Failed to load products: ${e.toString()}');
  }
});

final productProvider = Provider<ProductProvider>((ref) => ProductProvider());

class ProductProvider {
  Future<Product> getProduct(String id) async {
    try {
      final response = await SupabaseService.client
          .from('products')
          .select()
          .eq('id', id)
          .single();
      
      return Product.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load product: ${e.toString()}');
    }
  }
  
  Future<void> createProduct({
    required String name,
    required double costPrice,
    required int stock,
  }) async {
    try {
      await SupabaseService.client.from('products').insert({
        'name': name,
        'cost_price': costPrice,
        'stock': stock,
      });
    } catch (e) {
      throw Exception('Failed to create product: ${e.toString()}');
    }
  }
  
  Future<void> updateProduct({
    required String id,
    required String name,
    required double costPrice,
    required int stock,
  }) async {
    try {
      await SupabaseService.client
          .from('products')
          .update({
            'name': name,
            'cost_price': costPrice,
            'stock': stock,
          })
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to update product: ${e.toString()}');
    }
  }
  
  Future<void> deleteProduct(String id) async {
    try {
      await SupabaseService.client
          .from('products')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete product: ${e.toString()}');
    }
  }
  
  Future<void> decreaseStock(String id, int quantity) async {
    try {
      final product = await getProduct(id);
      final newStock = product.stock - quantity;
      
      if (newStock < 0) {
        throw Exception('Insufficient stock');
      }
      
      await SupabaseService.client
          .from('products')
          .update({'stock': newStock})
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to decrease stock: ${e.toString()}');
    }
  }
}

class Product {
  final String id;
  final String name;
  final double costPrice;
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.costPrice,
    required this.stock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      costPrice: (json['cost_price'] ?? 0).toDouble(),
      stock: json['stock'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'cost_price': costPrice,
      'stock': stock,
    };
  }
}
