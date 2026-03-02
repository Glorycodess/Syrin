import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/scan_history_provider.dart';
import '../../theme/app_theme.dart';
import '../account/account_screen.dart';
import '../result/result_screen.dart';
import 'camera_view.dart';
import 'permission_gate.dart';

class ScanScreen extends ConsumerWidget {
  const ScanScreen({super.key});

  Future<void> _handleCapture(
    BuildContext context,
    WidgetRef ref,
    XFile file,
    String mode,
  ) async {
    final item = ScanHistoryItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      foodName:
          mode == 'Barcode' ? 'Barcode Scan (mock)' : 'Jollof Rice + Chicken',
      calories: mode == 'Barcode' ? 220 : 680,
      skinTriggers: mode == 'Barcode'
          ? const ['Refined sugar', 'Emulsifiers']
          : const ['Oil', 'Spices', 'Gluten'],
      bloatRisk: mode == 'Barcode' ? 'Medium' : 'High',
      imagePath: file.path,
      createdAt: DateTime.now(),
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          item: item,
          canSave: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accent = AppTheme.accent;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AccountScreen(),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withOpacity(0.16),
                          ),
                          child: Icon(
                            Icons.eco_outlined,
                            size: 16,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Syrin',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.shield_moon_outlined,
                    size: 20,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: PermissionGate(
                    builder: () => CameraView(
                      onCapture: (file, mode) =>
                          _handleCapture(context, ref, file, mode),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

