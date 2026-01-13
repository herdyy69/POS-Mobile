import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/supabase_client.dart';

final customerListProvider = FutureProvider<List<Customer>>((ref) async {
  try {
    final response = await SupabaseService.client
        .from('customers')
        .select()
        .order('name');
    
    return (response as List)
        .map((json) => Customer.fromJson(json))
        .toList();
  } catch (e) {
    throw Exception('Failed to load customers: ${e.toString()}');
  }
});

final customerProvider = Provider<CustomerProvider>((ref) => CustomerProvider());

class CustomerProvider {
  Future<Customer> getCustomer(String id) async {
    try {
      final response = await SupabaseService.client
          .from('customers')
          .select()
          .eq('id', id)
          .single();
      
      return Customer.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load customer: ${e.toString()}');
    }
  }
  
  Future<void> createCustomer({
    required String name,
    required String address,
    String? phone,
  }) async {
    try {
      await SupabaseService.client.from('customers').insert({
        'name': name,
        'address': address,
        'phone': phone,
      });
    } catch (e) {
      throw Exception('Failed to create customer: ${e.toString()}');
    }
  }
  
  Future<void> updateCustomer({
    required String id,
    required String name,
    required String address,
    String? phone,
  }) async {
    try {
      await SupabaseService.client
          .from('customers')
          .update({
            'name': name,
            'address': address,
            'phone': phone,
          })
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to update customer: ${e.toString()}');
    }
  }
  
  Future<void> deleteCustomer(String id) async {
    try {
      await SupabaseService.client
          .from('customers')
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete customer: ${e.toString()}');
    }
  }
}

class Customer {
  final String id;
  final String name;
  final String address;
  final String? phone;

  Customer({
    required this.id,
    required this.name,
    required this.address,
    this.phone,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
    };
  }
}
