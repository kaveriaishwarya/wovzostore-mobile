enum SupportTicketCategory {
  orderIssue(1, 'Order Issue'),
  paymentIssue(2, 'Payment Issue'),
  deliveryIssue(3, 'Delivery Issue'),
  returnAndRefund(4, 'Return & Refund'),
  productIssue(5, 'Product Issue'),
  accountIssue(6, 'Account Issue'),
  other(7, 'Other');

  final int value;
  final String label;
  const SupportTicketCategory(this.value, this.label);

  static SupportTicketCategory fromValue(dynamic raw) {
    final intVal = raw is int ? raw : int.tryParse(raw?.toString() ?? '') ?? 7;
    return SupportTicketCategory.values.firstWhere(
      (e) => e.value == intVal || e.name.toLowerCase() == raw?.toString().toLowerCase(),
      orElse: () => SupportTicketCategory.other,
    );
  }
}

enum SupportTicketPriority {
  low(1, 'Low'),
  normal(2, 'Normal'),
  high(3, 'High'),
  urgent(4, 'Urgent');

  final int value;
  final String label;
  const SupportTicketPriority(this.value, this.label);

  static SupportTicketPriority fromValue(dynamic raw) {
    final intVal = raw is int ? raw : int.tryParse(raw?.toString() ?? '') ?? 2;
    return SupportTicketPriority.values.firstWhere(
      (e) => e.value == intVal || e.name.toLowerCase() == raw?.toString().toLowerCase(),
      orElse: () => SupportTicketPriority.normal,
    );
  }
}

enum SupportTicketStatus {
  open(1, 'Open'),
  inProgress(2, 'In Progress'),
  waitingForCustomer(3, 'Waiting for Customer'),
  resolved(4, 'Resolved'),
  closed(5, 'Closed');

  final int value;
  final String label;
  const SupportTicketStatus(this.value, this.label);

  static SupportTicketStatus fromValue(dynamic raw) {
    final intVal = raw is int ? raw : int.tryParse(raw?.toString() ?? '') ?? 1;
    return SupportTicketStatus.values.firstWhere(
      (e) => e.value == intVal || e.name.toLowerCase() == raw?.toString().toLowerCase(),
      orElse: () => SupportTicketStatus.open,
    );
  }
}

enum SupportMessageSenderType {
  customer(1, 'Customer'),
  admin(2, 'Staff'),
  system(3, 'System');

  final int value;
  final String label;
  const SupportMessageSenderType(this.value, this.label);

  static SupportMessageSenderType fromValue(dynamic raw) {
    final intVal = raw is int ? raw : int.tryParse(raw?.toString() ?? '') ?? 1;
    return SupportMessageSenderType.values.firstWhere(
      (e) => e.value == intVal || e.name.toLowerCase() == raw?.toString().toLowerCase(),
      orElse: () => SupportMessageSenderType.customer,
    );
  }
}

class SupportTicketSummaryModel {
  final String id;
  final String storeId;
  final String ticketNumber;
  final String customerId;
  final String customerName;
  final String? orderId;
  final String? orderNumber;
  final SupportTicketCategory category;
  final SupportTicketPriority priority;
  final SupportTicketStatus status;
  final String subject;
  final String? assignedToUserId;
  final String? assignedToName;
  final DateTime createdAtUtc;
  final DateTime? updatedAtUtc;
  final DateTime? lastReplyAtUtc;

  const SupportTicketSummaryModel({
    required this.id,
    required this.storeId,
    required this.ticketNumber,
    required this.customerId,
    required this.customerName,
    this.orderId,
    this.orderNumber,
    required this.category,
    required this.priority,
    required this.status,
    required this.subject,
    this.assignedToUserId,
    this.assignedToName,
    required this.createdAtUtc,
    this.updatedAtUtc,
    this.lastReplyAtUtc,
  });

  factory SupportTicketSummaryModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketSummaryModel(
      id: json['id']?.toString() ?? '',
      storeId: json['storeId']?.toString() ?? '',
      ticketNumber: json['ticketNumber']?.toString() ?? '',
      customerId: json['customerId']?.toString() ?? '',
      customerName: json['customerName']?.toString() ?? 'Customer',
      orderId: json['orderId']?.toString(),
      orderNumber: json['orderNumber']?.toString(),
      category: SupportTicketCategory.fromValue(json['category']),
      priority: SupportTicketPriority.fromValue(json['priority']),
      status: SupportTicketStatus.fromValue(json['status']),
      subject: json['subject']?.toString() ?? '',
      assignedToUserId: json['assignedToUserId']?.toString(),
      assignedToName: json['assignedToName']?.toString(),
      createdAtUtc: DateTime.tryParse(json['createdAtUtc']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      updatedAtUtc: json['updatedAtUtc'] != null
          ? DateTime.tryParse(json['updatedAtUtc'].toString())
          : null,
      lastReplyAtUtc: json['lastReplyAtUtc'] != null
          ? DateTime.tryParse(json['lastReplyAtUtc'].toString())
          : null,
    );
  }
}

class SupportTicketMessageModel {
  final String id;
  final String supportTicketId;
  final String senderUserId;
  final String senderName;
  final SupportMessageSenderType senderType;
  final String body;
  final bool isInternal;
  final DateTime createdAtUtc;

  const SupportTicketMessageModel({
    required this.id,
    required this.supportTicketId,
    required this.senderUserId,
    required this.senderName,
    required this.senderType,
    required this.body,
    required this.isInternal,
    required this.createdAtUtc,
  });

  factory SupportTicketMessageModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessageModel(
      id: json['id']?.toString() ?? '',
      supportTicketId: json['supportTicketId']?.toString() ?? '',
      senderUserId: json['senderUserId']?.toString() ?? '',
      senderName: json['senderName']?.toString() ?? 'Staff',
      senderType: SupportMessageSenderType.fromValue(json['senderType']),
      body: json['body']?.toString() ?? '',
      isInternal: json['isInternal'] is bool ? json['isInternal'] as bool : false,
      createdAtUtc: DateTime.tryParse(json['createdAtUtc']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

class SupportTicketAttachmentModel {
  static const int maxFileSizeBytes = 5 * 1024 * 1024;
  static const List<String> allowedExtensions = ['.png', '.jpg', '.jpeg', '.webp', '.pdf'];

  final String id;
  final String supportTicketId;
  final String? supportTicketMessageId;
  final String fileName;
  final String contentType;
  final int fileSizeBytes;
  final String downloadUrl;
  final DateTime createdAtUtc;

  const SupportTicketAttachmentModel({
    required this.id,
    required this.supportTicketId,
    this.supportTicketMessageId,
    required this.fileName,
    required this.contentType,
    required this.fileSizeBytes,
    required this.downloadUrl,
    required this.createdAtUtc,
  });

  bool get isImage => contentType.toLowerCase().startsWith('image/');
  bool get isPdf => contentType.toLowerCase() == 'application/pdf' || fileName.toLowerCase().endsWith('.pdf');

  String get formattedSize {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  /// Validates filename extension and size against backend limits (5 MB, PNG/JPG/JPEG/WEBP/PDF).
  static String? validateFile(String fileName, int sizeBytes) {
    final trimmed = fileName.trim();
    if (trimmed.isEmpty || trimmed.contains('..')) {
      return 'Invalid attachment file name.';
    }
    final lower = trimmed.toLowerCase();
    final hasValidExt = allowedExtensions.any((ext) => lower.endsWith(ext));
    if (!hasValidExt) {
      return 'Only PNG, JPG, JPEG, WEBP, and PDF attachments are allowed.';
    }
    if (sizeBytes <= 0 || sizeBytes > maxFileSizeBytes) {
      return 'Attachment must be between 1 byte and 5 MB.';
    }
    return null;
  }

  static String inferContentType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) return 'application/pdf';
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  factory SupportTicketAttachmentModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketAttachmentModel(
      id: json['id']?.toString() ?? '',
      supportTicketId: json['supportTicketId']?.toString() ?? '',
      supportTicketMessageId: json['supportTicketMessageId']?.toString(),
      fileName: json['fileName']?.toString() ?? '',
      contentType: json['contentType']?.toString() ?? 'application/octet-stream',
      fileSizeBytes: json['fileSizeBytes'] is int
          ? json['fileSizeBytes'] as int
          : int.tryParse(json['fileSizeBytes']?.toString() ?? '0') ?? 0,
      downloadUrl: json['downloadUrl']?.toString() ?? '',
      createdAtUtc: DateTime.tryParse(json['createdAtUtc']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }
}

class SupportTicketDetailModel extends SupportTicketSummaryModel {
  final String description;
  final List<SupportTicketMessageModel> messages;
  final List<SupportTicketAttachmentModel> attachments;

  const SupportTicketDetailModel({
    required super.id,
    required super.storeId,
    required super.ticketNumber,
    required super.customerId,
    required super.customerName,
    super.orderId,
    super.orderNumber,
    required super.category,
    required super.priority,
    required super.status,
    required super.subject,
    super.assignedToUserId,
    super.assignedToName,
    required super.createdAtUtc,
    super.updatedAtUtc,
    super.lastReplyAtUtc,
    required this.description,
    required this.messages,
    required this.attachments,
  });

  factory SupportTicketDetailModel.fromJson(Map<String, dynamic> json) {
    final base = SupportTicketSummaryModel.fromJson(json);
    final rawMessages = json['messages'] as List<dynamic>? ?? [];
    final rawAttachments = json['attachments'] as List<dynamic>? ?? [];

    return SupportTicketDetailModel(
      id: base.id,
      storeId: base.storeId,
      ticketNumber: base.ticketNumber,
      customerId: base.customerId,
      customerName: base.customerName,
      orderId: base.orderId,
      orderNumber: base.orderNumber,
      category: base.category,
      priority: base.priority,
      status: base.status,
      subject: base.subject,
      assignedToUserId: base.assignedToUserId,
      assignedToName: base.assignedToName,
      createdAtUtc: base.createdAtUtc,
      updatedAtUtc: base.updatedAtUtc,
      lastReplyAtUtc: base.lastReplyAtUtc,
      description: json['description']?.toString() ?? '',
      messages: rawMessages
          .whereType<Map<String, dynamic>>()
          .map(SupportTicketMessageModel.fromJson)
          .toList(),
      attachments: rawAttachments
          .whereType<Map<String, dynamic>>()
          .map(SupportTicketAttachmentModel.fromJson)
          .toList(),
    );
  }
}
