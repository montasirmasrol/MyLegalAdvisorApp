import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../models/user_model.dart';
import '../../models/lawyer_model.dart';

class UsersManagementScreen extends StatelessWidget {
  const UsersManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Users', icon: Icon(Icons.person)),
              Tab(text: 'Lawyers', icon: Icon(Icons.gavel)),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _UsersList(),
                _LawyersList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UsersList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminService = AdminService();
    return StreamBuilder<List<UserModel>>(
      stream: adminService.getAllUsers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No users found'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final user = snapshot.data![index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: user.profileImageUrl != null
                      ? NetworkImage(user.profileImageUrl!)
                      : null,
                  child: user.profileImageUrl == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                title: Text(user.name),
                subtitle: Text(user.email),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: Text(user.isSuspended ? 'Unsuspend' : 'Suspend'),
                      onTap: () async {
                        await Future.delayed(const Duration(milliseconds: 100));
                        String? error;
                        if (user.isSuspended) {
                          error = await AdminService().unsuspendUser(user.id);
                        } else {
                          error = await AdminService().suspendUser(user.id);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                error ?? (user.isSuspended
                                    ? 'User unsuspended'
                                    : 'User suspended'),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    PopupMenuItem(
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      onTap: () async {
                        await Future.delayed(const Duration(milliseconds: 100));
                        if (context.mounted) {
                          _showDeleteConfirmation(context, user.id);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void _showDeleteConfirmation(BuildContext context, String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: const Text(
          'Are you sure you want to permanently delete this user? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final error = await AdminService().deleteUser(userId);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error ?? 'User deleted')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _LawyersList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final adminService = AdminService();
    return StreamBuilder<List<LawyerModel>>(
      stream: adminService.getAllLawyers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No lawyers found'));
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final lawyer = snapshot.data![index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: lawyer.profileImageUrl != null
                      ? NetworkImage(lawyer.profileImageUrl!)
                      : null,
                  child: lawyer.profileImageUrl == null
                      ? const Icon(Icons.person)
                      : null,
                ),
                title: Text(lawyer.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lawyer.email),
                    Text(lawyer.specialization),
                  ],
                ),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: Text(lawyer.isSuspended ? 'Unsuspend' : 'Suspend'),
                      onTap: () async {
                        await Future.delayed(const Duration(milliseconds: 100));
                        String? error;
                        if (lawyer.isSuspended) {
                          error = await AdminService().unsuspendUser(lawyer.id);
                        } else {
                          error = await AdminService().suspendUser(lawyer.id);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                error ?? (lawyer.isSuspended
                                    ? 'Lawyer unsuspended'
                                    : 'Lawyer suspended'),
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    PopupMenuItem(
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      onTap: () async {
                        await Future.delayed(const Duration(milliseconds: 100));
                        if (context.mounted) {
                          _showDeleteLawyerConfirmation(context, lawyer.id);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  static void _showDeleteLawyerConfirmation(BuildContext context, String lawyerId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Lawyer'),
        content: const Text(
          'Are you sure you want to permanently delete this lawyer? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final error = await AdminService().deleteUser(lawyerId);
              if (context.mounted) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error ?? 'Lawyer deleted')),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

