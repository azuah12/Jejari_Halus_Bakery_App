// FR-SUS-01 [SDG 12.3]: planned quantity against accepted orders for one day.

/// Order statuses (FR-10) that mean the owner has accepted the order.
/// 'Order Received' is still pending and 'Rejected' never counts.
const Set<String> acceptedStatuses = {
  'Awaiting Payment Confirmation',
  'Order Confirmed',
  'Preparing Order',
  'Ready for Pickup',
  'Out for Delivery',
  'Completed',
};

class Product {
  final String id;
  final String name;

  const Product({required this.id, required this.name});
}

class OrderLine {
  final String productId;
  final int quantity;
  final String status;

  /// Required date of a preorder, or the order date of an immediate order.
  final DateTime dueDate;

  const OrderLine({
    required this.productId,
    required this.quantity,
    required this.status,
    required this.dueDate,
  });
}

class DemandRow {
  final Product product;
  final int planned;
  final int accepted;

  const DemandRow({
    required this.product,
    required this.planned,
    required this.accepted,
  });

  /// Negative when more has been accepted than planned.
  int get left => planned - accepted;
}

DateTime dayOf(DateTime date) => DateTime(date.year, date.month, date.day);

List<DemandRow> buildDemandRows({
  required List<Product> products,
  required Map<String, int> planned,
  required List<OrderLine> orders,
  required DateTime date,
}) {
  final day = dayOf(date);
  return [
    for (final product in products)
      DemandRow(
        product: product,
        planned: planned[product.id] ?? 0,
        accepted: orders
            .where(
              (order) =>
                  order.productId == product.id &&
                  dayOf(order.dueDate) == day &&
                  acceptedStatuses.contains(order.status),
            )
            .fold(0, (total, order) => total + order.quantity),
      ),
  ];
}
