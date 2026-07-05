class AddressModel {
  final String id;
  final String userId;
  final String name;
  final String phone;
  final String line1;
  final String? line2;
  final String city;
  final String state;
  final String pinCode;
  final bool isDefault;
  final DateTime? createdAt;

  const AddressModel({
    this.id = '',
    this.userId = '',
    required this.name,
    required this.phone,
    required this.line1,
    this.line2,
    required this.city,
    required this.state,
    required this.pinCode,
    this.isDefault = false,
    this.createdAt,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      line1: json['line1'] as String? ?? '',
      line2: json['line2'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      pinCode: json['pin_code'] as String? ?? '',
      isDefault: json['is_default'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'phone': phone,
      'line1': line1,
      'line2': line2,
      'city': city,
      'state': state,
      'pin_code': pinCode,
      'is_default': isDefault,
    };
  }

  // A formatted address string for display
  String get formattedAddress {
    final buffer = StringBuffer();
    buffer.writeln(name);
    buffer.writeln(phone);
    buffer.writeln(line1);
    if (line2 != null && line2!.isNotEmpty) {
      buffer.writeln(line2);
    }
    buffer.writeln('$city, $state - $pinCode');
    return buffer.toString();
  }
}
