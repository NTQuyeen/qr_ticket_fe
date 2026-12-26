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
    final successMessage = await showDialog<String>(
      context: context,
      builder: (_) => _ParticipantEditDialog(participant: participant),
    );
    if (successMessage != null) {
      _showMessage(successMessage);
    }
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

class _ParticipantEditDialog extends ConsumerStatefulWidget {
  const _ParticipantEditDialog({required this.participant});

  final AdminParticipant participant;

  @override
  ConsumerState<_ParticipantEditDialog> createState() =>
      _ParticipantEditDialogState();
}

class _ParticipantEditDialogState
    extends ConsumerState<_ParticipantEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.participant.name);
    _emailController = TextEditingController(text: widget.participant.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      await ref
          .read(adminParticipantRepositoryProvider)
          .updateParticipant(
            id: widget.participant.id,
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
          );

      if (!mounted) return;
      ref.invalidate(adminParticipantsProvider);
      Navigator.pop(context, 'Cập nhật người tham gia thành công.');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = 'Cập nhật thất bại: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Chỉnh sửa người tham gia'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Họ tên',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Họ tên không được để trống.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Email không được để trống.';
                  }
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed)) {
                    return 'Email không hợp lệ.';
                  }
                  return null;
                },
              ),
              if (_submitError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _submitError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Lưu thay đổi'),
        ),
      ],
    );
  }
}
