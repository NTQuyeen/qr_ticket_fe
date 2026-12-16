import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../bookings/data/models/booking_response.dart';

class TicketQrScreen extends StatelessWidget {
  final TicketResponse ticket;

  const TicketQrScreen({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final isCancelled = ticket.status == 'CANCELLED';
    final isUsed = ticket.status == 'USED';

    return Scaffold(
      appBar: AppBar(title: const Text('Mã QR vé của bạn')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'VÉ SỰ KIỆN',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  if (isCancelled)
                    const Icon(Icons.cancel, color: Colors.red, size: 100)
                  else
                    QrImageView(
                      data: ticket.qrToken,
                      version: QrVersions.auto,
                      size: 230,
                      backgroundColor: Colors.white,
                      errorCorrectionLevel: QrErrorCorrectLevel.M,
                    ),
                  const SizedBox(height: 20),
                  Text(
                    'Mã vé: ${ticket.ticketCode}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Trạng thái: ${ticket.status}',
                    style: TextStyle(
                      color: isCancelled
                          ? Colors.red
                          : isUsed
                          ? Colors.orange
                          : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isCancelled)
                    const Text(
                      'Vé đã bị hủy và không thể sử dụng.',
                      textAlign: TextAlign.center,
                    )
                  else if (isUsed)
                    const Text(
                      'Vé đã được check-in.',
                      textAlign: TextAlign.center,
                    )
                  else
                    const Text(
                      'Đưa mã QR này cho ban tổ chức để check-in.',
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
