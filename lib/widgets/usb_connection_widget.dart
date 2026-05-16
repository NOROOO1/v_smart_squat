import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../plugins/usb_update_plugin.dart';

class UsbConnectionWidget extends StatefulWidget {
  final Function(bool)? onConnectionChanged;
  final Function(String)? onMessageReceived;

  const UsbConnectionWidget({
    Key? key,
    this.onConnectionChanged,
    this.onMessageReceived,
  }) : super(key: key);

  @override
  State<UsbConnectionWidget> createState() => _UsbConnectionWidgetState();
}

class _UsbConnectionWidgetState extends State<UsbConnectionWidget> {
  bool _isUsbConnected = false;
  bool _isChecking = false;
  String _deviceInfo = 'Aucun appareil connecté';
  String _lastMessage = '';
  StreamSubscription<Map<String, dynamic>?>? _usbStream;
  Timer? _checkTimer;

  @override
  void initState() {
    super.initState();
    _initializeUsbConnection();
    _startPeriodicCheck();
  }

  @override
  void dispose() {
    _usbStream?.cancel();
    _checkTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeUsbConnection() async {
    await _checkPermissions();
    await _checkUsbConnection();
  }

  Future<void> _checkPermissions() async {
    // Request necessary permissions
    await Permission.storage.request();
    await Permission.accessMediaLocation.request();
    await Permission.manageExternalStorage.request();
  }

  Future<void> _checkUsbConnection() async {
    setState(() {
      _isChecking = true;
    });

    try {
      // Check USB connection directly
      final usbInfo = await UsbUpdatePlugin.checkUsbConnection();
      if (usbInfo != null) {
        final isConnected = usbInfo['isConnected'] ?? false;
        setState(() {
          _isUsbConnected = isConnected;
          _deviceInfo = isConnected
              ? 'Appareil USB connecté: ${usbInfo['deviceName'] ?? 'Inconnu'}'
              : 'Aucun appareil USB connecté';
        });
        widget.onConnectionChanged?.call(isConnected);
      } else {
        setState(() {
          _isUsbConnected = false;
          _deviceInfo = 'Erreur de détection USB';
        });
        widget.onConnectionChanged?.call(false);
      }
    } catch (e) {
      setState(() {
        _isUsbConnected = false;
        _deviceInfo = 'Erreur: ${e.toString()}';
        _isChecking = false;
      });
      widget.onConnectionChanged?.call(false);
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  void _startPeriodicCheck() {
    // Check USB connection every 30 seconds
    _checkTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkUsbConnection();
    });
  }

  Future<void> _enableUsbDebugging() async {
    setState(() {
      _isChecking = true;
    });

    try {
      final result = await UsbUpdatePlugin.enableUsbDebugging();
      if (result) {
        setState(() {
          _lastMessage = 'Débogage USB activé';
        });
        widget.onMessageReceived?.call('Débogage USB activé');
      } else {
        setState(() {
          _lastMessage = 'Impossible d\'activer le débogage USB';
        });
        widget.onMessageReceived?.call('Impossible d\'activer le débogage USB');
      }
    } catch (e) {
      setState(() {
        _lastMessage = 'Erreur: ${e.toString()}';
      });
      widget.onMessageReceived?.call('Erreur: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _showUpdateNotification() async {
    setState(() {
      _isChecking = true;
    });

    try {
      final result = await UsbUpdatePlugin.showUpdateNotification(
        title: 'Mise à jour disponible',
        message: 'Une nouvelle version de l\'application est disponible',
        updateType: 'usb_update',
      );

      if (result) {
        setState(() {
          _lastMessage = 'Notification de mise à jour envoyée';
        });
        widget.onMessageReceived?.call('Notification de mise à jour envoyée');
      } else {
        setState(() {
          _lastMessage = 'Échec de l\'envoi de la notification';
        });
        widget.onMessageReceived?.call('Échec de l\'envoi de la notification');
      }
    } catch (e) {
      setState(() {
        _lastMessage = 'Erreur: ${e.toString()}';
      });
      widget.onMessageReceived?.call('Erreur: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141824),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: _isUsbConnected
              ? const Color(0xFF185FA5)
              : const Color(0xFF2A3045),
          width: 1.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _isUsbConnected ? Icons.usb : Icons.usb_off,
                color: _isUsbConnected
                    ? const Color(0xFF185FA5)
                    : const Color(0xFF8c919c),
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connexion USB',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFFDFE2F2),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _deviceInfo,
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF8c919c),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (_isChecking)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF185FA5)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_lastMessage.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF161C2A),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _lastMessage,
                style: TextStyle(
                  fontSize: 12,
                  color: const Color(0xFFDFE2F2),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _enableUsbDebugging,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF185FA5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'Activer le débogage',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _showUpdateNotification,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF534AB7),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: const Text(
                    'Mettre à jour',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
