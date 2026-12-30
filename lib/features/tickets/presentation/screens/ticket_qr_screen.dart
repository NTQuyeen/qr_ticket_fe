import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/ticket_divider.dart';
import '../../../bookings/data/models/booking_response.dart';

class TicketQrScreen extends StatelessWidget {
  final TicketResponse ticket;

  const TicketQrScreen({super.key, required this.ticket});

  String _formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute • $day/$month/${local.year}';
  }

  ({String label, Color fg, Color bg, List<Color> headerGradient})
  _statusConfig(String status) {
    switch (status.toUpperCase()) {
      case 'VALID':
        return (
          label: 'Còn hiệu lực',
          fg: AppColors.success,
          bg: AppColors.successSoft,
          headerGradient: const [AppColors.primary, AppColors.primaryDark],
        );
      case 'USED':
        return (
          label: 'Đã check-in',
          fg: AppColors.warning,
          bg: AppColors.warningSoft,
          headerGradient: const [Color(0xFF334155), Color(0xFF1E293B)],
        );
      case 'CANCELLED':
        return (
          label: 'Đã hủy',
          fg: AppColors.error,
          bg: AppColors.errorSoft,
          headerGradient: const [Color(0xFFDC2626), Color(0xFF991B1B)],
        );
      default:
        return (
          label: status,
          fg: AppColors.textSecondary,
          bg: AppColors.surfaceMuted,
          headerGradient: const [AppColors.primary, AppColors.primaryDark],
        );
    }
  }

  Future<void> _copyTicketCode(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: ticket.ticketCode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Đã sao chép mã vé.'),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final normalizedStatus = ticket.status.toUpperCase();
    final isCancelled = normalizedStatus == 'CANCELLED';
    final isUsed = normalizedStatus == 'USED';
    final config = _statusConfig(normalizedStatus);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Vé điện tử QR',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.07),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Pass header banner
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: config.headerGradient,
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.confirmation_number_rounded,
                                color: Colors.white70,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              const Flexible(
                                child: Text(
                                  'VÉ SỰ KIỆN',
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              StatusBadge(
                                label: config.label,
                                foregroundColor: config.fg,
                                backgroundColor: config.bg,
                                showDot: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            ticket.eventTitle ?? 'Sự kiện',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                          if (ticket.ticketTypeName != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                ticket.ticketTypeName!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Event metadata section
                    if (ticket.eventStartTime != null ||
                        ticket.eventLocation != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                        child: Column(
                          children: [
                            if (ticket.eventStartTime != null)
                              _PassMetaRow(
                                icon: Icons.schedule_rounded,
                                label: 'Thời gian',
                                value: _formatDateTime(ticket.eventStartTime!),
                              ),
                            if (ticket.eventStartTime != null &&
                                ticket.eventLocation != null)
                              const SizedBox(height: 12),
                            if (ticket.eventLocation != null)
                              _PassMetaRow(
                                icon: Icons.location_on_outlined,
                                label: 'Địa điểm',
                                value: ticket.eventLocation!,
                              ),
                          ],
                        ),
                      ),

                    // Boarding-pass tear line
                    const TicketNotchDivider(
                      notchColor: AppColors.background,
                      dashColor: AppColors.border,
                      notchRadius: 13,
                      height: 28,
                    ),

                    // QR section
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: Column(
                        children: [
                          if (isCancelled)
                            Container(
                              width: 196,
                              height: 196,
                              decoration: BoxDecoration(
                                color: AppColors.errorSoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.error.withValues(
                                    alpha: 0.25,
                                  ),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.cancel_rounded,
                                    color: AppColors.error,
                                    size: 64,
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    'Vé không còn hiệu lực',
                                    style: TextStyle(
                                      color: AppColors.error,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                              child: QrImageView(
                                data: ticket.qrToken,
                                version: QrVersions.auto,
                                size: 216,
                                backgroundColor: Colors.white,
                                errorCorrectionLevel: QrErrorCorrectLevel.M,
                              ),
                            ),
                          const SizedBox(height: 18),

                          // Ticket code copy box
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _copyTicketCode(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceMuted,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Flexible(
                                    child: Text(
                                      ticket.ticketCode,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15.5,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  const Tooltip(
                                    message: 'Sao chép mã vé',
                                    child: Icon(
                                      Icons.copy_rounded,
                                      size: 18,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isCancelled
                                ? 'Vé đã bị hủy và không thể sử dụng tại cổng check-in.'
                                : isUsed
                                ? 'Vé này đã được soát và xác nhận check-in.'
                                : 'Đưa mã QR này cho ban tổ chức để check-in nhanh tại cổng.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13.5,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PassMetaRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _PassMetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
