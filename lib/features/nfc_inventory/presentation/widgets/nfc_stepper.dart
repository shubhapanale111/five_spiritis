import 'package:flutter/material.dart';

import 'nfc_theme.dart';

class NfcStepper extends StatelessWidget {
  final int currentStep; // 1 or 2

  const NfcStepper({super.key, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final isStep1Active = currentStep == 1;
    final isStep1Done = currentStep > 1;
    final isStep2Active = currentStep >= 2;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Column(
        children: [
          Row(
            children: [
              const Spacer(flex: 2),
              // Step 1 Circle
              _buildCircle(
                isActive: true,
                isCompleted: isStep1Done,
                label: '1',
              ),
              // Connecting line
              Expanded(
                flex: 5,
                child: Container(
                  height: 2,
                  color: isStep1Done
                      ? NfcTheme.primary
                      : const Color(0xFFD6C8BC),
                ),
              ),
              // Step 2 Circle
              _buildCircle(
                isActive: isStep2Active,
                isCompleted: false,
                label: '2',
              ),
              const Spacer(flex: 2),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Spacer(),
              // Step 1 Label
              SizedBox(
                width: 70,
                child: Text(
                  'Details',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isStep1Active || isStep1Done
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: isStep1Active || isStep1Done
                        ? NfcTheme.textDark
                        : NfcTheme.textMuted,
                  ),
                ),
              ),
              const Spacer(flex: 3),
              // Step 2 Label
              SizedBox(
                width: 90,
                child: Text(
                  'Scan & Write',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight:
                        isStep2Active ? FontWeight.w700 : FontWeight.w500,
                    color: isStep2Active
                        ? NfcTheme.textDark
                        : NfcTheme.textMuted,
                  ),
                ),
              ),
              const Spacer(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircle({
    required bool isActive,
    required bool isCompleted,
    required String label,
  }) {
    if (isCompleted) {
      return Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: NfcTheme.primary,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 16,
        ),
      );
    }

    if (isActive) {
      return Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
          color: NfcTheme.primary,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      );
    }

    // Inactive
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: NfcTheme.scaffold,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFC4B4A5), width: 1.5),
      ),
      child: Center(
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF915C38),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

