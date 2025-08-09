import 'package:quickpass/models/payment_data.dart';

class QrService {
  static PaymentData parseQrCode(String qrData) {
    return PaymentData.fromQrCode(qrData);
  }

  static bool isValidQrCode(String qrData) {
    try {
      parseQrCode(qrData);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Sample QR codes for testing
  static List<String> getSampleQrCodes() => [
    'merchant:Campus Café|item:Coffee & Pastry|price:2500.00',
    'merchant:University Bookstore|item:Textbook - Physics|price:35000.00',
    'merchant:Campus Laundry|item:Wash & Dry Cycle|price:1500.00',
    'merchant:Student Dining Hall|item:Dinner Combo|price:4500.00',
    'merchant:Library Print Center|item:Color Printing|price:1200.00',
  ];
}