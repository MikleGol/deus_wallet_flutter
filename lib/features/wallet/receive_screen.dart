import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class ReceiveScreen extends StatelessWidget {
  final String chain;
  final String address;
  const ReceiveScreen({super.key, required this.chain, required this.address});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Receive • $chain')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 16),
            SelectableText(address, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 24),
            Center(
              child: QrImageView(
                data: address,
                size: 220,
              ),
            ),
            const SizedBox(height: 12),
            Text('Scan to receive on $chain'),
          ],
        ),
      ),
    );
  }
}
