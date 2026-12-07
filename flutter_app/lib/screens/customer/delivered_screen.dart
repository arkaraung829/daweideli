import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../booking/booking_controller.dart';
import '../../theme.dart';

/// C8 — Delivered & rate (+ optional tip).
class DeliveredScreen extends StatefulWidget {
  const DeliveredScreen({super.key});
  @override
  State<DeliveredScreen> createState() => _DeliveredScreenState();
}

class _DeliveredScreenState extends State<DeliveredScreen> {
  int _rating = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('✅', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 8),
              const Text('Delivered!',
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Paid in cash', style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 20),
              const Text('Rate your rider'),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setState(() => _rating = i),
                      icon: Icon(
                        i <= _rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 32,
                      ),
                    ),
                ],
              ),
              const Spacer(),
              FilledButton(
                onPressed: () async {
                  final b = context.read<BookingController>();
                  await b.rateAndComplete(_rating);
                  b.reset();
                  if (context.mounted) context.go('/customer');
                },
                child: const Text('ပြီးပါပြီ · Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
