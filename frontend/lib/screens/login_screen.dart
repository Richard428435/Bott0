import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String _pin = '';
  final int _maxPinLength = 4;

  void _onKeyPress(String digit) {
    if (_pin.length < _maxPinLength) {
      setState(() {
        _pin += digit;
      });
      
      // Auto-submit when maximum length is reached
      if (_pin.length == _maxPinLength) {
        _handleLogin();
      }
    }
  }

  void _onDelete() {
    if (_pin.isNotEmpty) {
      setState(() {
        _pin = _pin.substring(0, _pin.length - 1);
      });
    }
  }

  void _onClear() {
    setState(() {
      _pin = '';
    });
  }

  Future<void> _handleLogin() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final success = await auth.login(_pin);
    
    if (success) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );
      }
    } else {
      // Clear PIN on error
      setState(() {
        _pin = '';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(auth.errorMessage, style: const TextStyle(color: Colors.white)),
            backgroundColor: AppTheme.statusCancelled,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 24),
                    // Branding / Header
                    Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.restaurant_menu,
                            size: 64,
                            color: AppTheme.primaryGold,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'BOOTO SHAWARMA',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGold,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'POS & Order Management System',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 48),

                    // PIN Indicators
                    Center(
                      child: SizedBox(
                        height: 24,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(_maxPinLength, (index) {
                            final filled = index < _pin.length;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              margin: const EdgeInsets.symmetric(horizontal: 12),
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: filled ? AppTheme.accentOrange : Colors.transparent,
                                border: Border.all(
                                  color: filled ? AppTheme.accentOrange : AppTheme.primaryGold,
                                  width: 2.0,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: auth.isLoading
                          ? const CircularProgressIndicator(color: AppTheme.accentOrange)
                          : const SizedBox(height: 36),
                    ),
                    const SizedBox(height: 24),

                    // Custom Keypad
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        childAspectRatio: 1.3,
                      ),
                      itemCount: 12,
                      itemBuilder: (context, index) {
                        // Keypad mapping:
                        // index 0-8: '1'-'9'
                        // index 9: 'CLR'
                        // index 10: '0'
                        // index 11: 'DEL'
                        
                        String text = '';
                        VoidCallback? action;
                        bool isSpecial = false;

                        if (index < 9) {
                          final digit = (index + 1).toString();
                          text = digit;
                          action = () => _onKeyPress(digit);
                        } else if (index == 9) {
                          text = 'CLR';
                          action = _onClear;
                          isSpecial = true;
                        } else if (index == 10) {
                          text = '0';
                          action = () => _onKeyPress('0');
                        } else if (index == 11) {
                          text = '⌫';
                          action = _onDelete;
                          isSpecial = true;
                        }

                        return InkWell(
                          onTap: auth.isLoading ? null : action,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSpecial ? AppTheme.surface : AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSpecial ? Colors.transparent : Colors.grey.withOpacity(0.1),
                                width: 1,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              text,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isSpecial ? AppTheme.primaryGold : Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
