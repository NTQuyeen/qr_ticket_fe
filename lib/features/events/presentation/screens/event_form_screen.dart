import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/event.dart';
import '../../data/models/event_request.dart';
import '../providers/event_providers.dart';

import '../../data/models/event_category.dart';

import '../../../tickets/data/models/ticket_type_request.dart';
import '../../../tickets/presentation/providers/ticket_providers.dart';
import '../../../tickets/presentation/widgets/organizer_ticket_type_card.dart';

import 'package:image_picker/image_picker.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_exception.dart';

class _TicketTypeInput {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final quantityController = TextEditingController();

  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    quantityController.dispose();
  }

  TicketTypeRequest toRequest() {
    return TicketTypeRequest(
      name: nameController.text.trim(),
      description: descriptionController.text.trim().isEmpty
          ? null
          : descriptionController.text.trim(),
      price: double.parse(priceController.text.trim()),
      quantity: int.parse(quantityController.text.trim()),
    );
  }
}

class EventFormScreen extends ConsumerStatefulWidget {
  final int? eventId;

  const EventFormScreen({super.key, this.eventId});

  bool get isEditing => eventId != null;

  @override
  ConsumerState<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends ConsumerState<EventFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _imageUrlController = TextEditingController();

  final List<_TicketTypeInput> _ticketInputs = [];

  int? _selectedCategoryId;
  int? _createdEventId;
  DateTime? _startTime;
  DateTime? _endTime;

  bool _isSubmitting = false;
  bool _hasInitialized = false;
  static const int _maxImageSizeBytes = 5 * 1024 * 1024; // 5MB

  final _imagePicker = ImagePicker();
  bool _isUploadingImage = false;
  Uint8List? _selectedImageBytes;

  bool _hasDuplicateTicketNames() {
    final names = _ticketInputs
        .map((input) => input.nameController.text.trim().toLowerCase())
        .toList();

    return names.toSet().length != names.length;
  }

  @override
  void initState() {
    super.initState();
    if (!widget.isEditing) {
      _ticketInputs.add(_TicketTypeInput());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _imageUrlController.dispose();

    for (final input in _ticketInputs) {
      input.dispose();
    }
    super.dispose();
  }

  void _addTicketType() {
    setState(() {
      _ticketInputs.add(_TicketTypeInput());
    });
  }

  void _removeTicketType(int index) {
    if (!widget.isEditing && _ticketInputs.length <= 1) {
      _showMessage('Sự kiện phải có ít nhất 1 loại vé');
      return;
    }
    setState(() {
      final removed = _ticketInputs.removeAt(index);
      removed.dispose();
    });
  }

  void _initializeForm(Event event) {
    if (_hasInitialized) return;

    _titleController.text = event.title;
    _descriptionController.text = event.description ?? '';
    _locationController.text = event.location;
    _imageUrlController.text = event.imageUrl ?? '';

    _selectedCategoryId = event.categoryId;
    _startTime = event.startTime.toLocal();
    _endTime = event.endTime.toLocal();

    _hasInitialized = true;
  }

  Future<void> _pickAndUploadImage() async {
    if (_isUploadingImage || _isSubmitting) return;

    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (pickedFile == null) return;

      final bytes = await pickedFile.readAsBytes();
      if (!mounted) return;

      if (bytes.length > _maxImageSizeBytes) {
        _showMessage('Ảnh vượt quá giới hạn 5MB. Vui lòng chọn ảnh nhỏ hơn.');
        return;
      }

      setState(() {
        _isUploadingImage = true;
      });

      final fileName = pickedFile.name.trim().isNotEmpty
          ? pickedFile.name
          : 'event_cover.jpg';
      final uploadedUrl = await ref
          .read(eventRepositoryProvider)
          .uploadEventImage(bytes: bytes, fileName: fileName);

      if (!mounted) return;
      setState(() {
        _selectedImageBytes = bytes;
        _imageUrlController.text = uploadedUrl;
      });
      _showMessage('Tải ảnh bìa thành công.');
    } on ApiException catch (error) {
      if (!mounted) return;
      _showMessage(error.message);
    } catch (error) {
      if (!mounted) return;
      _showMessage('Không thể tải ảnh lên: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isUploadingImage = false;
        });
      }
    }
  }

  void _removeImage() {
    setState(() {
      _selectedImageBytes = null;
      _imageUrlController.clear();
    });
  }

  Future<void> _selectDateTime({required bool isStart}) async {
    final now = DateTime.now();
    final current = isStart ? _startTime : _endTime;
    final initialDate = current ?? now;
    final firstDate = initialDate.isBefore(now) ? initialDate : now;

    final date = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initialDate),
    );

    if (time == null || !mounted) return;

    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    setState(() {
      if (isStart) {
        _startTime = selected;
      } else {
        _endTime = selected;
      }
    });
  }

  String _formatDateTime(DateTime? value) {
    if (value == null) return 'Chưa chọn thời gian';

    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year.toString();

    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategoryId == null) {
      _showMessage('Vui lòng chọn danh mục sự kiện.');
      return;
    }
    if (_startTime == null || _endTime == null) {
      _showMessage('Vui lòng chọn thời gian bắt đầu và kết thúc.');
      return;
    }

    if (!_endTime!.isAfter(_startTime!)) {
      _showMessage('Thời gian kết thúc phải sau thời gian bắt đầu.');
      return;
    }

    if (!widget.isEditing && _ticketInputs.isEmpty) {
      _showMessage('Sự kiện phải có ít nhất một loại vé');
      return;
    }

    if (_ticketInputs.isNotEmpty && _hasDuplicateTicketNames()) {
      _showMessage('Tên các loại vé không được trùng nhau');
      return;
    }

    final request = EventRequest(
      categoryId: _selectedCategoryId!,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      startTime: _startTime!,
      endTime: _endTime!,
      imageUrl: _imageUrlController.text.trim().isEmpty
          ? null
          : _imageUrlController.text.trim(),
    );
    setState(() {
      _isSubmitting = true;
    });

    try {
      final eventRepository = ref.read(eventRepositoryProvider);
      if (widget.isEditing) {
        await eventRepository.updateEvent(widget.eventId!, request);

        if (_ticketInputs.isNotEmpty) {
          await _createTicketTypes(widget.eventId!);
        }
      } else {
        if (_createdEventId == null) {
          final createdEvent = await eventRepository.createEvent(request);

          _createdEventId = createdEvent.id;
        }
        await _createTicketTypes(_createdEventId!);
      }

      ref.invalidate(myOrganizerEventsProvider);
      ref.invalidate(eventsProvider);

      if (widget.eventId != null) {
        ref.invalidate(organizerEventDetailProvider(widget.eventId!));
        ref.invalidate(eventDetailProvider(widget.eventId!));
      }

      if (!mounted) return;
      _showMessage(
        widget.isEditing
            ? 'Cập nhật sự kiện thành công.'
            : 'Tạo sự kiện thành công.',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      if (!widget.isEditing && _createdEventId != null) {
        _showMessage(
          'Sự kiện đã được tạo với ID $_createdEventId, '
          'nhưng chưa tạo đủ loại vé. '
          'Hãy kiểm tra lỗi và nhấn lại để tiếp tục. Chi tiết: $error',
        );
      } else {
        _showMessage('Không thể lưu sự kiện: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Future<void> _createTicketTypes(int eventId) async {
    final ticketRepository = ref.read(ticketRepositoryProvider);

    final existingTickets = await ticketRepository.getOrganizerTicketTypes(
      eventId,
    );

    final existingNames = existingTickets
        .map((ticket) => ticket.name.trim().toLowerCase())
        .toSet();

    for (final input in _ticketInputs) {
      final request = input.toRequest();

      final normalizedName = request.name.trim().toLowerCase();

      if (existingNames.contains(normalizedName)) {
        continue;
      }
      await ticketRepository.createTicketType(eventId, request);

      existingNames.add(normalizedName);
    }
    ref.invalidate(eventTicketTypesProvider(eventId));
    ref.invalidate(organizerEventTicketTypesProvider(eventId));
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildExistingTicketTypes() {
    final eventId = widget.eventId;
    if (eventId == null) {
      return const SizedBox.shrink();
    }

    final ticketTypesAsync = ref.watch(
      organizerEventTicketTypesProvider(eventId),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text(
          'Quản lý loại vé',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),

        ticketTypesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Không tải được loại vé: $error'),
              TextButton(
                onPressed: () {
                  ref.invalidate(organizerEventTicketTypesProvider(eventId));
                },
                child: const Text('Thử lại'),
              ),
            ],
          ),
          data: (ticketTypes) {
            if (ticketTypes.isEmpty) {
              return const Text('Sự kiện chưa có loại vé');
            }
            return Column(
              children: ticketTypes.map((ticketType) {
                return OrganizerTicketTypeCard(
                  eventId: eventId,
                  ticketType: ticketType,
                  isEditable: true,
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildImagePickerSection() {
    final theme = Theme.of(context);
    final resolvedUrl = AppConfig.resolveImageUrl(_imageUrlController.text);
    final hasImage = _selectedImageBytes != null || resolvedUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Ảnh bìa sự kiện',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 180,
            color: theme.colorScheme.surfaceContainerHighest,
            alignment: Alignment.center,
            child: _selectedImageBytes != null
                ? Image.memory(
                    _selectedImageBytes!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  )
                : resolvedUrl != null
                ? Image.network(
                    resolvedUrl,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.image_not_supported_outlined, size: 40),
                          SizedBox(height: 8),
                          Text('Không thể tải ảnh xem trước'),
                        ],
                      );
                    },
                  )
                : const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_photo_alternate_outlined, size: 44),
                      SizedBox(height: 8),
                      Text('Chưa có ảnh bìa sự kiện'),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: (_isUploadingImage || _isSubmitting)
                    ? null
                    : _pickAndUploadImage,
                icon: _isUploadingImage
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_outlined),
                label: Text(
                  _isUploadingImage ? 'Đang tải ảnh...' : 'Chọn & tải ảnh bìa',
                ),
              ),
            ),
            if (hasImage) ...[
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: (_isUploadingImage || _isSubmitting)
                    ? null
                    : _removeImage,
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  'Xóa ảnh',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _imageUrlController,
          enabled: !_isUploadingImage && !_isSubmitting,
          keyboardType: TextInputType.url,
          onChanged: (_) {
            setState(() {
              _selectedImageBytes = null;
            });
          },
          decoration: const InputDecoration(
            labelText: 'URL hình ảnh (tự điền khi tải lên hoặc dán link)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.image_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(List<EventCategory> categories) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Tên Sự Kiện',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.event),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vui lòng nhập tên sự kiện';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            initialValue:
                categories.any((c) => c.id == _selectedCategoryId)
                    ? _selectedCategoryId
                    : null,
            decoration: const InputDecoration(
              labelText: 'Danh Mục',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.category),
            ),
            items: categories.map((category) {
              return DropdownMenuItem<int>(
                value: category.id,
                child: Text(category.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedCategoryId = value;
              });
            },
            validator: (value) =>
                value == null ? 'Vui lòng chọn danh mục' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Mô Tả',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Địa Điểm',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vui lòng nhập địa điểm';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          _buildDateTimeField(
            label: 'Thời gian bắt đầu *',
            value: _formatDateTime(_startTime),
            onTap: () => _selectDateTime(isStart: true),
          ),
          const SizedBox(height: 16),

          _buildDateTimeField(
            label: 'Thời gian kết thúc *',
            value: _formatDateTime(_endTime),
            onTap: () => _selectDateTime(isStart: false),
          ),
          const SizedBox(height: 16),

          _buildImagePickerSection(),
          const SizedBox(height: 24),

          if (widget.isEditing) ...[
            _buildExistingTicketTypes(),
            _buildTicketTypeSection(),
          ] else ...[
            _buildTicketTypeSection(),
          ],
          SizedBox(
            height: 50,
            child: FilledButton.icon(
              onPressed: (_isSubmitting || _isUploadingImage) ? null : _submit,
              icon: _isSubmitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _isSubmitting
                    ? 'Đang Lưu'
                    : widget.isEditing
                    ? 'Lưu Thay Đổi'
                    : 'Tạo Sự Kiện',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketTypeItem(_TicketTypeInput input, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Loại Vé ${index + 1}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _removeTicketType(index),
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  tooltip: 'Xóa Loại Vé',
                ),
              ],
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: input.nameController,
              enabled: !_isSubmitting,
              decoration: const InputDecoration(
                labelText: 'Tên loại vé *',
                hintText: 'Ví dụ: Vé thường, Vé VIP',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập tên loại vé';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: input.descriptionController,
              enabled: !_isSubmitting,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Mô tả loại vé',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextFormField(
              controller: input.priceController,
              enabled: !_isSubmitting,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Giá vé (VNĐ) *',
                hintText: 'Ví dụ: 500000',
                border: OutlineInputBorder(),
                suffixText: 'VNĐ',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập giá vé';
                }
                final price = double.tryParse(value.trim());
                if (price == null || !price.isFinite || price < 0) {
                  return 'Giá vé phải là số không âm';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: input.quantityController,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Số lượng vé *',
                hintText: 'Ví dụ: 100',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Vui lòng nhập số lượng vé';
                }

                final quantity = int.tryParse(value.trim());

                if (quantity == null || quantity <= 0) {
                  return 'Số lượng vé phải là số nguyên lớn hơn 0';
                }

                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        const Text(
          'Thông tin loại vé',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 8),

        const Text(
          'Thêm ít nhất một loại vé cho sự kiện.',
          style: TextStyle(color: Colors.grey),
        ),

        const SizedBox(height: 16),

        ..._ticketInputs.asMap().entries.map((entry) {
          return _buildTicketTypeItem(entry.value, entry.key);
        }),

        OutlinedButton.icon(
          onPressed: _isSubmitting ? null : _addTicketType,
          icon: const Icon(Icons.add),
          label: const Text('Thêm loại vé'),
        ),

        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildDateTimeField({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.schedule),
        ),
        child: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoriedAsync = ref.watch(eventCategoriesProvider);

    if (widget.isEditing) {
      final eventAsync = ref.watch(
        organizerEventDetailProvider(widget.eventId!),
      );
      return Scaffold(
        appBar: AppBar(title: const Text('Chỉnh sửa sự kiện')),
        body: eventAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              Center(child: Text('Không tải được sự kiện: $error')),
          data: (event) {
            if (event.status != 'DRAFT') {
              return const Center(
                child: Text('Chỉ có thể chỉnh sửa sự kiện ở trạng thái DRAFT'),
              );
            }
            _initializeForm(event);
            return categoriedAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  Center(child: Text('Không tải được danh mục: $error')),
              data: _buildForm,
            );
          },
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Tạo sự kiện')),
      body: categoriedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Không tải được danh mục: $error')),
        data: _buildForm,
      ),
    );
  }
}
