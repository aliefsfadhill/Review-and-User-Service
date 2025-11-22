import 'package:flutter/material.dart';
import '../model/user.dart';
import '../services/api_service.dart';

class UserDetailScreen extends StatefulWidget {
  final int userId;

  const UserDetailScreen({Key? key, required this.userId}) : super(key: key);

  @override
  _UserDetailScreenState createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late Future<User> futureUser;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureUser = apiService.fetchUserById(widget.userId);
  }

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
        title: Text('Profil Pengguna'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 1,
      ),
      body: FutureBuilder<User>(
        future: futureUser,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Gagal: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final user = snapshot.data!;
            
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Avatar Gede
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: _getRoleColor(user.role).withOpacity(0.2),
                      child: Icon(Icons.person, size: 50, color: _getRoleColor(user.role)),
                    ),
                    SizedBox(height: 20),
                    
                    // Kartu Info
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              leading: Icon(Icons.badge, color: Colors.indigo),
                              title: Text("Nama Lengkap"),
                              subtitle: Text(user.name, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            ),
                            Divider(),
                            ListTile(
                              leading: Icon(Icons.email, color: Colors.indigo),
                              title: Text("Email"),
                              subtitle: Text(user.email, style: TextStyle(fontSize: 16)),
                            ),
                            Divider(),
                            ListTile(
                              leading: Icon(Icons.verified_user, color: Colors.indigo),
                              title: Text("Role"),
                              subtitle: Chip(
                                label: Text(user.role.toUpperCase(), style: TextStyle(color: Colors.white)),
                                backgroundColor: _getRoleColor(user.role),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return Center(child: Text('User tidak ditemukan.'));
        },
      ),
    );
  }
}