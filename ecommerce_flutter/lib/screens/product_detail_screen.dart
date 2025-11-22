import 'package:flutter/material.dart';
import '../model/products.dart';
import '../model/review.dart';
import '../services/api_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;

  const ProductDetailScreen({Key? key, required this.productId}) : super(key: key);

  @override
  _ProductDetailScreenState createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> futureProduct;
  late Future<List<Review>> futureReviews;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    // 1. Ambil detail produk (Node.js)
    futureProduct = apiService.fetchProductById(widget.productId);
    // 2. Load awal review (Python)
    _loadReviews();
  }

  void _loadReviews() {
    setState(() {
      futureReviews = apiService.fetchReviewsByProductId(widget.productId);
    });
  }

  // --- LOGIC POPUP TULIS REVIEW (DENGAN FIX CRASH) ---
  void _showAddReviewDialog(BuildContext context) {
    final _reviewController = TextEditingController();
    int _selectedRating = 5; // Default bintang 5

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Text('Tulis Ulasan', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Beri rating produk ini:', style: TextStyle(color: Colors.grey[600])),
                  SizedBox(height: 10),
                  // Row Bintang Interaktif
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                        onPressed: () {
                          setStateDialog(() {
                            _selectedRating = index + 1;
                          });
                        },
                        icon: Icon(
                          index < _selectedRating ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                          size: 32,
                        ),
                      );
                    }),
                  ),
                  SizedBox(height: 16),
                  TextField(
                    controller: _reviewController,
                    decoration: InputDecoration(
                      hintText: 'Bagaimana pengalamanmu?',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      contentPadding: EdgeInsets.all(12),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    if (_reviewController.text.isEmpty) return;

                    // 1. Tutup dialog dulu biar UI gak stuck
                    Navigator.of(ctx).pop();

                    // 2. Tampilkan loading
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Mengirim ulasan...')),
                    );

                    try {
                      // 3. Panggil API Add Review (Async)
                      await apiService.addReview(
                        widget.productId, 
                        _reviewController.text, 
                        _selectedRating
                      );
                      
                      // --- FIX PENTING: CEK MOUNTED ---
                      // Kalau widget udah gak ada di layar (user back), stop di sini.
                      // Ini obat error "Deactivated widget's ancestor is unsafe"
                      if (!mounted) return;
                      // --------------------------------

                      // 4. Sukses! Refresh list review
                      _loadReviews();
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Ulasan berhasil dikirim!'), 
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } catch (e) {
                      // --- FIX PENTING DI SINI JUGA ---
                      if (!mounted) return;
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal kirim: $e'), 
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Text('Kirim'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Detail Produk'),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black87,
      ),
      body: FutureBuilder<Product>(
        future: futureProduct,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Gagal: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final product = snapshot.data!;
            
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- 1. GAMBAR PRODUK ---
                  Container(
                    height: 220,
                    decoration: BoxDecoration(
                      color: Colors.indigo[50],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Icon(Icons.shopping_bag_outlined, size: 100, color: Colors.indigo[300]),
                    ),
                  ),
                  SizedBox(height: 24),

                  // --- 2. INFO UTAMA ---
                  Text(
                    product.name, 
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Rp ${product.price}.000', 
                    style: TextStyle(fontSize: 20, color: Colors.indigo, fontWeight: FontWeight.w700)
                  ),
                  
                  SizedBox(height: 24),
                  
                  // --- 3. DESKRIPSI ---
                  Text('Deskripsi Produk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text(
                    product.description, 
                    style: TextStyle(color: Colors.grey[700], height: 1.5, fontSize: 14),
                  ),

                  SizedBox(height: 32),
                  Divider(thickness: 1, color: Colors.grey[200]),
                  SizedBox(height: 16),

                  // --- 4. HEADER ULASAN + TOMBOL ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ulasan Pembeli', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        style: TextButton.styleFrom(foregroundColor: Colors.indigo),
                        icon: Icon(Icons.edit_note, size: 18),
                        label: Text('Tulis Ulasan'),
                        onPressed: () => _showAddReviewDialog(context),
                      )
                    ],
                  ),
                  SizedBox(height: 12),

                  // --- 5. LIST REVIEW ---
                  FutureBuilder<List<Review>>(
                    future: futureReviews,
                    builder: (context, reviewSnapshot) {
                      if (reviewSnapshot.connectionState == ConnectionState.waiting) {
                        return Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator(strokeWidth: 2)));
                      }
                      
                      if (!reviewSnapshot.hasData || reviewSnapshot.data!.isEmpty) {
                        return Container(
                          padding: EdgeInsets.all(20),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Colors.grey[50], 
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!)
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.rate_review_outlined, color: Colors.grey[400], size: 40),
                              SizedBox(height: 8),
                              Text('Belum ada ulasan.', style: TextStyle(color: Colors.grey[600])),
                              Text('Jadilah yang pertama mereview!', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                            ],
                          ),
                        );
                      }

                      final reviews = reviewSnapshot.data!;
                      return Column(
                        children: reviews.map((review) {
                          return Card(
                            margin: EdgeInsets.only(bottom: 12),
                            elevation: 0,
                            color: Colors.white,
                            shape: RoundedRectangleBorder(
                              side: BorderSide(color: Colors.grey[200]!),
                              borderRadius: BorderRadius.circular(12)
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      // Bintang
                                      ...List.generate(5, (index) {
                                        return Icon(
                                          index < review.rating ? Icons.star : Icons.star_border,
                                          size: 16,
                                          color: Colors.amber,
                                        );
                                      }),
                                      SizedBox(width: 8),
                                      Text(
                                        '${review.rating}/5', 
                                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[700], fontSize: 12)
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    review.review, 
                                    style: TextStyle(color: Colors.black87, fontSize: 14)
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  
                  SizedBox(height: 80), // Spasi buat floating button bawah
                ],
              ),
            );
          }
          return Center(child: Text('Produk tidak ditemukan.'));
        },
      ),
      
      // --- BOTTOM BAR (Tombol Beli) ---
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.05), offset: Offset(0, -5))],
        ),
        child: ElevatedButton.icon(
          icon: Icon(Icons.add_shopping_cart),
          label: Text('Tambah ke Keranjang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          onPressed: () {
             ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(
                 content: Text('Barang masuk keranjang! (Simulasi)'),
                 behavior: SnackBarBehavior.floating,
               )
             );
          },
        ),
      ),
    );
  }
}