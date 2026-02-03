/// Modelo para Perfumes Encargados (Pedidos)
class Order {
  final String id;
  final String perfumeName; // Nombre del perfume encargado
  final double quantity;
  final double agreedPrice; // Precio acordado
  final String? clientName; // Nombre del cliente
  final DateTime orderDate; // Fecha de encargo
  final DateTime? expectedDeliveryDate; // Fecha esperada de entrega
  final String status; // "pendiente", "en_proceso", "entregado", "cancelado"
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Order({
    required this.id,
    required this.perfumeName,
    required this.quantity,
    required this.agreedPrice,
    this.clientName,
    required this.orderDate,
    this.expectedDeliveryDate,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Total acordado por el encargo
  double get totalPrice => quantity * agreedPrice;

  /// ¿Está entregado?
  bool get isDelivered => status == "entregado";

  /// ¿Está pendiente?
  bool get isPending => status == "pendiente";

  Order copyWith({
    String? id,
    String? perfumeName,
    double? quantity,
    double? agreedPrice,
    String? clientName,
    DateTime? orderDate,
    DateTime? expectedDeliveryDate,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      perfumeName: perfumeName ?? this.perfumeName,
      quantity: quantity ?? this.quantity,
      agreedPrice: agreedPrice ?? this.agreedPrice,
      clientName: clientName ?? this.clientName,
      orderDate: orderDate ?? this.orderDate,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'perfumeName': perfumeName,
      'quantity': quantity,
      'agreedPrice': agreedPrice,
      'clientName': clientName,
      'orderDate': orderDate.toIso8601String(),
      'expectedDeliveryDate': expectedDeliveryDate?.toIso8601String(),
      'status': status,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      perfumeName: json['perfumeName'],
      quantity: json['quantity'],
      agreedPrice: json['agreedPrice'],
      clientName: json['clientName'],
      orderDate: DateTime.parse(json['orderDate']),
      expectedDeliveryDate: json['expectedDeliveryDate'] != null
          ? DateTime.parse(json['expectedDeliveryDate'])
          : null,
      status: json['status'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
