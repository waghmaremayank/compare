import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

import '../widgets/login_icons.dart';

/// Login & sign-up screen implementing Figma node `360:137` ("signup").
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.onSignUpWithGoogle,
    this.onLogInWithGoogle,
    this.videoAssetPath = 'asset/video/video_b6d66db83a42.mp4.mp4',
  });

  final VoidCallback? onSignUpWithGoogle;
  final VoidCallback? onLogInWithGoogle;
  final String videoAssetPath;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Figma reference artboard dimensions (`402 x 874`).
  static const double _designWidth = 402.0;
  static const double _designHeight = 874.0;
  static const double _logoSize = 94.0;
  static const double _logoRadius = 18.173;
  static const double _logoTop = 260.0;
  static const double _buttonHeight = 56.0;
  static const double _signUpHorizontalInset = 53.0;
  static const double _logInHorizontalInset = 24.0;
  static const double _signUpBottom = 156.0;
  static const double _logInBottom = 78.0;

  late final VideoPlayerController _videoController;
  bool _isVideoInitialized = false;

  @override
  void initState() {
    super.initState();
    _videoController = VideoPlayerController.asset(widget.videoAssetPath);
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      await _videoController.initialize();
      await _videoController.setLooping(true);
      await _videoController.setVolume(0.0);
      await _videoController.play();
      if (!mounted) return;
      setState(() {
        _isVideoInitialized = true;
      });
    } catch (_) {
      // Keep fallback background visible when video plugin is unavailable (e.g. widget tests).
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  void _handleAuthTap(String label, VoidCallback? callback) {
    if (callback != null) {
      callback();
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label tapped')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1F120C),
      body: Stack(
        fit: StackFit.expand,
        children: [
          _VideoBackdrop(
            controller: _videoController,
            isInitialized: _isVideoInitialized,
          ),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double screenWidth = constraints.maxWidth;
              final double screenHeight = constraints.maxHeight;
              final double contentWidth = math.min(screenWidth, _designWidth);
              final double hScale = contentWidth / _designWidth;
              final double vScale = screenHeight / _designHeight;

              final double logoTop = _logoTop * vScale;
              final double logInBottom = _logInBottom * vScale;
              final double buttonGap = (_signUpBottom - (_logInBottom + _buttonHeight)) * vScale;

              return Center(
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: screenHeight,
                      maxWidth: contentWidth,
                    ),
                    child: IntrinsicHeight(
                      child: SizedBox(
                        width: contentWidth,
                        child: Column(
                          children: [
                            SizedBox(height: logoTop),
                            Container(
                              key: const ValueKey('brand_logo_card'),
                              width: _logoSize,
                              height: _logoSize,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(_logoRadius),
                              ),
                              child: const Center(
                                child: BrandChevronMark(
                                  size: _logoSize,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: _signUpHorizontalInset * hScale,
                              ),
                              child: _GoogleAuthButton(
                                key: const ValueKey('sign_up_google_button'),
                                label: 'Sign up with Google',
                                backgroundColor: const Color(0xFF1B1D1F),
                                textColor: const Color(0xFFF3F3F3),
                                borderRadius: 36,
                                height: _buttonHeight,
                                onPressed: () => _handleAuthTap(
                                  'Sign up with Google',
                                  widget.onSignUpWithGoogle,
                                ),
                              ),
                            ),
                            SizedBox(height: math.max(12.0, buttonGap)),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: _logInHorizontalInset * hScale,
                              ),
                              child: _GoogleAuthButton(
                                key: const ValueKey('log_in_google_button'),
                                label: 'Log in with Google',
                                backgroundColor: Colors.white,
                                textColor: const Color(0xFF1F1F1F),
                                borderRadius: 35,
                                height: _buttonHeight,
                                onPressed: () => _handleAuthTap(
                                  'Log in with Google',
                                  widget.onLogInWithGoogle,
                                ),
                              ),
                            ),
                            SizedBox(height: logInBottom),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _VideoBackdrop extends StatelessWidget {
  const _VideoBackdrop({
    required this.controller,
    required this.isInitialized,
  });

  final VideoPlayerController controller;
  final bool isInitialized;

  @override
  Widget build(BuildContext context) {
    final Size videoSize = controller.value.size;
    final bool canRenderVideo =
        isInitialized && videoSize.width > 0 && videoSize.height > 0;

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.35, -0.05),
              radius: 1.15,
              colors: [
                Color(0xFFE95C20),
                Color(0xFFC2370E),
                Color(0xFF2B1209),
              ],
            ),
          ),
        ),
        if (canRenderVideo)
          AnimatedOpacity(
            opacity: isInitialized ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 250),
            child: SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: videoSize.width,
                  height: videoSize.height,
                  child: VideoPlayer(controller),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GoogleAuthButton extends StatelessWidget {
  const _GoogleAuthButton({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    required this.borderRadius,
    required this.height,
    required this.onPressed,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final double borderRadius;
  final double height;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const GoogleLogoIcon(size: 22),
                  const SizedBox(width: 12),
                  Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      height: 24 / 16,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
