import 'package:flutter/material.dart';
import 'package:eagle_crm/features/booking/domain/entities/booking.dart';
import 'package:eagle_crm/features/promotions/domain/entities/offer.dart';

class CheckoutPage extends StatefulWidget {
  final Booking booking;
  final double servicePrice; // Mock price

  const CheckoutPage({super.key, required this.booking, required this.servicePrice});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  Offer? appliedOffer;
  String paymentMethod = 'Cash';
  final TextEditingController _offerController = TextEditingController();

  double get discount => appliedOffer?.calculateDiscount(widget.servicePrice) ?? 0.0;
  double get total => widget.servicePrice - discount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(),
            const SizedBox(height: 24),
            _buildOfferSection(),
            const SizedBox(height: 24),
            _buildPaymentMethodSection(),
            const SizedBox(height: 40),
            _buildTotalSection(),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _processPayment,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                child: const Text('COMPLETE PAYMENT', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Booking Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildSummaryRow('Service', widget.booking.serviceId),
            _buildSummaryRow('Base Price', '₹${widget.servicePrice}'),
            if (appliedOffer != null)
              _buildSummaryRow('Discount (${appliedOffer!.code})', '-₹$discount', color: Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildOfferSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Promo Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _offerController,
                decoration: const InputDecoration(hintText: 'Enter code', border: OutlineInputBorder()),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton(
              onPressed: _applyOffer,
              child: const Text('Apply'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _buildPaymentOption('Cash', Icons.money),
        _buildPaymentOption('Online / UPI', Icons.qr_code),
        _buildPaymentOption('Package Credit', Icons.card_membership),
      ],
    );
  }

  Widget _buildPaymentOption(String method, IconData icon) {
    return RadioListTile<String>(
      title: Text(method),
      secondary: Icon(icon),
      value: method,
      groupValue: paymentMethod,
      onChanged: (val) {
        if (val != null) {
          setState(() => paymentMethod = val);
        }
      },
    );
  }

  Widget _buildTotalSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Grand Total', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text('₹$total', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue)),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  void _applyOffer() {
    // Mock validation
    if (_offerController.text.toUpperCase() == 'WELCOME10') {
      setState(() {
        appliedOffer = Offer(
          id: '1',
          code: 'WELCOME10',
          type: DiscountType.percentage,
          value: 10,
          expiryDate: DateTime.now().add(const Duration(days: 30)),
        );
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Offer applied!')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid code')));
    }
  }

  void _processPayment() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment processed successfully! Invoice generated.')));
    Navigator.pop(context);
  }
}
