import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/book.dart';
import '../utils/app_theme.dart';


class FavoritesScreen extends StatelessWidget {
  final List<Book> books;
  final void Function(Book) onToggle;
  const FavoritesScreen({super.key, required this.books, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final favs = books.where((b) => b.favorite).toList();
    return _FavoritesBody(favs: favs, allBooks: books, onToggle: onToggle);
  }
}

class _FavoritesBody extends StatefulWidget {
  final List<Book> favs;
  final List<Book> allBooks;
  final void Function(Book) onToggle;
  const _FavoritesBody(
      {required this.favs, required this.allBooks, required this.onToggle});

  @override
  State<_FavoritesBody> createState() => _FavoritesBodyState();
}

class _FavoritesBodyState extends State<_FavoritesBody>
    with TickerProviderStateMixin {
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
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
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
              colors: t.favGradient,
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: t.pinkGradient),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                    color: t.pinkGradient[0].withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4)),
                              ],
                            ),
                            child: const Icon(Icons.favorite_rounded,
                                color: Colors.white, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: [t.textPrimary, t.pinkGradient[0]],
                                  ).createShader(bounds),
                                  child: Text('Favoris',
                                      style: TextStyle(
                                          fontSize: 28,
                                          fontWeight: FontWeight.bold,
                                          color: t.textPrimary)),
                                ),
                                Text(
                                  '${widget.favs.length} livre${widget.favs.length > 1 ? 's' : ''} favori${widget.favs.length > 1 ? 's' : ''}',
                                  style: TextStyle(fontSize: 14, color: t.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Expanded(
                      child: widget.favs.isEmpty
                          ? _emptyState()
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: widget.favs.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 12),
                              itemBuilder: (_, i) => _glassFavCard(widget.favs[i]),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    final t = AppTheme.of(context);
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: t.cardSurface,
            shape: BoxShape.circle,
            border: Border.all(color: t.glassBorder),
          ),
          child: Icon(Icons.favorite_outline_rounded,
              size: 48, color: t.textSecondary),
        ),
        const SizedBox(height: 20),
        Text('Aucun favori',
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.w700, color: t.textPrimary)),
        const SizedBox(height: 8),
        Text('Ajoutez des livres à vos favoris\npour les retrouver ici.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: t.textSecondary, height: 1.5)),
      ]),
    );
  }

  Widget _glassFavCard(Book b) {
    final t = AppTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: t.blurSigma, sigmaY: t.blurSigma),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: t.glassColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: t.glassBorder, width: 1),
          ),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 50,
                height: 70,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    t.pinkGradient[0].withOpacity(t.isDark ? 0.2 : 0.1),
                    t.pinkGradient[1].withOpacity(t.isDark ? 0.2 : 0.1),
                  ]),
                ),
                child: b.imageUrl != null && b.imageUrl!.isNotEmpty
                    ? Image.network(b.imageUrl!, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Icon(Icons.menu_book_rounded, size: 24, color: t.textSecondary))
                    : Icon(Icons.menu_book_rounded, size: 24, color: t.textSecondary),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.title,
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15, color: t.textPrimary)),
                const SizedBox(height: 2),
                Text('${b.author} • ${b.year}',
                    style: TextStyle(fontSize: 13, color: t.textSecondary)),
              ]),
            ),
            GestureDetector(
              onTap: () => widget.onToggle(b),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: t.pinkGradient),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                        color: t.pinkGradient[0].withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 3)),
                  ],
                ),
                child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  List<Widget> _buildParticles() {
    final t = AppTheme.of(context);
    final rng = Random(77);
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
              color: i.isEven ? t.favParticle1 : t.favParticle2,
            ),
          ),
        ),
      );
    });
  }
}
