import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/address.dart';
import '../services/auth_service.dart';
import '../src/providers.dart';

class MyAddressesPage extends ConsumerWidget {
  const MyAddressesPage({super.key});

  int _userId(WidgetRef ref) {
    final auth = ref.read(authProvider);
    return auth.user?.id ?? 1;
  }

  Future<void> _openAddressForm(
    BuildContext context,
    WidgetRef ref, {
    AddressModel? address,
  }) async {
    final labelController = TextEditingController(text: address?.label ?? '');
    final recipientController =
        TextEditingController(text: address?.recipientName ?? '');
    final phoneController = TextEditingController(text: address?.phone ?? '');
    final addressController =
        TextEditingController(text: address?.addressLine ?? '');
    bool isDefault = address?.isDefault ?? false;
    bool isSaving = false;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (context, setState) {
              Future<void> submit() async {
                final label = labelController.text.trim();
                final recipient = recipientController.text.trim();
                final phone = phoneController.text.trim();
                final addressLine = addressController.text.trim();

                if (label.isEmpty || recipient.isEmpty || addressLine.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Lengkapi data alamat.')),
                  );
                  return;
                }

                setState(() => isSaving = true);
                final api = ref.read(apiServiceProvider);
                final payload = {
                  'userId': _userId(ref),
                  'label': label,
                  'recipientName': recipient,
                  'phone': phone,
                  'addressLine': addressLine,
                  'latitude': address?.latitude ?? 0,
                  'longitude': address?.longitude ?? 0,
                  'isDefault': isDefault,
                };

                try {
                  if (address?.id != null) {
                    await api.updateAddress(address!.id!, payload);
                  } else {
                    await api.createAddress(payload);
                  }
                  // Refresh addresses after saving
                  ref.invalidate(addressesProvider(_userId(ref)));
                  Navigator.pop(context, true);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan alamat: $e')),
                  );
                } finally {
                  if (context.mounted) setState(() => isSaving = false);
                }
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    address == null ? 'Tambah alamat' : 'Edit alamat',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: labelController,
                    decoration: const InputDecoration(labelText: 'Label'),
                  ),
                  TextField(
                    controller: recipientController,
                    decoration:
                        const InputDecoration(labelText: 'Nama penerima'),
                  ),
                  TextField(
                    controller: phoneController,
                    decoration:
                        const InputDecoration(labelText: 'Nomor telepon'),
                    keyboardType: TextInputType.phone,
                  ),
                  TextField(
                    controller: addressController,
                    decoration:
                        const InputDecoration(labelText: 'Alamat lengkap'),
                    maxLines: 2,
                  ),
                  SwitchListTile(
                    value: isDefault,
                    onChanged: (value) => setState(() => isDefault = value),
                    title: const Text('Jadikan default'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : submit,
                      child: isSaving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Simpan'),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    if (saved == true) {
      ref.invalidate(addressesProvider(_userId(ref)));
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    AddressModel address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus alamat'),
        content: Text('Yakin hapus "${address.label}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true && address.id != null) {
      final api = ref.read(apiServiceProvider);
      final success = await api.deleteAddress(address.id!);
      if (!context.mounted) return;
      if (success) {
        ref.invalidate(addressesProvider(_userId(ref)));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alamat dihapus')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menghapus alamat')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = _userId(ref);
    final addressesAsync = ref.watch(addressesProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Addresses'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(addressesProvider(userId));
          await ref.read(addressesProvider(userId).future);
        },
        child: addressesAsync.when(
          data: (addresses) {
            if (addresses.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 80),
                  Center(child: Text('Belum ada alamat tersimpan')),
                ],
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: addresses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final address = addresses[index];
                return Card(
                  child: ListTile(
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${address.label} \u2022 ${address.recipientName}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (address.isDefault)
                          const Chip(
                            label: Text(
                              'Default',
                              style: TextStyle(fontSize: 12),
                            ),
                            backgroundColor: Color(0xFFE0E7FF),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(address.addressLine),
                        const SizedBox(height: 4),
                        if (address.phone.isNotEmpty)
                          Text('Telp: ${address.phone}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () =>
                              _openAddressForm(context, ref, address: address),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => _confirmDelete(context, ref, address),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => ListView(
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.3),
              Center(child: Text('Gagal memuat alamat: $e')),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddressForm(context, ref),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('Tambah alamat'),
      ),
    );
  }
}
