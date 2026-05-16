import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../plugins/usb_update_plugin.dart';

class UsbUpdateScreen extends StatefulWidget {
  const UsbUpdateScreen({super.key});

  @override
  State<UsbUpdateScreen> createState() => _UsbUpdateScreenState();
}

class _UsbUpdateScreenState extends State<UsbUpdateScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isChecking = false;
  bool _isUsbConnected = false;
  String _deviceInfo = 'Aucun appareil connecté';
  String _updateStatus = 'En attente';
  double _downloadProgress = 0.0;
  String _currentVersion = '1.0.0';
  String _latestVersion = '1.0.0';
  String _updateMessage = '';
  Timer? _checkTimer;

  @override
  void initState() {
    super.initState();
    _initializeUpdateScreen();
    _startPeriodicCheck();
  }

  @override
  void dispose() {
    _checkTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeUpdateScreen() async {
    await _checkUsbConnection();
    await _checkForUpdates();
  }

  void _startPeriodicCheck() {
    _checkTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkUsbConnection();
      _checkForUpdates();
    });
  }

  Future<void> _checkUsbConnection() async {
    setState(() {
      _isChecking = true;
    });

    try {
      final usbInfo = await UsbUpdatePlugin.checkUsbConnection();
      if (usbInfo != null) {
        final isConnected = usbInfo['isConnected'] ?? false;
        setState(() {
          _isUsbConnected = isConnected;
          _deviceInfo = isConnected
              ? 'Appareil USB connecté: ${usbInfo['deviceName'] ?? 'Inconnu'}'
              : 'Aucun appareil USB connecté';
        });
      } else {
        setState(() {
          _isUsbConnected = false;
          _deviceInfo = 'Erreur de détection USB';
        });
      }
    } catch (e) {
      setState(() {
        _isUsbConnected = false;
        _deviceInfo = 'Erreur: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _checkForUpdates() async {
    setState(() {
      _isChecking = true;
      _updateStatus = 'Vérification des mises à jour...';
    });

    try {
      // Simuler une vérification de mise à jour
      // Dans une vraie application, cela vérifierait un serveur distant
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _latestVersion = '1.1.0'; // Version simulée
        _updateMessage =
            'Nouvelles fonctionnalités améliorées et corrections de bugs';

        if (_latestVersion != _currentVersion) {
          _updateStatus = 'Mise à jour disponible';
        } else {
          _updateStatus = 'Application à jour';
        }
      });
    } catch (e) {
      setState(() {
        _updateStatus = 'Erreur lors de la vérification';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isChecking = false;
        });
      }
    }
  }

  Future<void> _downloadUpdate() async {
    setState(() {
      _isChecking = true;
      _updateStatus = 'Téléchargement en cours...';
      _downloadProgress = 0.0;
    });

    try {
      // Simuler un téléchargement
      for (int i = 0; i <= 100; i += 10) {
        await Future.delayed(const Duration(milliseconds: 200));
        setState(() {
          _downloadProgress = i.toDouble();
        });
      }

      setState(() {
        _updateStatus = 'Installation en cours...';
      });

      // Simuler une installation
      await Future.delayed(const Duration(seconds: 2));

      setState(() {
        _currentVersion = _latestVersion;
        _updateStatus = 'Mise à jour terminée !';
        _downloadProgress = 0.0;
      });

      // Afficher une notification de succès
      await UsbUpdatePlugin.showUpdateNotification(
        title: 'Mise à jour terminée',
        message: 'L\'application a été mise à jour avec succès',
        updateType: 'success',
      );
    } catch (e) {
      setState(() {
        _updateStatus = 'Échec de la mise à jour';
      });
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
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F1A),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF0B0F1A),
        title: const Text(
          'MISES À JOUR USB',
          style: TextStyle(
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Statut de la connexion',
                style: TextStyle(
                  color: Color(0xFF8B97B5),
                  fontSize: 13,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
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
                child: Row(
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
                            _deviceInfo,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFFDFE2F2),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isUsbConnected ? 'Connecté' : 'Non connecté',
                            style: TextStyle(
                              fontSize: 12,
                              color: _isUsbConnected
                                  ? const Color(0xFF185FA5)
                                  : const Color(0xFF8c919c),
                            ),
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
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF185FA5),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Informations sur la version',
                style: TextStyle(
                  color: Color(0xFF8B97B5),
                  fontSize: 13,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF141824),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  children: [
                    _buildVersionInfo('Version actuelle', _currentVersion),
                    const SizedBox(height: 16),
                    _buildVersionInfo('Dernière version', _latestVersion),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161C2A),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _updateMessage,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFDFE2F2),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Statut de la mise à jour',
                style: TextStyle(
                  color: Color(0xFF8B97B5),
                  fontSize: 13,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF141824),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: Color(0xFF185FA5),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _updateStatus,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFFDFE2F2),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_downloadProgress > 0 && _downloadProgress < 100)
                      const SizedBox(height: 16),
                    if (_downloadProgress > 0 && _downloadProgress < 100)
                      Column(
                        children: [
                          LinearProgressIndicator(
                            value: _downloadProgress / 100,
                            backgroundColor: const Color(0xFF2A3045),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFF185FA5),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_downloadProgress.toInt()}%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF8B97B5),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Center(
                child: ElevatedButton(
                  onPressed:
                      _isUsbConnected && _updateStatus.contains('disponible')
                          ? _downloadUpdate
                          : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF185FA5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                    disabledBackgroundColor: const Color(0xFF2A3045),
                  ),
                  child: Text(
                    _updateStatus.contains('disponible')
                        ? 'Télécharger et installer'
                        : _updateStatus.contains('à jour')
                            ? 'Application à jour'
                            : 'Vérifier les mises à jour',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVersionInfo(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF8B97B5),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFFDFE2F2),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
