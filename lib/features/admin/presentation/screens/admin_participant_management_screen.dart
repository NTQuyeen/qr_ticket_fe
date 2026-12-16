import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/admin_participant.dart';
import '../providers/admin_participant_providers.dart';

class AdminParticipantManagementScreen extends ConsumerStatefulWidget {
  const AdminParticipantManagementScreen({super.key});

  @override
  ConsumerState<AdminParticipantManagementScreen> createState() =>
      _AdminParticipantManagementScreenState();
}

class _AdminParticipantManagementScreenState
    extends ConsumerState<AdminParticipantManagementScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final participantsAsync = ref.watch(adminParticipantsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý người tham gia'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Tải lại',
            onPressed: () {
              ref.invalidate(adminParticipantsProvider);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Tìm theo tên hoặc email',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value.trim().toLowerCase());
              },
            ),
          ),
          Expanded(
            child: participantsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Không thể tải danh sách người tham gia.'),
                      const SizedBox(height: 8),
                      Text(error.toString(), textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(adminParticipantsProvider);
                        },
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (participants) {
                final filteredParticipants = participants.where((item) {
                  return item.name.toLowerCase().contains(_searchQuery) ||
                      item.email.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filteredParticipants.isEmpty) {
                  return const Center(
                    child: Text('Không tìm thấy người tham gia.'),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(adminParticipantsProvider);
                    await ref.read(adminParticipantsProvider.future);
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: filteredParticipants.length,
                    itemBuilder: (context, index) {
                      final participant = filteredParticipants[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            child: Text(
                              participant.name.isEmpty
                                  ? '?'
                                  : participant.name[0].toUpperCase(),
                            ),
                          ),
                          title: Text(participant.name),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(participant.email),
                              const SizedBox(height: 4),
                              Text(
                                participant.active
                                    ? 'Đang hoạt động'
                                    : 'Đã vô hiệu hóa',
                                style: TextStyle(
                                  color: participant.active
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'detail') {
                                _showParticipantDetail(participant.id);
                              } else if (value == 'edit') {
                                _showEditDialog(participant);
                              } else if (value == 'deactivate') {
                                _confirmDeactivate(participant);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'detail',
                                child: Text('Xem chi tiết'),
                              ),
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Chỉnh sửa'),
                              ),
                              if (participant.active)
                                const PopupMenuItem(
                                  value: 'deactivate',
                                  child: Text('Vô hiệu hóa'),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showParticipantDetail(int id) async {
    try {
      final participant = await ref
          .read(adminParticipantRepositoryProvider)
          .getParticipantById(id);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Thông tin người tham gia'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow('ID', participant.id.toString()),
                _detailRow('Họ tên', participant.name),
                _detailRow('Email', participant.email),
                _detailRow('Vai trò', participant.role),
                _detailRow(
                  'Trạng thái',
                  participant.active ? 'Đang hoạt động' : 'Đã vô hiệu hóa',
                ),
                _detailRow('Ngày tạo', _formatDate(participant.createdAt)),
                _detailRow('Cập nhật', _formatDate(participant.updatedAt)),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Đóng'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      _showMessage('Không thể tải thông tin: $e');
    }
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text('$label: $value'),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Không có dữ liệu';

    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');

    return '$day/$month/${localDate.year} '
        '${localDate.hour.toString().padLeft(2, '0')}:'
        '${localDate.minute.toString().padLeft(2, '0')}';
  }

  Future<void> _showEditDialog(AdminParticipant participant) async {
    final nameController = TextEditingController(text: participant.name);
    final emailController = TextEditingController(text: participant.email);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Chỉnh sửa người tham gia'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  maxLength: 255,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final email = emailController.text.trim();

                if (name.isEmpty || email.isEmpty) {
                  _showMessage('Họ tên và email không được để trống.');
                  return;
                }

                if (!email.contains('@') || !email.contains('.')) {
                  _showMessage('Email không hợp lệ.');
                  return;
                }

                try {
                  await ref
                      .read(adminParticipantRepositoryProvider)
                      .updateParticipant(
                        id: participant.id,
                        name: name,
                        email: email,
                      );

                  ref.invalidate(adminParticipantsProvider);

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }

                  _showMessage('Cập nhật người tham gia thành công.');
                } catch (e) {
                  _showMessage('Cập nhật thất bại: $e');
                }
              },
              child: const Text('Lưu thay đổi'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    emailController.dispose();
  }

  Future<void> _confirmDeactivate(AdminParticipant participant) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Vô hiệu hóa tài khoản'),
          content: Text(
            'Bạn có chắc muốn vô hiệu hóa tài khoản '
            '"${participant.name}" không?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Vô hiệu hóa'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await ref
          .read(adminParticipantRepositoryProvider)
          .deactivateParticipant(participant.id);

      ref.invalidate(adminParticipantsProvider);
      _showMessage('Đã vô hiệu hóa tài khoản.');
    } catch (e) {
      _showMessage('Vô hiệu hóa thất bại: $e');
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
