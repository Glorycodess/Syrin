import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../widgets/primary_button.dart';

typedef PermissionGrantedBuilder = Widget Function();

class PermissionGate extends StatefulWidget {
  final PermissionGrantedBuilder builder;

  const PermissionGate({super.key, required this.builder});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  PermissionStatus? _status;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    setState(() => _loading = true);
    final status = await Permission.camera.status;
    if (status.isGranted) {
      setState(() {
        _status = status;
        _loading = false;
      });
      return;
    }

    final result = await Permission.camera.request();
    setState(() {
      _status = result;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _status == null) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (_status!.isGranted) {
      return widget.builder();
    }

    final permanentlyDenied = _status!.isPermanentlyDenied;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 64,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 16),
            const Text(
              'Enable camera access',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Syrin needs your camera to scan meals and barcodes.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: permanentlyDenied ? 'Open Settings' : 'Enable Camera',
              onPressed: () {
                if (permanentlyDenied) {
                  openAppSettings();
                } else {
                  _check();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

