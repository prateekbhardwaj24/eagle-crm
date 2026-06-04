import 'package:url_launcher/url_launcher.dart';
import 'package:injectable/injectable.dart';

@lazySingleton
class WhatsAppService {
  Future<void> sendMessage({required String phone, required String message}) async {
    // Standard WhatsApp URL scheme
    final url = Uri.parse("https://wa.me/$phone/?text=${Uri.encodeComponent(message)}");
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch WhatsApp';
    }
  }

  String getAppointmentReminder(String customerName, String date, String time) {
    return "Hi $customerName, this is a reminder for your appointment at our salon on $date at $time. We look forward to seeing you!";
  }

  String getNewOfferMessage(String customerName, String offerCode, String discount) {
    return "Hi $customerName, we have a special $discount discount for you! Use code $offerCode on your next visit. Valid for a limited time.";
  }
}
