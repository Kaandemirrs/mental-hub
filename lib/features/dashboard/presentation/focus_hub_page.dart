import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class FocusHubPage extends StatefulWidget {
  const FocusHubPage({super.key});

  @override
  State<FocusHubPage> createState() => _FocusHubPageState();
}

class _FocusHubPageState extends State<FocusHubPage> {
  Timer? _timer;
  bool _running = false;
  int _completed = 3;

  int _workMinutes = 25;
  int _breakMinutes = 5;
  bool _isWork = true;
  int _remainingSeconds = 25 * 60;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _setWorkMinutes(int m) {
    setState(() {
      _workMinutes = m;
      if (_isWork && !_running) _remainingSeconds = _workMinutes * 60;
    });
  }

  void _setBreakMinutes(int m) {
    setState(() {
      _breakMinutes = m;
      if (!_isWork && !_running) _remainingSeconds = _breakMinutes * 60;
    });
  }

  void _toggleMode(bool work) {
    if (_running) return;
    setState(() {
      _isWork = work;
      _remainingSeconds = (_isWork ? _workMinutes : _breakMinutes) * 60;
    });
  }

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }

    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds -= 1);
        return;
      }

      setState(() {
        _remainingSeconds = 0;
        _running = false;
        _timer?.cancel();
        if (_isWork) _completed += 1;
        _isWork = !_isWork;
        _remainingSeconds = (_isWork ? _workMinutes : _breakMinutes) * 60;
      });
    });
  }

  String get _timeText {
    final m = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get _progress {
    final total = (_isWork ? _workMinutes : _breakMinutes) * 60;
    if (total == 0) return 0;
    return 1 - (_remainingSeconds / total);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final horizontal = (size.width * 0.06).clamp(16.0, 22.0);
    final ringSize = math.min(size.width * 0.74, 290.0);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primaryLight, AppColors.background],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(horizontal, 14, horizontal, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryLight,
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          'C',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Zihin Uyku',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    _IconBox(icon: Icons.settings_rounded, onTap: () {}),
                  ],
                ),
                const SizedBox(height: 14),
                _SegmentedPill(
                  left: 'Pomodoro',
                  right: 'Uyku Alarmı',
                  index: 0,
                  onChanged: (_) {},
                ),
                const SizedBox(height: 12),
                _ModePills(
                  isWork: _isWork,
                  onWork: () => _toggleMode(true),
                  onBreak: () => _toggleMode(false),
                ),
                const SizedBox(height: 18),
                Center(
                  child: SizedBox(
                    width: ringSize,
                    height: ringSize,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: ringSize,
                          height: ringSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.surface,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.textPrimary.withValues(alpha: 0.06),
                                blurRadius: 26,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: ringSize,
                          height: ringSize,
                          child: CircularProgressIndicator(
                            value: _running ? _progress : 0,
                            strokeWidth: 10,
                            backgroundColor:
                                AppColors.primaryLight.withValues(alpha: 0.8),
                            valueColor:
                                const AlwaysStoppedAnimation(AppColors.primary),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _timeText,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w900,
                                fontSize: 44,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'KALAN SÜRE',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.0,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _DurationCard(
                  title: 'ÇALIŞMA SÜRESİ',
                  options: const [15, 20, 25, 30],
                  selected: _workMinutes,
                  unit: 'dk',
                  onTap: _setWorkMinutes,
                ),
                const SizedBox(height: 10),
                _DurationCard(
                  title: 'MOLA SÜRESİ',
                  options: const [5, 10, 15],
                  selected: _breakMinutes,
                  unit: 'dk',
                  onTap: _setBreakMinutes,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.05),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Text(
                        'Tamamlanan Oturumlar: $_completed',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 56,
                  child: FilledButton(
                    onPressed: _toggleTimer,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.surface,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      _running ? 'Duraklat' : 'Başlat',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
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
}

class _IconBox extends StatelessWidget {
  const _IconBox({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.25)),
          ),
          child: Icon(icon, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _SegmentedPill extends StatelessWidget {
  const _SegmentedPill({
    required this.left,
    required this.right,
    required this.index,
    required this.onChanged,
  });

  final String left;
  final String right;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.primaryLight.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.textMuted.withValues(alpha: 0.16)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final half = width / 2;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: index == 0 ? 0 : half,
                top: 0,
                bottom: 0,
                width: half,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _SegButton(
                      text: left,
                      isActive: index == 0,
                      onTap: () => onChanged(0),
                      activeTextColor: AppColors.surface,
                    ),
                  ),
                  Expanded(
                    child: _SegButton(
                      text: right,
                      isActive: index == 1,
                      onTap: () => onChanged(1),
                      activeTextColor: AppColors.surface,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ModePills extends StatelessWidget {
  const _ModePills({required this.isWork, required this.onWork, required this.onBreak});

  final bool isWork;
  final VoidCallback onWork;
  final VoidCallback onBreak;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ModeButton(
            text: 'Çalışma',
            icon: Icons.work_outline_rounded,
            selected: isWork,
            onTap: onWork,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ModeButton(
            text: 'Mola',
            icon: Icons.coffee_outlined,
            selected: !isWork,
            onTap: onBreak,
          ),
        ),
      ],
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.text,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String text;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.45)
                  : AppColors.textMuted.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegButton extends StatelessWidget {
  const _SegButton({
    required this.text,
    required this.isActive,
    required this.onTap,
    required this.activeTextColor,
  });

  final String text;
  final bool isActive;
  final VoidCallback onTap;
  final Color activeTextColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isActive ? activeTextColor : AppColors.textSecondary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _DurationCard extends StatelessWidget {
  const _DurationCard({
    required this.title,
    required this.options,
    required this.selected,
    required this.unit,
    required this.onTap,
  });

  final String title;
  final List<int> options;
  final int selected;
  final String unit;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: options.map((m) {
              final active = m == selected;
              return _MinuteChip(
                text: '$m',
                active: active,
                suffix: unit,
                onTap: () => onTap(m),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MinuteChip extends StatelessWidget {
  const _MinuteChip({
    required this.text,
    required this.active,
    required this.suffix,
    required this.onTap,
  });

  final String text;
  final bool active;
  final String suffix;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.primaryLight,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                text,
                style: TextStyle(
                  color: active ? AppColors.surface : AppColors.textPrimary,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                suffix,
                style: TextStyle(
                  color: active
                      ? AppColors.surface.withValues(alpha: 0.9)
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

