import 'package:flutter/material.dart';
import '../model/user.dart';
import '../services/api_service.dart';
import 'user_detail_screen.dart'; // PENTING: Import halaman detail biar bisa diklik

class UserListScreen extends StatefulWidget {
  @override
  _UserListScreenState createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  late Future<List<User>> futureUsers;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  // Fungsi buat refresh data user
  void _loadUsers() {
    setState(() {
      futureUsers = apiService.fetchUsers();
    });
  }

  // --- DIALOG TAMBAH USER ---
  void _showAddUserDialog() {
    final _nameController = TextEditingController();
    final _emailController = TextEditingController();
    String _selectedRole = 'customer'; // Default role

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Text('Tambah User Baru', style: TextStyle(fontWeight: FontWeight.bold)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    decoration: InputDecoration(
                      labelText: 'Role',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    items: ['customer', 'seller', 'admin'].map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role.toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setStateDialog(() {
                        _selectedRole = val!;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Batal', style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () async {
                    if (_nameController.text.isEmpty || _emailController.text.isEmpty) return;

                    Navigator.pop(ctx); // Tutup dialog

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Menambahkan user...')),
                    );

                    try {
                      await apiService.addUser(
                        _nameController.text, 
                        _emailController.text, 
                        _selectedRole
                      );
                      
                      _loadUsers(); // Refresh list biar user baru muncul
                      
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('User berhasil ditambahkan!'), 
                          backgroundColor: Colors.green,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Gagal: $e'), 
                          backgroundColor: Colors.red,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  child: Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Helper buat warna role biar cantik
  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin': return Colors.red;
      case 'seller': return Colors.orange;
      default: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daftar Pengguna'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: FutureBuilder<List<User>>(
        future: futureUsers,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final users = snapshot.data!;
            
            if (users.isEmpty) {
              return Center(child: Text('Belum ada user.'));
            }

            return ListView.builder(
              padding: EdgeInsets.all(12),
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return Card(
                  elevation: 2,
                  margin: EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    // --- FUNGSI NAVIGASI KE DETAIL ---
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => UserDetailScreen(userId: user.id),
                        ),
                      );
                    },
                    // ---------------------------------
                    leading: CircleAvatar(
                      backgroundColor: _getRoleColor(user.role).withOpacity(0.1),
                      child: Icon(Icons.person, color: _getRoleColor(user.role)),
                    ),
                    title: Text(user.name, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(user.email),
                    trailing: Chip(
                      label: Text(
                        user.role.toUpperCase(), 
                        style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold)
                      ),
                      backgroundColor: _getRoleColor(user.role),
                      padding: EdgeInsets.all(4),
                    ),
                  ),
                );
              },
            );
          }
          return Center(child: Text('Tidak ada user.'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddUserDialog,
        child: Icon(Icons.person_add),
        backgroundColor: Colors.indigo,
        tooltip: 'Tambah User',
      ),
    );
  }
}