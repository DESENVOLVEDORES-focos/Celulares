import 'package:flutter/material.dart';

class BarraTopoIpod extends StatelessWidget {
  const BarraTopoIpod({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      color: Colors.grey.shade400,
      child: const Text(
        "iPod", 
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 12),
      ),
    );
  }
}
