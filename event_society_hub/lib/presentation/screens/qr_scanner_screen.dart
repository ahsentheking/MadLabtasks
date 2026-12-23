
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController controller = MobileScannerController();

  bool hasScanned = false;
  bool isVerifying = false;

  String? scannedCode;
  String? resultMessage;
  String resultType = '';

  Future<void> handleScan(BarcodeCapture capture) async {
    if (hasScanned || isVerifying) return;

    final barcode = capture.barcodes.firstOrNull;
    final value = barcode?.rawValue;

    if (value == null || value.isEmpty) return;

    setState(() {
      hasScanned = true;
      isVerifying = true;
      scannedCode = value;
      resultMessage = 'Verifying registration...';
      resultType = 'loading';
    });

    await controller.stop();

    try {
      final decoded = jsonDecode(value);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('Invalid QR code format.');
      }

      final eventId = decoded['eventId']?.toString();
      final studentUid = decoded['studentUid']?.toString();

      if (eventId == null ||
          eventId.isEmpty ||
          studentUid == null ||
          studentUid.isEmpty) {
        throw Exception('QR code is missing registration information.');
      }

      final message = await verifyAndMarkAttendance(
        eventId: eventId,
        studentUid: studentUid,
      );

      if (!mounted) return;

      setState(() {
        resultMessage = message;
        resultType = message == 'Attendance marked successfully!'
            ? 'success'
            : message == 'Student already checked in.'
                ? 'warning'
                : 'error';
        isVerifying = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        resultMessage = e.toString().replaceFirst('Exception: ', '');
        resultType = 'error';
        isVerifying = false;
      });
    }
  }

  Future<String> verifyAndMarkAttendance({
    required String eventId,
    required String studentUid,
  }) async {
    final admin = FirebaseAuth.instance.currentUser;

    if (admin == null) {
      throw Exception('Please login first.');
    }

    final firestore = FirebaseFirestore.instance;

    final adminRef = firestore.collection('users').doc(admin.uid);
    final eventRef = firestore.collection('events').doc(eventId);

    final registrationRef = eventRef
        .collection('registrations')
        .doc(studentUid);

    final attendanceRef = eventRef
        .collection('attendance')
        .doc(studentUid);

    return firestore.runTransaction<String>((transaction) async {
      // Read all documents before making any changes.
      final adminSnapshot = await transaction.get(adminRef);
      final eventSnapshot = await transaction.get(eventRef);
      final registrationSnapshot =
          await transaction.get(registrationRef);
      final attendanceSnapshot =
          await transaction.get(attendanceRef);

      if (!adminSnapshot.exists) {
        throw Exception('Admin account not found.');
      }

      final adminData = adminSnapshot.data()!;

      if (adminData['role'] != 'society_admin') {
        throw Exception('Only Society Admins can mark attendance.');
      }

      if (!eventSnapshot.exists) {
        throw Exception('Event does not exist.');
      }

      final eventData = eventSnapshot.data()!;

      final adminSocietyId = adminData['societyId']?.toString();
      final eventSocietyId = eventData['societyId']?.toString();

      if (adminSocietyId == null ||
          eventSocietyId == null ||
          adminSocietyId != eventSocietyId) {
        throw Exception('You cannot manage attendance for this event.');
      }

      if (!registrationSnapshot.exists) {
        throw Exception('Student is not registered for this event.');
      }

      final registrationData = registrationSnapshot.data()!;

      if (registrationData['status'] != 'registered') {
        throw Exception('This registration is not valid.');
      }

      if (attendanceSnapshot.exists) {
        return 'Student already checked in.';
      }

      transaction.set(attendanceRef, {
        'eventId': eventId,
        'studentUid': studentUid,
        'status': 'present',
        'markedBy': admin.uid,
        'markedAt': FieldValue.serverTimestamp(),
      });

      return 'Attendance marked successfully!';
    });
  }

  Future<void> scanAgain() async {
    setState(() {
      hasScanned = false;
      isVerifying = false;
      scannedCode = null;
      resultMessage = null;
      resultType = '';
    });

    await controller.start();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color resultColor;

    switch (resultType) {
      case 'success':
        resultColor = Colors.green;
        break;
      case 'warning':
        resultColor = Colors.orange;
        break;
      case 'loading':
        resultColor = Colors.blue;
        break;
      default:
        resultColor = Colors.red;
    }

    IconData resultIcon;

    switch (resultType) {
      case 'success':
        resultIcon = Icons.check_circle;
        break;
      case 'warning':
        resultIcon = Icons.info;
        break;
      case 'loading':
        resultIcon = Icons.hourglass_top;
        break;
      default:
        resultIcon = Icons.error;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Code Scanner'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => controller.toggleTorch(),
            icon: const Icon(Icons.flash_on),
            tooltip: 'Toggle flashlight',
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Scan Student Attendance QR',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Place the student QR code inside the camera view.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          MobileScanner(
                            controller: controller,
                            onDetect: handleScan,
                          ),

                          Center(
                            child: Container(
                              width: 230,
                              height: 230,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.greenAccent,
                                  width: 4,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),

                          if (hasScanned)
                            Container(
                              color: Colors.black54,
                              child: const Center(
                                child: Icon(
                                  Icons.qr_code_scanner,
                                  color: Colors.greenAccent,
                                  size: 65,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (resultMessage != null) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Icon(
                              resultIcon,
                              color: resultColor,
                              size: 45,
                            ),

                            const SizedBox(height: 10),

                            Text(
                              resultMessage!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: resultColor,
                              ),
                            ),

                            if (scannedCode != null) ...[
                              const SizedBox(height: 12),
                              const Text(
                                'Scanned Data:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SelectableText(
                                scannedCode!,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: isVerifying ? null : scanAgain,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Scan Again'),
                      ),
                    ),
                  ] else
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                        SizedBox(width: 10),
                        Text('Waiting for QR code...'),
                      ],
                    ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
