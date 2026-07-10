import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../models/user_model.dart';
import '../../config/theme.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/empty_state.dart';
import 'package:fluttertoast/fluttertoast.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<UserModel> _users = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      _users = await _firestoreService.getAllUsers();
    } catch (e) {
      // Handle error
      print('Error loading users: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola User'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget()
          : _users.isEmpty
              ? const EmptyState(
                  title: 'Belum ada user',
                  subtitle: 'Tunggu user mendaftar',
                  icon: Icons.people_outline,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return _UserManagementCard(
                      user: user,
                      onBlockToggle: () async {
  // Tampilkan konfirmasi
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppTheme.cardDark,
      title: Text(
        user.isBlocked ? 'Buka Blokir User?' : 'Blokir User?',
        style: const TextStyle(color: Colors.white),
      ),
      content: Text(
        user.isBlocked
            ? 'User ${user.name} akan diaktifkan kembali'
            : 'User ${user.name} akan diblokir dan tidak bisa login',
        style: TextStyle(color: AppTheme.textGrey),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(
            backgroundColor: user.isBlocked ? Colors.green : Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Text(user.isBlocked ? 'Buka Blokir' : 'Blokir'),
        ),
      ],
    ),
  );
  
  if (confirm == true) {
    if (user.isBlocked) {
      await _firestoreService.unblockUser(user.uid);
      Fluttertoast.showToast(
        msg: 'User ${user.name} diaktifkan kembali',
        backgroundColor: AppTheme.successGreen,
      );
    } else {
      await _firestoreService.blockUser(user.uid);
      Fluttertoast.showToast(
        msg: 'User ${user.name} diblokir',
        backgroundColor: AppTheme.dangerRed,
      );
    }
    _loadUsers();
  }
},
                    );
                  },
                ),
    );
  }
}

class _UserManagementCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onBlockToggle;

  const _UserManagementCard({
    required this.user,
    required this.onBlockToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryGold,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  user.email,
                  style: TextStyle(
                    color: AppTheme.textGrey,
                    fontSize: 12,
                  ),
                ),
                if (user.role == 'admin')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryGold,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'Admin',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (user.isBlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text(
                      'Diblokir',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (user.role != 'admin')
            IconButton(
              icon: Icon(
                user.isBlocked ? Icons.check_circle : Icons.block,
                color: user.isBlocked ? Colors.green : Colors.red,
              ),
              onPressed: onBlockToggle,
              tooltip: user.isBlocked ? 'Buka blokir' : 'Blokir',
            ),
        ],
      ),
    );
  }
}