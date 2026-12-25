import 'payment_receipt.dart';

class OrderDraft {
  final String customerName;
  final String customerPhone;
  final String orderType;
  final String fulfilmentMethod;
  final String? deliveryAddress;
  final DateTime? requiredDate;
  final double totalAmount;
  final String? paymentMethod;
  final PaymentReceipt? paymentReceipt;

  const OrderDraft({
    required this.customerName,
    required this.customerPhone,
    required this.orderType,
    required this.fulfilmentMethod,
    this.deliveryAddress,
    this.requiredDate,
    required this.totalAmount,
    this.paymentMethod,
    this.paymentReceipt,
  });

  OrderDraft withPayment({
    required String paymentMethod,
    PaymentReceipt? receipt,
  }) => OrderDraft(
    customerName: customerName,
    customerPhone: customerPhone,
    orderType: orderType,
    fulfilmentMethod: fulfilmentMethod,
    deliveryAddress: deliveryAddress,
    requiredDate: requiredDate,
    totalAmount: totalAmount,
    paymentMethod: paymentMethod,
    paymentReceipt: receipt,
  );
}
