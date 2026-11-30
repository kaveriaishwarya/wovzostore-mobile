class CustomerAddressModel {
  final String id;
  final String customerId;
  final String label;
  final String fullName;
  final String phoneNumber;
  final String line1;
  final String? line2;
  final String city;
  final String state;
  final String pinCode;
  final bool isDefault;

  const CustomerAddressModel({
    required this.id,
    required this.customerId,
    required this.label,
    required this.fullName,
    required this.phoneNumber,
    required this.line1,
    this.line2,
    required this.city,
    required this.state,
    required this.pinCode,
    this.isDefault = false,
  });

  factory CustomerAddressModel.fromJson(Map<String, dynamic> json) {
    return CustomerAddressModel(
      id: json['id'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      label: json['label'] as String? ?? 'Home',
      fullName: json['fullName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      line1: json['line1'] as String? ?? '',
      line2: json['line2'] as String?,
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      pinCode: json['pinCode'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'label': label,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'line1': line1,
      'line2': line2,
      'city': city,
      'state': state,
      'pinCode': pinCode,
      'isDefault': isDefault,
    };
  }

  String get formattedAddress {
    final parts = [
      line1,
      if (line2 != null && line2!.isNotEmpty) line2!,
      city,
      '$state - $pinCode',
    ];
    return parts.join(', ');
  }
}
