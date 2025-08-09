class PaymentData {
  final String merchant;
  final String itemDescription;
  final double price;
  final String qrData;

  PaymentData({
    required this.merchant,
    required this.itemDescription,
    required this.price,
    required this.qrData,
  });

  factory PaymentData.fromQrCode(String qrData) {
    try {
      final parts = qrData.split('|');
      final merchantPart = parts.firstWhere((p) => p.startsWith('merchant:'));
      final itemPart = parts.firstWhere((p) => p.startsWith('item:'));
      final pricePart = parts.firstWhere((p) => p.startsWith('price:'));

      return PaymentData(
        merchant: merchantPart.substring(9),
        itemDescription: itemPart.substring(5),
        price: double.parse(pricePart.substring(6)),
        qrData: qrData,
      );
    } catch (e) {
      throw FormatException('Invalid QR code format');
    }
  }

  Map<String, dynamic> toJson() => {
    'merchant': merchant,
    'itemDescription': itemDescription,
    'price': price,
    'qrData': qrData,
  };

  factory PaymentData.fromJson(Map<String, dynamic> json) => PaymentData(
    merchant: json['merchant'],
    itemDescription: json['itemDescription'],
    price: json['price'],
    qrData: json['qrData'],
  );
}