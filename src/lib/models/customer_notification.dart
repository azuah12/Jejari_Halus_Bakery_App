enum NotificationType { orderAccepted, orderRejected, statusUpdate }

class CustomerNotification {
  const CustomerNotification({
    required this.id,
    required this.orderReference,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.isDemo = false,
  });

  final String id;
  final String orderReference;
  final String message;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final bool isDemo;

  CustomerNotification copyWith({bool? isRead}) => CustomerNotification(
    id: id,
    orderReference: orderReference,
    message: message,
    type: type,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
    isDemo: isDemo,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'orderReference': orderReference,
    'message': message,
    'type': type.name,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
    'isDemo': isDemo,
  };

  factory CustomerNotification.fromJson(Map<String, Object?> json) {
    return CustomerNotification(
      id: json['id'] as String,
      orderReference: json['orderReference'] as String,
      message: json['message'] as String,
      type: NotificationType.values.byName(json['type'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
      isDemo: json['isDemo'] as bool? ?? false,
    );
  }
}
