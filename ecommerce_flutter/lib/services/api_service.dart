import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/products.dart';
import '../model/cart_item.dart';
import '../model/review.dart';
import '../model/user.dart'; // Pastikan model User udah di-import
import '../utils/constants.dart';   

class ApiService {
  
  // ==========================================
  // 1. SERVICE PRODUK (Node.js - Port 3000)
  // ==========================================

  // Ambil semua produk
  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$productBaseUrl/products'));
      
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Product.fromJson(data)).toList();
      } else {
        throw Exception('Gagal load produk: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Produk: $e');
    }
  }

  // Ambil detail satu produk
  Future<Product> fetchProductById(int id) async {
    try {
      final response = await http.get(Uri.parse('$productBaseUrl/products/$id'));
      
      if (response.statusCode == 200) {
        return Product.fromJson(json.decode(response.body));
      } else {
        throw Exception('Gagal load detail: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Detail: $e');
    }
  }

  // ==========================================
  // 2. SERVICE KERANJANG (PHP Lumen - Port 8000)
  // ==========================================

  // Ambil Data Keranjang
  Future<Map<String, dynamic>> fetchCart() async {
    try {
      final response = await http.get(Uri.parse('$cartBaseUrl/carts'));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        
        // Ambil list itemnya
        List<dynamic> itemsJson = jsonResponse['items'];
        List<CartItem> items = itemsJson.map((data) => CartItem.fromJson(data)).toList();
        
        // Return Map biar dapet items & total harga
        return {
          'items': items,
          'total': jsonResponse['total'],
        };
      } else {
        throw Exception('Gagal load keranjang: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Cart: $e');
    }
  }

  // Update Quantity Item (PUT)
  Future<void> updateCartItem(int id, int quantity) async {
    try {
      final response = await http.put(
        Uri.parse('$cartBaseUrl/carts/$id'),
        body: {'quantity': quantity.toString()}, 
      );

      if (response.statusCode != 200) {
        throw Exception('Gagal update cart: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Update Cart: $e');
    }
  }

  // Hapus Item (DELETE)
  Future<void> deleteCartItem(int id) async {
    try {
      final response = await http.delete(Uri.parse('$cartBaseUrl/carts/$id'));

      if (response.statusCode != 200) {
        throw Exception('Gagal hapus item: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Delete Cart: $e');
    }
  }

  // ==========================================
  // 3. SERVICE REVIEW (Python Flask - Port 5002)
  // ==========================================

  // Ambil Review berdasarkan Product ID
  Future<List<Review>> fetchReviewsByProductId(int productId) async {
    try {
      // Nembak ke Python Service
      final response = await http.get(Uri.parse('$reviewBaseUrl/reviews/product/$productId'));
      
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => Review.fromJson(data)).toList();
      } else {
        return []; // Balikin list kosong kalau belum ada review
      }
    } catch (e) {
      print('Error Fetch Review: $e'); 
      return [];
    }
  }

  // Kirim Review Baru (POST)
  Future<void> addReview(int productId, String reviewContent, int rating) async {
    try {
      final response = await http.post(
        Uri.parse('$reviewBaseUrl/reviews'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'product_id': productId,
          'review': reviewContent,
          'rating': rating,
        }),
      );

      if (response.statusCode != 201) { 
        throw Exception('Gagal kirim review: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Post Review: $e');
    }
  }

  // ==========================================
  // 4. SERVICE USER (Node.js - Port 4000)
  // ==========================================

  // Ambil List User (GET)
  Future<List<User>> fetchUsers() async {
    try {
      final response = await http.get(Uri.parse('$userBaseUrl/users'));
      
      if (response.statusCode == 200) {
        List<dynamic> jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => User.fromJson(data)).toList();
      } else {
        throw Exception('Gagal load users: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Users: $e');
    }
  }

  // --- FITUR BARU: AMBIL DETAIL USER ---
  Future<User> fetchUserById(int id) async {
    try {
      final response = await http.get(Uri.parse('$userBaseUrl/users/$id'));
      
      if (response.statusCode == 200) {
        return User.fromJson(json.decode(response.body));
      } else {
        throw Exception('Gagal load detail user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Detail User: $e');
    }
  }

  // Tambah User Baru (POST)
  Future<void> addUser(String name, String email, String role) async {
    try {
      final response = await http.post(
        Uri.parse('$userBaseUrl/users'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'name': name,
          'email': email,
          'role': role,
        }),
      );

      if (response.statusCode != 201) {
        throw Exception('Gagal tambah user: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error Add User: $e');
    }
  }
}