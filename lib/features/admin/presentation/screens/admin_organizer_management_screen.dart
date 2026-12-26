import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/admin_organizer.dart';
import '../providers/admin_organizer_providers.dart';

class AdminOrganizerManagementScreen extends ConsumerStatefulWidget {
  const AdminOrganizerManagementScreen({super.key});

  @override
  ConsumerState<AdminOrganizerManagementScreen> createState() =>
      _AdminOrganizerManagementScreenState();
}

class _AdminOrganizerManagementScreenState
    extends ConsumerState<AdminOrganizerManagementScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final organizersAsync = ref.watch(adminOrganizersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Organizer'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(adminOrganizersProvider);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showOrganizerDialog(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Thêm Organizer'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Tìm theo tên hoặc email',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: organizersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _buildError(error),
              data: (organizers) {
                final filteredOrganizers = organizers.where((organizer) {
                  return organizer.name.toLowerCase().contains(_searchQuery) ||
                      organizer.email.toLowerCase().contains(_searchQuery);
                }).toList();

                if (filteredOrganizers.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: _refresh,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 200),
                        Center(child: Text('Không tìm thấy Organizer.')),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: filteredOrganizers.length,
                    itemBuilder: (context, index) {
                      final organizer = filteredOrganizers[index];

                      return _buildOrganizerCard(organizer);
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

  Widget _buildError(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            const Text('Không thể tải danh sách Organizer.'),
            const SizedBox(height: 8),
            Text(error.toString(), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                ref.invalidate(adminOrganizersProvider);
              },
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrganizerCard(AdminOrganizer organizer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          child: Icon(organizer.active ? Icons.person : Icons.person_off),
        ),
        title: Text(
          organizer.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(organizer.email),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  organizer.active ? Icons.check_circle : Icons.block,
                  size: 16,
                  color: organizer.active ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 6),
                Text(
                  organizer.active ? 'Đang hoạt động' : 'Đã vô hiệu hóa',
                  style: TextStyle(
                    color: organizer.active ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'detail') {
              _showOrganizerDetail(organizer);
            } else if (value == 'edit') {
              _showOrganizerDialog(context, organizer: organizer);
            } else if (value == 'deactivate') {
              _confirmDeactivate(organizer);
            }
          },
          itemBuilder: (context) {
            return [
              const PopupMenuItem(
                value: 'detail',
                child: Row(
                  children: [
                    Icon(Icons.visibility),
                    SizedBox(width: 8),
                    Text('Chi tiết'),
                  ],
                ),
              ),
              if (organizer.active)
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit),
                      SizedBox(width: 8),
                      Text('Chỉnh sửa'),
                    ],
                  ),
                ),
              if (organizer.active)
                const PopupMenuItem(
                  value: 'deactivate',
                  child: Row(
                    children: [
                      Icon(Icons.block),
                      SizedBox(width: 8),
                      Text('Vô hiệu hóa'),
                    ],
                  ),
                ),
            ];
          },
        ),
        onTap: () => _showOrganizerDetail(organizer),
      ),
    );
  }

  // Refresh danh sách
  Future<void> _refresh() async {
    ref.invalidate(adminOrganizersProvider);
    await ref.read(adminOrganizersProvider.future);
  }

  // Dialog tạo hoặc sửa Organizer
  Future<void> _showOrganizerDialog(
    BuildContext context, {
    AdminOrganizer? organizer,
  }) async {
    final successMessage = await showDialog<String>(
      context: context,
      builder: (_) => _OrganizerFormDialog(organizer: organizer),
    );
    if (successMessage != null) {
      _showMessage(successMessage);
    }
  }

  // Hiển thị chi tiết Organizer
  Future<void> _showOrganizerDetail(AdminOrganizer organizer) async {
    try {
      final detail = await ref
          .read(adminOrganizerRepositoryProvider)
          .getOrganizerById(organizer.id);

      if (!mounted) return;

      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Thông tin Organizer'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _detailRow('ID', detail.id.toString()),
                _detailRow('Tên', detail.name),
                _detailRow('Email', detail.email),
                _detailRow('Vai trò', detail.role),
                _detailRow(
                  'Trạng thái',
                  detail.active ? 'Đang hoạt động' : 'Đã vô hiệu hóa',
                ),
                _detailRow('Ngày tạo', _formatDate(detail.createdAt)),
                _detailRow('Cập nhật', _formatDate(detail.updatedAt)),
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
      _showMessage('Không thể tải chi tiết: $e');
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

    final d = date.toLocal();

    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  // Xác nhận vô hiệu hóa
  Future<void> _confirmDeactivate(AdminOrganizer organizer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Vô hiệu hóa Organizer'),
          content: Text(
            'Bạn có chắc muốn vô hiệu hóa tài khoản '
            '${organizer.name}?',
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
          .read(adminOrganizerRepositoryProvider)
          .deactivateOrganizer(organizer.id);

      ref.invalidate(adminOrganizersProvider);

      _showMessage('Đã vô hiệu hóa tài khoản Organizer.');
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

class _OrganizerFormDialog extends ConsumerStatefulWidget {
  const _OrganizerFormDialog({this.organizer});

  final AdminOrganizer? organizer;

  @override
  ConsumerState<_OrganizerFormDialog> createState() =>
      _OrganizerFormDialogState();
}

class _OrganizerFormDialogState extends ConsumerState<_OrganizerFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _submitError;

  bool get _isEditing => widget.organizer != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.organizer?.name ?? '');
    _emailController = TextEditingController(
      text: widget.organizer?.email ?? '',
    );
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
      final repository = ref.read(adminOrganizerRepositoryProvider);
      final name = _nameController.text.trim();
      final email = _emailController.text.trim();

      if (_isEditing) {
        await repository.updateOrganizer(
          id: widget.organizer!.id,
          name: name,
          email: email,
        );
      } else {
        await repository.createOrganizer(
          name: name,
          email: email,
          password: _passwordController.text,
        );
      }

      if (!mounted) return;
      ref.invalidate(adminOrganizersProvider);
      Navigator.pop(
        context,
        _isEditing
            ? 'Cập nhật Organizer thành công.'
            : 'Tạo Organizer thành công.',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitError = 'Thao tác thất bại: $e';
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
      title: Text(
        _isEditing ? 'Cập nhật Organizer' : 'Tạo tài khoản Organizer',
      ),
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
                  labelText: 'Tên',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Tên không được để trống.';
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
              if (!_isEditing) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? 'Hiện mật khẩu'
                          : 'Ẩn mật khẩu',
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return 'Mật khẩu phải có ít nhất 6 ký tự.';
                    }
                    return null;
                  },
                ),
              ],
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
              : Text(_isEditing ? 'Cập nhật' : 'Tạo tài khoản'),
        ),
      ],
    );
  }
}
