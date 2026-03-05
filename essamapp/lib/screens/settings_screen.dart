import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final Function(ThemeMode)? onThemeChanged;
  const SettingsScreen({super.key, this.onThemeChanged});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  bool dark = false;
  bool grid = true;

  late AnimationController _bgCtrl;
  late AnimationController _cardCtrl;
  late Animation<double> _cardFade;
  late Animation<Offset> _cardSlide;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
    _cardCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _cardFade = CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOut);
    _cardSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutCubic));
    _cardCtrl.forward();
    _load();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      dark = p.getBool('dark') ?? false;
      grid = p.getBool('grid') ?? true;
    });
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('dark', dark);
    await p.setBool('grid', grid);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return AnimatedBuilder(
      animation: _bgCtrl,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + _bgCtrl.value * 0.5, -1 + _bgCtrl.value * 0.3),
              end: Alignment(1 - _bgCtrl.value * 0.3, 1 - _bgCtrl.value * 0.5),
              colors: t.bgGradient,
              stops: [0.0, 0.3, 0.7 + _bgCtrl.value * 0.1, 1.0],
            ),
          ),
          child: child,
        );
      },
      child: Stack(
        children: [
          ..._buildParticles(),
          SafeArea(
            child: FadeTransition(
              opacity: _cardFade,
              child: SlideTransition(
                position: _cardSlide,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: [t.textPrimary, t.accentGradient[1]],
                        ).createShader(bounds),
                        child: Text('Réglages',
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: t.textPrimary)),
                      ),
                      const SizedBox(height: 4),
                      Text('Personnalisez votre expérience',
                          style: TextStyle(fontSize: 14, color: t.textSecondary)),
                      const SizedBox(height: 28),

                      _sectionHeader('Apparence'),
                      const SizedBox(height: 12),

                      _glassSettingCard(
                        icon: Icons.dark_mode_rounded,
                        iconGradient: const [Color(0xFF2D3436), Color(0xFF636E72)],
                        title: 'Mode Sombre',
                        subtitle: dark ? 'Activé' : 'Désactivé',
                        trailing: Switch.adaptive(
                          value: dark,
                          activeTrackColor: t.switchActiveTrack,
                          inactiveThumbColor: t.switchInactiveThumb,
                          inactiveTrackColor: t.switchInactiveTrack,
                          onChanged: (v) {
                            setState(() => dark = v);
                            _save();
                            widget.onThemeChanged
                                ?.call(v ? ThemeMode.dark : ThemeMode.light);
                          },
                        ),
                      ),
                      const SizedBox(height: 12),

                      _glassSettingCard(
                        icon: Icons.grid_view_rounded,
                        iconGradient: t.accentGradient,
                        title: 'Vue en grille',
                        subtitle: grid ? 'Activé' : 'Désactivé',
                        trailing: Switch.adaptive(
                          value: grid,
                          activeTrackColor: t.switchActiveTrack,
                          inactiveThumbColor: t.switchInactiveThumb,
                          inactiveTrackColor: t.switchInactiveTrack,
                          onChanged: (v) {
                            setState(() => grid = v);
                            _save();
                          },
                        ),
                      ),
                      const SizedBox(height: 28),

                      _sectionHeader('Données'),
                      const SizedBox(height: 12),

                      _glassSettingCard(
                        icon: Icons.save_rounded,
                        iconGradient: const [Color(0xFF00B894), Color(0xFF55EFC4)],
                        title: 'Sauvegarder',
                        subtitle: 'Enregistrer les préférences',
                        trailing: GestureDetector(
                          onTap: () async {
                            await _save();
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: const Text('Préférences enregistrées'),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              backgroundColor: t.snackSuccess,
                            ));
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: t.accentGradient),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: t.accentGradient[0].withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Text('Sauver',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      _sectionHeader('Application'),
                      const SizedBox(height: 12),

                      _glassSettingCard(
                        icon: Icons.info_outline_rounded,
                        iconGradient: t.pinkGradient,
                        title: 'EssamApp',
                        subtitle: 'Version 1.0.0 • Flutter',
                        trailing: Icon(Icons.chevron_right_rounded,
                            color: t.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title) {
    final t = AppTheme.of(context);
    return Text(title.toUpperCase(),
        style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: t.textSecondary));
  }

  Widget _glassSettingCard({
    required IconData icon,
    required List<Color> iconGradient,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    final t = AppTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: t.blurSigma, sigmaY: t.blurSigma),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: t.glassColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.glassBorder, width: 1),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: iconGradient),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: iconGradient.first.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15, color: t.textPrimary)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(fontSize: 13, color: t.textSecondary)),
              ]),
            ),
            trailing,
          ]),
        ),
      ),
    );
  }

  List<Widget> _buildParticles() {
    final t = AppTheme.of(context);
    final rng = Random(99);
    return List.generate(10, (i) {
      final size = 3.0 + rng.nextDouble() * 6;
      final left = rng.nextDouble();
      final top = rng.nextDouble();
      return Positioned(
        left: left * MediaQuery.of(context).size.width,
        top: top * MediaQuery.of(context).size.height,
        child: AnimatedBuilder(
          animation: _bgCtrl,
          builder: (context, child) {
            return Opacity(
              opacity: 0.08 + _bgCtrl.value * 0.1,
              child: Transform.translate(
                offset: Offset(
                    sin(_bgCtrl.value * pi * 2 + i) * 6,
                    cos(_bgCtrl.value * pi * 2 + i) * 6),
                child: child,
              ),
            );
          },
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i.isEven ? t.particle1 : t.particle2,
            ),
          ),
        ),
      );
    });
  }
}
