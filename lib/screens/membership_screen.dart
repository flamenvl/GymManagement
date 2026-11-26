import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MembershipScreen extends StatelessWidget {
  const MembershipScreen({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('Membership',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          const Text('Your plan and payment information.',
              style: TextStyle(color: AppTheme.muted)),
          const SizedBox(height: 23),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(23),
              gradient: const LinearGradient(
                  colors: [Color(0xFF3A4B2D), Color(0xFF1A2118)]),
              border: Border.all(color: AppTheme.accent.withValues(alpha: .3)),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('GMS / PREMIUM',
                      style: TextStyle(
                          color: AppTheme.accent,
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w900)),
                  SizedBox(height: 23),
                  Text('Premium Unlimited',
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                  SizedBox(height: 7),
                  Text('MEMBER ID · GMS-001024',
                      style: TextStyle(
                          color: Colors.white60,
                          fontSize: 10,
                          letterSpacing: 1)),
                  SizedBox(height: 23),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('STATUS',
                            style:
                                TextStyle(color: Colors.white60, fontSize: 9)),
                        Text('ACTIVE',
                            style: TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w900,
                                fontSize: 11)),
                      ]),
                  Divider(color: Colors.white24),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Next payment',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12)),
                        Text('15 Dec 2026',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 12)),
                      ]),
                  SizedBox(height: 9),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Monthly price',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12)),
                        Text('€39.99',
                            style: TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 12)),
                      ]),
                ]),
          ),
          const SizedBox(height: 25),
          const Text('Payment history',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          _payment('15 Nov 2026', '€39.99'),
          _payment('15 Oct 2026', '€39.99'),
          _payment('15 Sep 2026', '€39.99'),
          const SizedBox(height: 12),
          const Text('Sample data only. Payment processing is not connected.',
              style: TextStyle(color: AppTheme.muted, fontSize: 11)),
        ]),
      );

  static Widget _payment(String date, String price) => Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: AppTheme.surface, borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          const Icon(Icons.check_circle, color: AppTheme.accent, size: 20),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Premium Unlimited',
                    style:
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                const SizedBox(height: 4),
                Text(date,
                    style:
                        const TextStyle(color: AppTheme.muted, fontSize: 10)),
              ])),
          Text(price, style: const TextStyle(fontWeight: FontWeight.w900)),
        ]),
      );
}
