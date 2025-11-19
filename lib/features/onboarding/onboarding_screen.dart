import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/services/auth_service.dart';
import '../../core/utils/responsive.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback? onComplete;

  const OnboardingScreen({super.key, this.onComplete});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with SingleTickerProviderStateMixin {
  static const _buttonAnimationDuration = Duration(milliseconds: 200);
  static const _buttonPressDelay = Duration(milliseconds: 100);
  static const _buttonScaleEnd = 0.95;

  late AnimationController _buttonController;
  late Animation<double> _buttonScaleAnimation;
  final AuthService _authService = AuthService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _buttonController = AnimationController(
      vsync: this,
      duration: _buttonAnimationDuration,
    );
    _buttonScaleAnimation = Tween<double>(begin: 1.0, end: _buttonScaleEnd)
        .animate(
          CurvedAnimation(parent: _buttonController, curve: Curves.easeInOut),
        );
  }

  @override
  void dispose() {
    _buttonController.dispose();
    super.dispose();
  }

  Future<void> _handleGetStarted() async {
    if (_isLoading) return;

    _buttonController.forward().then((_) {
      _buttonController.reverse();
    });

    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.signInAnonymously();
      if (mounted) {
        Future.delayed(_buttonPressDelay, () {
          widget.onComplete?.call();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        Get.snackbar(
          'Error',
          e.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
          borderRadius: 20,
          margin: const EdgeInsets.all(20),
          duration: const Duration(seconds: 3),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final horizontalPadding = Responsive.getScaledPadding(context, 20.0);
    final topSpacing = Responsive.getScaledPadding(context, 20.0);
    final bottomSpacing = Responsive.getScaledPadding(context, 20.0);
    final headlineSpacing = Responsive.getScaledPadding(context, 40.0);

    return Scaffold(
      body: AppTheme.buildGridPattern(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              children: [
                SizedBox(height: topSpacing),
                _buildHeader(),
                const Spacer(),
                _buildHeadline(),
                SizedBox(height: headlineSpacing),
                _buildFeatureCards(),
                const Spacer(),
                _buildGetStartedButton(),
                SizedBox(height: bottomSpacing),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final logoSize = Responsive.getScaledSize(context, 40.0);
    final spacing = Responsive.getScaledPadding(context, 12.0);
    final fontSize = Responsive.getScaledFontSize(context, 24.0);

    return Row(
      children: [
        Container(
          width: logoSize,
          height: logoSize,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, const Color(0xFF808080), Colors.black],
            ),
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: spacing),
        Text(
          'Postify',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildHeadline() {
    final fontSize = Responsive.getScaledFontSize(context, 36.0);

    return RichText(
      textAlign: TextAlign.left,
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: AppTheme.textPrimary,
          height: 1.2,
          letterSpacing: -1,
        ),
        children: [
          const TextSpan(text: 'Transform your flat boring photo into\n'),
          TextSpan(
            text: 'Instagram-ready',
            style: TextStyle(color: const Color(0xFFB8D4A0)),
          ),
          const TextSpan(text: ' moments with AI'),
        ],
      ),
    );
  }

  Widget _buildFeatureCards() {
    const features = [
      _FeatureData(
        icon: Icons.photo_camera_outlined,
        text: 'Upload a single portrait and create multiple scenes',
      ),
      _FeatureData(
        icon: Icons.auto_awesome,
        text: 'AI generates travel and lifestyle scenes instantly',
      ),
      _FeatureData(
        icon: Icons.photo_library_outlined,
        text: 'Get Instagram-ready photos for beach, city, and more',
      ),
    ];

    return Column(
      children: features.map((feature) => _buildFeatureCard(feature)).toList(),
    );
  }

  Widget _buildFeatureCard(_FeatureData feature) {
    final cardPadding = Responsive.getScaledPadding(context, 20.0);
    final bottomMargin = Responsive.getScaledPadding(context, 16.0);
    final iconSize = Responsive.getScaledSize(context, 48.0);
    final iconInnerSize = Responsive.getScaledSize(context, 24.0);
    final spacing = Responsive.getScaledPadding(context, 16.0);
    final fontSize = Responsive.getScaledFontSize(context, 14.0);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomMargin),
      child: Container(
        padding: EdgeInsets.all(cardPadding),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.dividerColor, width: 1),
        ),
        child: Row(
          children: [
            Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Icon(
                feature.icon,
                color: AppTheme.textPrimary,
                size: iconInnerSize,
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: Text(
                feature.text,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGetStartedButton() {
    final buttonPadding = Responsive.getScaledPadding(context, 18.0);
    final fontSize = Responsive.getScaledFontSize(context, 16.0);
    final loaderSize = Responsive.getScaledSize(context, 20.0);

    return ScaleTransition(
      scale: _buttonScaleAnimation,
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: _isLoading ? null : _handleGetStarted,
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.symmetric(vertical: buttonPadding),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            elevation: 8,
          ),
          child: _isLoading
              ? SizedBox(
                  height: loaderSize,
                  width: loaderSize,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppTheme.backgroundColor,
                    ),
                  ),
                )
              : Text(
                  'Get Started',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.backgroundColor,
                  ),
                ),
        ),
      ),
    );
  }
}

class _FeatureData {
  final IconData icon;
  final String text;

  const _FeatureData({required this.icon, required this.text});
}
