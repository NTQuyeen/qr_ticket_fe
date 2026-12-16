import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/ticket_type.dart';
import '../../data/models/ticket_type_request.dart';
import '../providers/ticket_providers.dart';

class OrganizerTicketTypeCard extends ConsumerWidget {
  final int eventId;
  final TicketType ticketType;
  final bool isEditable;

  const OrganizerTicketTypeCard({
    super.key,
    required this.eventId,
    required this.ticketType,
    required this.isEditable,
  });

  Future<void> _editTicketType(BuildContext context, WidgetRef ref) async {
    final formKey = GlobalKey<FormState>();

    final nameController = TextEditingController(text: ticketType.name);

    final descriptionController = TextEditingController(
      text: ticketType.description ?? '',
    );
    final priceController = TextEditingController(
      text: ticketType.price.toStringAsFixed(0),
    );
    final quantityController = TextEditingController(
      text: ticketType.quantity.toString(),
    );
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          bool isSaving = false;

          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Sửa Loại Vé'),
                content: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: nameController,
                          decoration: const InputDecoration(
                            labelText: 'Tên Loại Vé *',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Vui lòng nhập tên loại vé';
                            }
                            if (value.trim().length > 100) {
                              return 'Tên không được quá 100 ký tự';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: descriptionController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: 'Mô Tả',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value != null && value.trim().length > 255) {
                              return 'Mô tả không được quá 255 kí tự';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Giá Vé(VND)*',
                            suffixText: 'VND',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Vui lòng nhập giá vé';
                            }
                            final price = double.tryParse(value.trim());
                            if (price == null || !price.isFinite || price < 0) {
                              return 'Giá Vé không được là số âm';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: quantityController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            labelText: 'Tổng số lượng vé',
                            helperText: 'Đã bán: ${ticketType.soldQuantity} vé',
                            border: const OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Vui lòng nhập số lượng';
                            }
                            final quantity = int.tryParse(value.trim());
                            if (quantity == null || quantity < 1) {
                              return 'Số lượng phải lớn hơn 0';
                            }
                            if (quantity < ticketType.soldQuantity) {
                              return 'Không thể nhỏ hơn số đã bán';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: isSaving
                        ? null
                        : () => Navigator.pop(dialogContext, false),
                    child: const Text('Hủy'),
                  ),
                  FilledButton(
                    onPressed: isSaving
                        ? null
                        : () {
                            if (!formKey.currentState!.validate()) {
                              return;
                            }
                            setDialogState(() {
                              isSaving = true;
                            });
                            Navigator.pop(dialogContext, true);
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Lưu thay đổi'),
                  ),
                ],
              );
            },
          );
        },
      );
      if (confirmed != true || !context.mounted) {
        return;
      }
      final request = TicketTypeRequest(
        name: nameController.text.trim(),
        description: descriptionController.text.trim().isEmpty
            ? null
            : descriptionController.text.trim(),
        price: double.parse(priceController.text.trim()),
        quantity: int.parse(quantityController.text.trim()),
        saleStart: ticketType.saleStart,
        saleEnd: ticketType.saleEnd,
      );
      try {
        await ref
            .read(ticketRepositoryProvider)
            .updateTicketType(eventId, ticketType.id, request);
        ref.invalidate(organizerEventTicketTypesProvider(eventId));
        ref.invalidate(eventTicketTypesProvider(eventId));
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cập nhật loại vé thành công.')),
        );
      } catch (error) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể cập nhật loại vé: $error')),
        );
      }
    } finally {
      nameController.dispose();
      descriptionController.dispose();
      priceController.dispose();
      quantityController.dispose();
    }
  }

  Future<void> _deleteTicketType(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa loại vé'),
        content: Text(
          'Bạn có chắc muốn xóa loại vé "${ticketType.name}" không?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref
          .read(ticketRepositoryProvider)
          .deleteTicketType(eventId, ticketType.id);
      ref.invalidate(organizerEventTicketTypesProvider(eventId));
      ref.invalidate(eventTicketTypesProvider(eventId));

      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Xóa loại vé thành công.')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Không thể xóa loại vé: $error')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    ticketType.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (isEditable) ...[
                  IconButton(
                    tooltip: 'Sửa loại vé',
                    onPressed: () => _editTicketType(context, ref),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Xóa loại vé',
                    onPressed: () => _deleteTicketType(context, ref),
                    icon: Icon(Icons.delete_outline, color: Colors.red),
                  ),
                ],
              ],
            ),
            if (ticketType.description != null &&
                ticketType.description!.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(ticketType.description!),
            ],
            const SizedBox(height: 10),
            Text(
              '${ticketType.price.toStringAsFixed(0)} VND',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                Text('Tổng: ${ticketType.quantity}'),
                Text('Đã bán: ${ticketType.soldQuantity}'),
                Text('Còn lại: ${ticketType.availableQuantity}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
