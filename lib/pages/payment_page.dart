import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../src/providers.dart';

class PaymentPage extends ConsumerStatefulWidget {
  const PaymentPage({
    super.key,
    required this.orderId,
    required this.method,
    required this.amount,
  });

  final int orderId;
  final String method;
  final double amount;

  @override
  ConsumerState<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  bool _isPaying = false;
  bool _isPaid = false;

  Future<void> _markAsPaid() async {
    if (_isPaid || _isPaying) return;
    setState(() => _isPaying = true);
    final api = ref.read(apiServiceProvider);
    try {
      final result = await api.payOrder(widget.orderId);
      final status = result['status'];
      final success = result['success'] == true ||
          status == 'paid' ||
          status == 'lunas';
      if (!success) {
        throw Exception(result['message'] ?? 'Gagal memperbarui pembayaran');
      }
      if (!mounted) return;
      setState(() {
        _isPaid = true;
        _isPaying = false;
      });
      await _showPaidAnimation();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isPaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal konfirmasi pembayaran: $e')),
      );
    }
  }

  Future<void> _showPaidAnimation() async {
    if (!mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Lunas',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (context, animation, secondaryAnimation) {
        return GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Material(
            type: MaterialType.transparency,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 28,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x5522C55E),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.check_circle, color: Colors.white, size: 60),
                    SizedBox(height: 10),
                    Text(
                      'Lunas',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Pembayaran berhasil',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: curved, child: child),
        );
      },
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.receipt_long_outlined),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('Rp ${widget.amount.toStringAsFixed(2)}'),
                ],
              ),
            ),
            if (_isPaid)
              const Chip(
                label: Text('Lunas'),
                backgroundColor: Color(0xFFE7F9EF),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGopay() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'GoPay',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text('Mengarahkan ke aplikasi GoPay...'),
            SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.phone_android, size: 36),
                SizedBox(width: 12),
                Expanded(child: Text('Selesaikan pembayaran di aplikasi GoPay.')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQris() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'QRIS',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: const [
                  Icon(Icons.qr_code_2, size: 140),
                  SizedBox(height: 8),
                  Text('Screenshot QRIS untuk bayar'),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Total yang harus dibayar: Rp ${widget.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankTransfer() {
    const accountNumber = '121081029';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bank Transfer',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 12),
            const Text('Atas nama: PT Usahain Dulu'),
            const SizedBox(height: 6),
            const Text('Bank: BCA'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'No. Rekening: $accountNumber',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  onPressed: () async {
                    await Clipboard.setData(
                      const ClipboardData(text: accountNumber),
                    );
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nomor rekening disalin')),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Total yang harus dibayar: Rp ${widget.amount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodContent() {
    switch (widget.method) {
      case 'gopay':
        return _buildGopay();
      case 'qris':
        return _buildQris();
      case 'bank_transfer':
      default:
        return _buildBankTransfer();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(),
            const SizedBox(height: 16),
            _buildMethodContent(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isPaying || _isPaid ? null : _markAsPaid,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: _isPaying
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isPaid ? 'Sudah Lunas' : 'Aku sudah bayar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
