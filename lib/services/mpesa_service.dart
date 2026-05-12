import 'dart:convert';
import 'package:http/http.dart' as http;

class MpesaService {
  // Sandbox credentials (replace with real ones in production)
  static const String consumerKey = 'YOUR_CONSUMER_KEY';
  static const String consumerSecret = 'YOUR_CONSUMER_SECRET';
  static const String passkey = 'bfb279f9aa9bdbcf158e97dd71a467cd2e0c893059b10f78e6b72ada1ed2c919';
  static const String shortCode = '174379'; // Safaricom test Paybill

  static Future<String> _getAccessToken() async {
    final String credentials = base64Encode(utf8.encode('$consumerKey:$consumerSecret'));
    final response = await http.get(
      Uri.parse('https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials'),
      headers: {
        'Authorization': 'Basic $credentials',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['access_token'];
    } else {
      throw Exception('Failed to get access token: ${response.body}');
    }
  }

  static Future<bool> performStkPush({
    required String phone,
    required double amount,
  }) async {
    try {
      // Return true if credentials are dummy to allow testing the UI without Daraja access
      if (consumerKey == 'YOUR_CONSUMER_KEY') {
        await Future.delayed(const Duration(seconds: 2));
        return true; 
      }

      final token = await _getAccessToken();
      
      final now = DateTime.now();
      final timestamp = '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      final password = base64Encode(utf8.encode('$shortCode$passkey$timestamp'));

      // Ensure 254 format
      final formattedPhone = phone.startsWith('0') ? '254${phone.substring(1)}' : phone;
      final numericPhone = formattedPhone.replaceAll(RegExp(r'[^0-9]'), '');

      final response = await http.post(
        Uri.parse('https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          "BusinessShortCode": shortCode,
          "Password": password,
          "Timestamp": timestamp,
          "TransactionType": "CustomerPayBillOnline",
          "Amount": amount.toInt(),
          "PartyA": numericPhone,
          "PartyB": shortCode,
          "PhoneNumber": numericPhone,
          "CallBackURL": "https://mydomain.com/path", // This will normally update your Firebase db dynamically via webhook
          "AccountReference": "KenyanRestaurant",
          "TransactionDesc": "Payment for Meal"
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Mpesa Error: $e');
      return false;
    }
  }
}
