import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pages/payment_page.dart';
import '../src/providers.dart';
import '../services/auth_service.dart';

class CheckoutPage extends ConsumerStatefulWidget {
  const CheckoutPage({super.key});

  @override
  ConsumerState<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends ConsumerState<CheckoutPage> {
  static const double _courierFee = 20.0;
  String _paymentMethod = 'gopay';
  int? _selectedAddressId;
  bool _isCheckoutLoading = false;

  int _currentUserId() {
    final auth = ref.read(authProvider);
    return auth.user?.id ?? 1;
  }

  Future<void> _checkout() async {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty || _selectedAddressId == null) return;
    final subtotal = ref.read(cartTotalProvider);
    final totalAmount = subtotal + _courierFee;
    setState(() {
      _isCheckoutLoading = true;
    });
    int? orderId;
    await _withLoading('Memproses checkout...', () async {
      final api = ref.read(apiServiceProvider);
      final payload = {
        'userId': _currentUserId(),
        'addressId': _selectedAddressId,
        'paymentMethod': _paymentMethod,
        'items': cart
            .map((item) => {
                  'bookId': int.tryParse(item.book.id) ?? 0,
                  'quantity': item.quantity,
                })
            .toList(),
      };
      final result = await api.checkout(payload);
      if (result['success'] == true) {
        final order = result['order'];
        orderId = order['id'] as int?;
        ref.read(cartProvider.notifier).clearCart();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Checkout gagal')),
        );
      }
    });
    if (!mounted) return;
    setState(() {
      _isCheckoutLoading = false;
    });
    if (orderId != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentPage(
            orderId: orderId!,
            method: _paymentMethod,
            amount: totalAmount,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = _currentUserId();
    final addressesAsync = ref.watch(addressesProvider(userId));
    final cart = ref.watch(cartProvider);
    final subtotal = ref.watch(cartTotalProvider);
    final grandTotal = subtotal + _courierFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Alamat',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            addressesAsync.when(
              data: (addresses) {
                if (addresses.isEmpty) {
                  return const Text('Belum ada alamat tersimpan.');
                }
                if (_selectedAddressId == null) {
                  _selectedAddressId = addresses.first.id;
                }
                final selected = addresses.firstWhere(
                  (address) => address.id == _selectedAddressId,
                  orElse: () => addresses.first,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<int>(
                      value: _selectedAddressId,
                      decoration: const InputDecoration(
                        labelText: 'Pilih alamat',
                        border: OutlineInputBorder(),
                      ),
                      items: addresses
                          .map(
                            (address) => DropdownMenuItem<int>(
                              value: address.id,
                              child: Text(
                                '${address.label} - ${address.recipientName}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedAddressId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${selected.label} - ${selected.recipientName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(selected.addressLine),
                            if (selected.phone.isNotEmpty)
                              Text('Telp: ${selected.phone}'),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Gagal memuat alamat: $e'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Ringkasan Produk',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            if (cart.isEmpty)
              const Text('Keranjang kosong.')
            else ...[
              ...cart.map(
                (item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.book.title),
                  subtitle: Text('Qty: ${item.quantity}'),
                  trailing: Text(
                    'Rp ${(item.book.price * item.quantity).toStringAsFixed(2)}',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Column(
              children: [
                RadioListTile<String>(
                  value: 'gopay',
                  groupValue: _paymentMethod,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                  title: const Text('GoPay'),
                ),
                RadioListTile<String>(
                  value: 'qris',
                  groupValue: _paymentMethod,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                  title: const Text('QRIS'),
                ),
                RadioListTile<String>(
                  value: 'bank_transfer',
                  groupValue: _paymentMethod,
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                  title: const Text('Bank Transfer'),
                ),
              ],
            ),
            const Divider(),
            ListTile(
              title: const Text('Kurir Toko'),
              subtitle: const Text('Biaya pengiriman tetap (Rupiah Redenominasi)'),
              trailing: Text('Rp ${_courierFee.toStringAsFixed(0)}'),
            ),
            ListTile(
              title: const Text(
                'Total',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: Text('Rp ${grandTotal.toStringAsFixed(2)}'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isCheckoutLoading ? null : _checkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
              ),
              child: _isCheckoutLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Buat Checkout'),
            ),
          ],
        ),
      ),
    );
  }
}

extension _Loader on _CheckoutPageState {
  Future<void> _withLoading(String message, Future<void> Function() task) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
    try {
      await task();
    } finally {
      if (mounted) Navigator.pop(context);
    }
  }
}
