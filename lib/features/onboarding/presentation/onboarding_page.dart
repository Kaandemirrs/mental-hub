import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late final PageController _controller;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_index >= 2) {
      context.go('/login');
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _skip() {
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final horizontal = math.min(28, size.width * 0.07).toDouble();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: Column(
            children: [
              SizedBox(height: math.min(12, size.height * 0.015).toDouble()),
              _OnboardingTopBar(
                showSkip: _index < 2,
                onSkip: _skip,
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _index = i),
                  children: const [
                    _OnboardingSlide(
                      kind: _SlideKind.sleep,
                      title: 'Uykunuzu Takip Edin',
                      subtitle:
                          'Her gece kaç saat uyuduğunuzu kaydedin ve kalıplarınızı keşfedin.',
                    ),
                    _OnboardingSlide(
                      kind: _SlideKind.mood,
                      title: 'Ruh Halinizi Anlayın',
                      subtitle:
                          'Günlük duygu ve stres seviyenizi kaydedin, AI analiz etsin.',
                    ),
                    _OnboardingSlide(
                      kind: _SlideKind.balance,
                      title: 'Kendinize Zaman Ayırın',
                      subtitle:
                          'Nefes egzersizleri ve meditasyonla zihinsel denge kurun.',
                    ),
                  ],
                ),
              ),
              _DotsIndicator(activeIndex: _index, count: 3),
              SizedBox(height: math.min(18, size.height * 0.02).toDouble()),
              SizedBox(
                width: double.infinity,
                height: math.min(56, size.height * 0.07).toDouble(),
                child: FilledButton.icon(
                  onPressed: _goNext,
                  icon: Icon(
                    _index < 2 ? Icons.arrow_forward : Icons.play_arrow,
                    size: 20,
                  ),
                  label: Text(
                    _index < 2 ? 'Devam Et' : 'BAŞLA',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: _index < 2 ? 0 : 0.6,
                    ),
                  ),
                ),
              ),
              SizedBox(height: math.min(18, size.height * 0.02).toDouble()),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({required this.showSkip, required this.onSkip});

  final bool showSkip;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const _BrandMark(),
        const Spacer(),
        if (showSkip)
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
            ),
            child: const Text('Atla'),
          )
        else
          const SizedBox(width: 60),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final iconSize = math.min(20, size.width * 0.055).toDouble();
    final fontSize = math.min(16, size.width * 0.045).toDouble();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.spa, size: iconSize, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          'Mental-Sleep Hub',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}

enum _SlideKind { sleep, mood, balance }

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.kind,
    required this.title,
    required this.subtitle,
  });

  final _SlideKind kind;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final cardSize = math.min(size.width * 0.86, size.height * 0.42).toDouble();
    final titleSize = math.min(26, size.width * 0.07).toDouble();
    final subtitleSize = math.min(14, size.width * 0.041).toDouble();

    return Column(
      children: [
        const Spacer(),
        Center(
          child: Container(
            width: cardSize,
            height: cardSize,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: _Illustration(kind: kind),
            ),
          ),
        ),
        SizedBox(height: math.min(26, size.height * 0.03).toDouble()),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: titleSize,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.06),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: subtitleSize,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ),
        const Spacer(),
      ],
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.kind});

  final _SlideKind kind;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final iconSize = math.min(150, w * 0.42).toDouble();

        IconData icon;
        String? chip1;
        String? chip2;

        switch (kind) {
          case _SlideKind.sleep:
            icon = Icons.bedtime_rounded;
            chip1 = null;
            chip2 = null;
            break;
          case _SlideKind.mood:
            icon = Icons.self_improvement_rounded;
            chip1 = 'Sakin';
            chip2 = 'Enerjik';
            break;
          case _SlideKind.balance:
            icon = Icons.spa_rounded;
            chip1 = null;
            chip2 = null;
            break;
        }

        return Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryLight, AppColors.secondary],
                ),
              ),
            ),
            Positioned(
              left: -w * 0.15,
              top: -w * 0.2,
              child: _SoftCircle(diameter: w * 0.55, color: AppColors.accent),
            ),
            Positioned(
              right: -w * 0.18,
              bottom: -w * 0.18,
              child: _SoftCircle(diameter: w * 0.6, color: AppColors.primary),
            ),
            Align(
              alignment: Alignment.center,
              child: Container(
                width: w * 0.78,
                height: w * 0.78,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: AppColors.primary.withValues(alpha: 0.95),
                  ),
                ),
              ),
            ),
            if (chip1 != null)
              Positioned(
                left: w * 0.1,
                top: w * 0.18,
                child: _Chip(label: chip1, icon: Icons.favorite_rounded),
              ),
            if (chip2 != null)
              Positioned(
                right: w * 0.12,
                bottom: w * 0.18,
                child: _Chip(label: chip2, icon: Icons.wb_sunny_rounded),
              ),
            if (kind == _SlideKind.balance)
              Align(
                alignment: Alignment.center,
                child: Container(
                  width: w * 0.58,
                  height: w * 0.58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.surface.withValues(alpha: 0.65),
                      width: 4,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SoftCircle extends StatelessWidget {
  const _SoftCircle({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.12),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.accent),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.activeIndex, required this.count});

  final int activeIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 18 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.textMuted,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}
