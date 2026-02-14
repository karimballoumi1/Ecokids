import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/Authtentication/signup.dart';
import 'package:sqlite_flutter_crud/JsonModels/users.dart';
import 'package:sqlite_flutter_crud/SQLite/sqlite.dart';
import 'package:sqlite_flutter_crud/Views/notes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final username = TextEditingController();
  final password = TextEditingController();
  bool isVisible = false;
  bool isLoginTrue = false;
  final db = DatabaseHelper();
  final formKey = GlobalKey<FormState>();

  // Animation controllers
  late AnimationController _robotFloatController;
  late AnimationController _robotBreathController;
  late AnimationController _glowController;
  late AnimationController _particleController;
  late AnimationController _cardSlideController;
  late AnimationController _buttonScaleController;

  // Animations
  late Animation<double> _robotFloatAnimation;
  late Animation<double> _robotBreathAnimation;
  late Animation<double> _glowAnimation;
  late Animation<Offset> _cardSlideAnimation;
  late Animation<double> _cardFadeAnimation;

  // Focus states for animated inputs
  bool _usernameFocused = false;
  bool _passwordFocused = false;

  // Particle system
  final List<Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _generateParticles();
  }

  void _initAnimations() {
    // Robot floating animation (gentle up and down)
    _robotFloatController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    )..repeat(reverse: true);
    _robotFloatAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _robotFloatController, curve: Curves.easeInOut),
    );

    // Robot breathing animation (subtle scale)
    _robotBreathController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: true);
    _robotBreathAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _robotBreathController, curve: Curves.easeInOut),
    );

    // Glow pulsing animation
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    // Particle animation
    _particleController = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat();

    // Card slide up animation
    _cardSlideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _cardSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _cardSlideController,
      curve: Curves.easeOutCubic,
    ));
    _cardFadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _cardSlideController, curve: Curves.easeOut),
    );

    // Button scale animation for micro-interactions
    _buttonScaleController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    // Start card animation after a short delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _cardSlideController.forward();
    });
  }

  void _generateParticles() {
    for (int i = 0; i < 20; i++) {
      _particles.add(Particle(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: _random.nextDouble() * 4 + 2,
        speed: _random.nextDouble() * 0.5 + 0.2,
        opacity: _random.nextDouble() * 0.5 + 0.2,
      ));
    }
  }

  @override
  void dispose() {
    _robotFloatController.dispose();
    _robotBreathController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    _cardSlideController.dispose();
    _buttonScaleController.dispose();
    username.dispose();
    password.dispose();
    super.dispose();
  }

  login() async {
    HapticFeedback.mediumImpact();
    var response = await db
        .login(Users(usrName: username.text, usrPassword: password.text));
    if (response == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('session_user', username.text);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const Notes(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.1, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              ),
            );
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    } else {
      HapticFeedback.vibrate();
      setState(() {
        isLoginTrue = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isArabic = languageProvider.currentLanguage == 'ar';

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF000000),
                Color(0xFF0A1628),
                Color(0xFF0D1F3C),
              ],
              stops: [0.0, 0.5, 1.0],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                // Animated particles background
                _buildParticleSystem(size),

                // Main content
                SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: SizedBox(
                    height: size.height - MediaQuery.of(context).padding.top,
                    child: Column(
                      children: [
                        // Top section with robot
                        _buildRobotSection(size, languageProvider),

                        // Bottom card with form
                        Expanded(
                          child: _buildFormCard(size, languageProvider),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParticleSystem(Size size) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: size,
          painter: ParticlePainter(
            particles: _particles,
            animation: _particleController.value,
          ),
        );
      },
    );
  }

  Widget _buildRobotSection(Size size, LanguageProvider languageProvider) {
    return SizedBox(
      height: size.height * 0.40,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Holographic glow behind robot
          AnimatedBuilder(
            animation: _glowAnimation,
            builder: (context, child) {
              return Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00D4FF)
                          .withOpacity(0.3 * _glowAnimation.value),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                    BoxShadow(
                      color: const Color(0xFF00FF88)
                          .withOpacity(0.2 * _glowAnimation.value),
                      blurRadius: 80,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              );
            },
          ),

          // EcoKids logo
          Positioned(
            top: 20,
            left: 20,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00FF88).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF00FF88).withOpacity(0.3),
                    ),
                  ),
                  child: const Icon(
                    Icons.eco,
                    color: Color(0xFF00FF88),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'EcoKids',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          // Language dropdown
          Positioned(
            top: 20,
            right: 20,
            child: _buildLanguageDropdown(languageProvider),
          ),

          // Animated Robot
          AnimatedBuilder(
            animation: Listenable.merge([
              _robotFloatController,
              _robotBreathController,
            ]),
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _robotFloatAnimation.value),
                child: Transform.scale(
                  scale: _robotBreathAnimation.value,
                  child: child,
                ),
              );
            },
            child: Container(
              width: 220,
              height: 220,
              margin: const EdgeInsets.only(top: 40),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Robot image with glow effect
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00D4FF).withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'lib/assets/images/ecokids_robot.png',
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'lib/assets/images/login_page.png',
                            fit: BoxFit.contain,
                          );
                        },
                      ),
                    ),
                  ),

                  // Floating UI icons around robot
                  ..._buildFloatingIcons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingIcons() {
    return [
      // Floating book icon
      Positioned(
        top: 10,
        right: 10,
        child: AnimatedBuilder(
          animation: _robotFloatController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                sin(_robotFloatController.value * pi * 2) * 5,
                cos(_robotFloatController.value * pi * 2) * 5,
              ),
              child: child,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            child: const Icon(
              Icons.auto_stories,
              color: Color(0xFF00D4FF),
              size: 18,
            ),
          ),
        ),
      ),
      // Floating leaf icon
      Positioned(
        bottom: 20,
        left: 5,
        child: AnimatedBuilder(
          animation: _robotFloatController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                cos(_robotFloatController.value * pi * 2) * 4,
                sin(_robotFloatController.value * pi * 2) * 4,
              ),
              child: child,
            );
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00FF88).withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF00FF88).withOpacity(0.3),
              ),
            ),
            child: const Icon(
              Icons.eco,
              color: Color(0xFF00FF88),
              size: 16,
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildLanguageDropdown(LanguageProvider languageProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: languageProvider.currentLanguage,
          dropdownColor: const Color(0xFF1A2744),
          icon: const Icon(Icons.language, color: Colors.white70, size: 18),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'fr', child: Text('Français')),
            DropdownMenuItem(value: 'ar', child: Text('العربية')),
          ],
          onChanged: (value) {
            if (value != null) {
              HapticFeedback.selectionClick();
              languageProvider.setLanguage(value);
            }
          },
        ),
      ),
    );
  }

  Widget _buildFormCard(Size size, LanguageProvider languageProvider) {
    return SlideTransition(
      position: _cardSlideAnimation,
      child: FadeTransition(
        opacity: _cardFadeAnimation,
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(40),
              topRight: Radius.circular(40),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00D4FF).withOpacity(0.1),
                blurRadius: 30,
                offset: const Offset(0, -10),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 25),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar indicator
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Title
                  Center(
                    child: Text(
                      languageProvider.translate('login'),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A2744),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subtitle
                  Center(
                    child: Text(
                      languageProvider.translate('welcome_back'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),

                  // Username field with animated focus
                  _buildAnimatedTextField(
                    controller: username,
                    hint: languageProvider.translate('username'),
                    icon: Icons.alternate_email_rounded,
                    isFocused: _usernameFocused,
                    onFocusChange: (focused) {
                      setState(() => _usernameFocused = focused);
                    },
                    validator: (value) {
                      if (value!.isEmpty) {
                        return languageProvider.translate('username_required');
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Password field with animated focus
                  _buildAnimatedTextField(
                    controller: password,
                    hint: languageProvider.translate('password'),
                    icon: Icons.lock_outline_rounded,
                    isPassword: true,
                    isFocused: _passwordFocused,
                    onFocusChange: (focused) {
                      setState(() => _passwordFocused = focused);
                    },
                    validator: (value) {
                      if (value!.isEmpty) {
                        return languageProvider.translate('password_required');
                      }
                      return null;
                    },
                  ),

                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 12),
                      ),
                      child: Text(
                        languageProvider.translate('forgot_password'),
                        style: const TextStyle(
                          color: Color(0xFF00D4FF),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Error message
                  if (isLoginTrue)
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 300),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline,
                                color: Colors.red, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                languageProvider.translate('login_error'),
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Buttons
                  _buildButtonRow(languageProvider),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    required bool isFocused,
    required Function(bool) onFocusChange,
    required String? Function(String?) validator,
  }) {
    return Focus(
      onFocusChange: onFocusChange,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isFocused
              ? const Color(0xFF00D4FF).withOpacity(0.05)
              : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isFocused
                ? const Color(0xFF00D4FF).withOpacity(0.5)
                : Colors.transparent,
            width: 2,
          ),
          boxShadow: isFocused
              ? [
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withOpacity(0.15),
                    blurRadius: 15,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: TextFormField(
          controller: controller,
          validator: validator,
          obscureText: isPassword && !isVisible,
          style: const TextStyle(
            fontSize: 16,
            color: Color(0xFF1A2744),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.grey[500],
              fontSize: 15,
            ),
            prefixIcon: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                icon,
                color: isFocused ? const Color(0xFF00D4FF) : Colors.grey[500],
                size: 22,
              ),
            ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
            suffixIcon: isPassword
                ? IconButton(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => isVisible = !isVisible);
                    },
                    icon: Icon(
                      isVisible
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: Colors.grey[500],
                      size: 22,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  Widget _buildButtonRow(LanguageProvider languageProvider) {
    return Row(
      children: [
        // Sign Up Button (Ghost)
        Expanded(
          child: _buildGhostButton(
            text: languageProvider.translate('signup'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const SignUp(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1, 0),
                          end: Offset.zero,
                        ).animate(CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        )),
                        child: child,
                      ),
                    );
                  },
                  transitionDuration: const Duration(milliseconds: 400),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        // Login Button (Solid)
        Expanded(
          flex: 2,
          child: _buildPrimaryButton(
            text: languageProvider.translate('login'),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                login();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGhostButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTapDown: (_) => HapticFeedback.selectionClick(),
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Color(0xFF1A2744),
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return _AnimatedButton(
      text: text,
      onPressed: onPressed,
      gradient: const LinearGradient(
        colors: [Color(0xFF1A2744), Color(0xFF0D1F3C)],
      ),
    );
  }
}

// Animated Button Widget with micro-interactions
class _AnimatedButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Gradient gradient;

  const _AnimatedButton({
    required this.text,
    required this.onPressed,
    required this.gradient,
  });

  @override
  State<_AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<_AnimatedButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _controller.forward();
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _controller.reverse();
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF1A2744).withOpacity(_isPressed ? 0.2 : 0.4),
                blurRadius: _isPressed ? 10 : 20,
                offset: Offset(0, _isPressed ? 4 : 8),
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Particle class for background effect
class Particle {
  double x;
  double y;
  double size;
  double speed;
  double opacity;

  Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

// Particle painter for holographic effect
class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animation;

  ParticlePainter({required this.particles, required this.animation});

  @override
  void paint(Canvas canvas, Size size) {
    for (var particle in particles) {
      final y = (particle.y + animation * particle.speed) % 1.0;
      final paint = Paint()
        ..color = const Color(0xFF00D4FF)
            .withOpacity(particle.opacity * (1 - y) * 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

      canvas.drawCircle(
        Offset(particle.x * size.width, y * size.height),
        particle.size,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant ParticlePainter oldDelegate) => true;
}
