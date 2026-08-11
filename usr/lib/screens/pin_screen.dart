import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({Key? key}) : super(key: key);

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _enteredPin = '';
  String? _savedPin;
  bool _isSettingPin = false;
  String _firstPinEntry = '';
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _checkSavedPin();
  }

  Future<void> _checkSavedPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedPin = prefs.getString('user_pin');
      _isSettingPin = _savedPin == null;
    });

    if (!_isSettingPin) {
      _tryBiometricAuth();
    }
  }

  Future<void> _tryBiometricAuth() async {
    try {
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (canCheckBiometrics && isDeviceSupported) {
        final authenticated = await _localAuth.authenticate(
          localizedReason: 'Моля, удостоверете се, за да влезете в портфейла си',
          options: const AuthenticationOptions(
            stickyAuth: true,
            biometricOnly: true,
          ),
        );
        if (authenticated) {
          _navigateToHome();
        }
      }
    } catch (e) {
      debugPrint('Грешка при биометрична автентикация: $e');
    }
  }

  void _onKeyPress(String key) async {
    setState(() {
      if (_enteredPin.length < 4) {
        _enteredPin += key;
      }
    });

    if (_enteredPin.length == 4) {
      if (_isSettingPin) {
        if (_firstPinEntry.isEmpty) {
          setState(() {
            _firstPinEntry = _enteredPin;
            _enteredPin = '';
          });
        } else {
          if (_firstPinEntry == _enteredPin) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('user_pin', _enteredPin);
            _navigateToHome();
          } else {
            setState(() {
              _firstPinEntry = '';
              _enteredPin = '';
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('ПИН кодовете не съвпадат. Опитайте отново.')),
            );
          }
        }
      } else {
        if (_enteredPin == _savedPin) {
          _navigateToHome();
        } else {
          setState(() {
            _enteredPin = '';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Грешен ПИН код')),
          );
        }
      }
    }
  }

  void _onDeletePress() {
    setState(() {
      if (_enteredPin.isNotEmpty) {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
      }
    });
  }

  void _navigateToHome() {
    Navigator.pushReplacementNamed(context, '/home');
  }

  Widget _buildDot(bool isFilled) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: isFilled ? Colors.blue : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.blue, width: 2),
      ),
    );
  }

  Widget _buildKey(String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          onPressed: () => _onKeyPress(label),
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(24),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 24),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String titleText = '';
    if (_isSettingPin) {
      titleText = _firstPinEntry.isEmpty ? 'Създайте ПИН код' : 'Потвърдете ПИН кода';
    } else {
      titleText = 'Въведете ПИН код';
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Text(
              titleText,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (index) {
                return _buildDot(index < _enteredPin.length);
              }),
            ),
            const SizedBox(height: 16),
            if (!_isSettingPin)
              TextButton(
                onPressed: _tryBiometricAuth,
                child: const Text('Използвай пръстов отпечатък'),
              ),
            const Spacer(),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['1', '2', '3'].map((e) => _buildKey(e)).toList(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['4', '5', '6'].map((e) => _buildKey(e)).toList(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: ['7', '8', '9'].map((e) => _buildKey(e)).toList(),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    const Expanded(child: SizedBox()),
                    _buildKey('0'),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: IconButton(
                          onPressed: _onDeletePress,
                          icon: const Icon(Icons.backspace, size: 32),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
