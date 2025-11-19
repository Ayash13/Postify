import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/rounded_icon_button.dart';
import '../../widgets/glass_card.dart';

class GalleryScreen extends StatelessWidget {
  final List<String> generatedImages;

  const GalleryScreen({super.key, required this.generatedImages});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppTheme.buildGridPattern(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 20,
                  left: 20,
                  right: 20,
                  bottom: 20,
                ),
                child: _buildHeader(context),
              ),
            ),
            if (generatedImages.isEmpty)
              SliverFillRemaining(child: _buildEmptyState())
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    return _buildImageCard(generatedImages[index], index);
                  }, childCount: generatedImages.length),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        RoundedIconButton(
          icon: Icons.arrow_back_ios_new,
          onPressed: () => Get.back(),
          size: 48,
          backgroundColor: Colors.white.withOpacity(0.1),
        ),
        const SizedBox(width: 16),
        Text(
          'Generated Images',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor.withOpacity(0.6),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Icon(Icons.image_outlined, size: 60, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Text(
            'No images yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Generate your first AI-powered photo',
            style: TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildImageCard(String imageUrl, int index) {
    return GlassCard(
          onTap: () {},
          padding: EdgeInsets.zero,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  color: AppTheme.surfaceColor,
                  child: Center(
                    child: Icon(
                      Icons.image,
                      size: 48,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RoundedIconButton(
                          icon: Icons.download_outlined,
                          onPressed: () {},
                          size: 36,
                          backgroundColor: Colors.white.withOpacity(0.2),
                        ),
                        RoundedIconButton(
                          icon: Icons.share_outlined,
                          onPressed: () {},
                          size: 36,
                          backgroundColor: Colors.white.withOpacity(0.2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 300.ms, delay: (index * 50).ms)
        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1));
  }
}
