import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../src/providers.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';

class AlertDialogs {
  // Confirmation Dialog
  static Future<bool?> showConfirmationDialog(
    BuildContext context, {
    required String title,
    required String content,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.help_outline, color: Colors.orange),
            SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1A237E)),
            child: Text(confirmText, style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Success Dialog
  static void showSuccessDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Error Dialog
  static void showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error, color: Colors.red, size: 28),
            SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Info Dialog
  static void showInfoDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.info, color: Colors.blue, size: 28),
            SizedBox(width: 8),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Loading Dialog
  static void showLoadingDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A237E)),
            ),
            SizedBox(width: 20),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  // Custom Dialog with Image
  static void showImageDialog(
    BuildContext context, {
    required String title,
    required String imagePath,
    required String description,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imagePath,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFF1A237E),
                        ),
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey[200],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, size: 48, color: Colors.grey),
                        Text('Failed to load image'),
                      ],
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 16),
            Text(description),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }
}

// Options/Settings Dialog Widget
class SettingsDialog extends ConsumerStatefulWidget {
  @override
  _SettingsDialogState createState() => _SettingsDialogState();
}

class _SettingsDialogState extends ConsumerState<SettingsDialog> {
  final _addrLabel = TextEditingController(text: 'Alamat');
  final _addrRecipient = TextEditingController(text: 'Nama Penerima');
  final _addrPhone = TextEditingController(text: '08XXXXXXXXXX');
  final _addrLine = TextEditingController();
  final _addrLat = TextEditingController(text: '-6.2000');
  final _addrLng = TextEditingController(text: '106.8166');
  bool _savingAddress = false;

  @override
  void dispose() {
    _addrLabel.dispose();
    _addrRecipient.dispose();
    _addrPhone.dispose();
    _addrLine.dispose();
    _addrLat.dispose();
    _addrLng.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final auth = ref.watch(authProvider);
    final userId = auth.user?.id;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.settings, color: Color(0xFF1A237E)),
          SizedBox(width: 8),
          Text('Settings'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Notifications Toggle
            SwitchListTile(
              title: Text('Notifications'),
              subtitle: Text('Receive book recommendations'),
              value: settings.notifications,
              activeColor: Color(0xFF1A237E),
              onChanged: (value) {
                ref.read(settingsProvider.notifier).updateNotifications(value);
                StorageService.instance.setNotifications(value);
              },
            ),

            // Auto Download Toggle
            SwitchListTile(
              title: Text('Auto Download'),
              subtitle: Text('Automatically download book previews'),
              value: settings.autoDownload,
              activeColor: Color(0xFF1A237E),
              onChanged: (value) {
                ref.read(settingsProvider.notifier).updateAutoDownload(value);
                StorageService.instance.setAutoDownload(value);
              },
            ),

            // Language Dropdown
            ListTile(
              title: Text('Language'),
              subtitle: DropdownButton<String>(
                value: settings.language,
                isExpanded: true,
                items: ['English', 'Indonesian', 'Spanish', 'French']
                    .map(
                      (lang) =>
                          DropdownMenuItem(value: lang, child: Text(lang)),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    ref.read(settingsProvider.notifier).updateLanguage(value);
                    StorageService.instance.setLanguage(value);
                  }
                },
              ),
            ),

            // Font Size Slider
            ListTile(
              title: Text('Font Size'),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${settings.fontSize.round()}px'),
                  Slider(
                    value: settings.fontSize,
                    min: 12.0,
                    max: 20.0,
                    divisions: 8,
                    activeColor: Color(0xFF1A237E),
                    onChanged: (value) {
                      ref.read(settingsProvider.notifier).updateFontSize(value);
                      StorageService.instance.setFontSize(value);
                    },
                  ),
                ],
              ),
            ),

            // Dark Mode Toggle
            SwitchListTile(
              title: Text('Dark Mode'),
              subtitle: Text('Use dark theme'),
              value: settings.darkMode,
              activeColor: Color(0xFF1A237E),
              onChanged: (value) {
                ref.read(settingsProvider.notifier).updateDarkMode(value);
                ref.read(themeProvider.notifier).state = value;
                StorageService.instance.setDarkMode(value);
              },
            ),
            if (userId != null) ...[
              const Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Alamat Tersimpan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ref.watch(addressesProvider(userId)).when(
                    data: (addresses) => Column(
                      children: [
                        ...addresses.map(
                          (a) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('${a.label} • ${a.recipientName}'),
                            subtitle: Text(
                              '${a.addressLine}\n(${a.latitude}, ${a.longitude})',
                            ),
                            isThreeLine: true,
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                final api = ref.read(apiServiceProvider);
                                final ok = await api.deleteAddress(a.id!);
                                if (ok) {
                                  ref.invalidate(addressesProvider(userId));
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildAddressForm(userId),
                      ],
                    ),
                    loading: () => const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    ),
                    error: (e, _) => Text('Gagal memuat alamat: $e'),
                  ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            ref.read(settingsProvider.notifier).resetSettings();
          },
          child: Text('Reset'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(),
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1A237E)),
          child: Text('Done', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  Widget _buildAddressForm(int userId) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tambah alamat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        TextField(
          controller: _addrLabel,
          decoration: const InputDecoration(labelText: 'Label (Rumah/Kantor)'),
        ),
        TextField(
          controller: _addrRecipient,
          decoration: const InputDecoration(labelText: 'Nama penerima'),
        ),
        TextField(
          controller: _addrPhone,
          decoration: const InputDecoration(labelText: 'No. HP'),
          keyboardType: TextInputType.phone,
        ),
        TextField(
          controller: _addrLine,
          decoration: const InputDecoration(labelText: 'Alamat lengkap'),
          maxLines: 2,
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _addrLat,
                decoration: const InputDecoration(labelText: 'Lat'),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _addrLng,
                decoration: const InputDecoration(labelText: 'Lng'),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: _savingAddress
              ? null
              : () async {
                  setState(() => _savingAddress = true);
                  final api = ref.read(apiServiceProvider);
                  await api.createAddress({
                    'userId': userId,
                    'label': _addrLabel.text.trim().isEmpty
                        ? 'Alamat'
                        : _addrLabel.text.trim(),
                    'recipientName': _addrRecipient.text.trim(),
                    'phone': _addrPhone.text.trim(),
                    'addressLine': _addrLine.text.trim(),
                    'latitude': double.tryParse(_addrLat.text) ?? -6.2,
                    'longitude': double.tryParse(_addrLng.text) ?? 106.8166,
                    'isDefault': false,
                  });
                  ref.invalidate(addressesProvider(userId));
                  setState(() => _savingAddress = false);
                },
          child: _savingAddress
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Simpan alamat'),
        ),
      ],
    );
  }
}

// Loading Widget
class LoadingWidget extends StatelessWidget {
  final String message;
  final bool isVisible;

  const LoadingWidget({Key? key, required this.message, this.isVisible = true})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return SizedBox.shrink();

    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1A237E)),
                ),
                SizedBox(height: 16),
                Text(message),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Image with Loading and Error States
class BookImage extends StatefulWidget {
  final String imageUrl;
  final double width;
  final double height;
  final BoxFit fit;

  const BookImage({
    Key? key,
    required this.imageUrl,
    this.width = 160,
    this.height = 140,
    this.fit = BoxFit.cover,
  }) : super(key: key);

  @override
  _BookImageState createState() => _BookImageState();
}

class _BookImageState extends State<BookImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      child: Image.network(
        widget.imageUrl,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            _animationController.forward();
            return FadeTransition(opacity: _animation, child: child);
          }

          final progress = loadingProgress.expectedTotalBytes != null
              ? loadingProgress.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
              : null;

          return Container(
            color: Colors.grey[200],
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color(0xFF1A237E),
                    ),
                  ),
                  if (progress != null) ...[
                    SizedBox(height: 8),
                    Text('${(progress * 100).round()}%'),
                  ],
                ],
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey[200],
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image, size: 48, color: Colors.grey),
                SizedBox(height: 4),
                Text(
                  'Image failed to load',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
