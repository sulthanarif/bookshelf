class AddressModel {
  final int? id;
  final int userId;
  final String label;
  final String recipientName;
  final String phone;
  final String addressLine;
  final double latitude;
  final double longitude;
  final bool isDefault;

  AddressModel({
    this.id,
    required this.userId,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.addressLine,
    required this.latitude,
    required this.longitude,
    this.isDefault = false,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as int?,
      userId: (json['userId'] ?? json['user_id']) as int,
      label: json['label'] ?? 'Alamat',
      recipientName: json['recipientName'] ?? json['recipient_name'] ?? '',
      phone: json['phone'] ?? '',
      addressLine: json['addressLine'] ?? json['address_line'] ?? '',
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      isDefault: (json['isDefault'] ?? json['is_default']) ?? false,
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'label': label,
      'recipientName': recipientName,
      'phone': phone,
      'addressLine': addressLine,
      'latitude': latitude,
      'longitude': longitude,
      'isDefault': isDefault,
    };
  }

  AddressModel copyWith({
    int? id,
    int? userId,
    String? label,
    String? recipientName,
    String? phone,
    String? addressLine,
    double? latitude,
    double? longitude,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      label: label ?? this.label,
      recipientName: recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      addressLine: addressLine ?? this.addressLine,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}
