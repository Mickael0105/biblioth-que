import 'dart:ui';
import 'package:flutter/material.dart';

import '../models/book.dart';
import '../utils/app_theme.dart';
import 'add_book_screen.dart';

class BookDetails extends StatefulWidget {
  final Book book;
  final void Function(Book) onToggleFavorite;
  const BookDetails(
      {super.key, required this.book, required this.onToggleFavorite});

  @override
  State<BookDetails> createState() => _BookDetailsState();
}

class _BookDetailsState extends State<BookDetails>
    with TickerProviderStateMixin {
  late Book book;
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;
  late AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();
    book = widget.book;
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));
    _ctrl.forward();
    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  Future<void> _edit() async {
    final res = await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => AddBookScreen(book: book)));
    if (res is Book) {
      Navigator.of(context).pop({'edited': res});
    }
  }

  Future<void> _delete() async {
    final t = AppTheme.of(context);
    final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              backgroundColor: t.dialogBg,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: Text('Supprimer le livre',
                  style: TextStyle(color: t.textPrimary)),
              content: Text('Voulez-vous vraiment supprimer ce livre ?',
                  style: TextStyle(color: t.textSecondary)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    child: Text('Annuler',
                        style: TextStyle(color: t.textSecondary))),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: t.pinkGradient),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent),
                      child: const Text('Supprimer')),
                ),
              ],
            ));
    if (ok == true) {
      Navigator.of(context).pop({'deleted': true, 'id': book.id});
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(
                    -1 + _bgCtrl.value * 0.5, -1 + _bgCtrl.value * 0.3),
                end: Alignment(
                    1 - _bgCtrl.value * 0.3, 1 - _bgCtrl.value * 0.5),
                colors: t.bgGradient,
                stops: [0.0, 0.3, 0.7 + _bgCtrl.value * 0.1, 1.0],
              ),
            ),
            child: child,
          );
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              backgroundColor: t.appBarBg,
              leading: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: t.overlayDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: t.glassBorder),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.arrow_back_rounded,
                            color: t.isDark ? Colors.white : Colors.white),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                _actionBtn(
                  icon: book.favorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_outline_rounded,
                  color: book.favorite
                      ? const Color(0xFFFD79A8)
                      : Colors.white,
                  onTap: () {
                    widget.onToggleFavorite(book);
                    setState(() {});
                  },
                ),
                _actionBtn(icon: Icons.edit_rounded, onTap: _edit),
                _actionBtn(icon: Icons.delete_rounded, onTap: _delete),
                const SizedBox(width: 8),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: 'book_${book.id}',
                      child: book.imageUrl != null && book.imageUrl!.isNotEmpty
                          ? Image.network(book.imageUrl!, fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: t.accentGradient,
                                      ),
                                    ),
                                    child: const Icon(Icons.menu_book_rounded,
                                        size: 80, color: Colors.white30),
                                  ))
                          : Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: t.accentGradient,
                                ),
                              ),
                              child: const Icon(Icons.menu_book_rounded,
                                  size: 80, color: Colors.white30),
                            ),
                    ),
                    // Gradient overlay
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: t.imageOverlayGradient,
                        ),
                      ),
                    ),
                    // Title
                    Positioned(
                      left: 20,
                      right: 20,
                      bottom: 20,
                      child: Text(
                        book.title,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: t.isDark ? Colors.white : t.textPrimary,
                          shadows: [
                            Shadow(
                                blurRadius: 10,
                                color: t.isDark
                                    ? Colors.black54
                                    : Colors.white.withOpacity(0.8)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Author glass card
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(
                                sigmaX: t.blurSigma, sigmaY: t.blurSigma),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: t.glassColor,
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: t.glassBorder, width: 1),
                              ),
                              child: Row(children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                        colors: t.accentGradient),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: t.accentGradient[0]
                                            .withOpacity(0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(Icons.person_rounded,
                                      color: Colors.white, size: 18),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(book.author,
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: t.textPrimary)),
                                        if (book.year.isNotEmpty)
                                          Text(book.year,
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  color: t.textSecondary)),
                                      ]),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [
                                      t.accentGradient[0].withOpacity(0.2),
                                      t.accentGradient[1].withOpacity(0.2),
                                    ]),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(book.category,
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13,
                                          color: t.accentGradient[1])),
                                ),
                              ]),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Gradient divider
                        Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [
                              Colors.transparent,
                              t.accentGradient[0].withOpacity(0.4),
                              t.accentGradient[1].withOpacity(0.4),
                              Colors.transparent,
                            ]),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Summary
                        if (book.summary.isNotEmpty) ...[
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [t.textPrimary, t.accentGradient[1]],
                            ).createShader(bounds),
                            child: Text('Résumé',
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: t.textPrimary)),
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(18),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                  sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: t.cardSurface,
                                  borderRadius: BorderRadius.circular(18),
                                  border:
                                      Border.all(color: t.glassBorder),
                                ),
                                child: Text(book.summary,
                                    style: TextStyle(
                                        fontSize: 15,
                                        height: 1.7,
                                        color: t.textSecondary)),
                              ),
                            ),
                          ),
                        ],

                        // Image reference
                        if (book.imageUrl != null &&
                            book.imageUrl!.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(
                                  sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: t.cardSurface,
                                  borderRadius: BorderRadius.circular(14),
                                  border:
                                      Border.all(color: t.glassBorder),
                                ),
                                child: Row(children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: [
                                        t.accentGradient[0].withOpacity(0.3),
                                        t.accentGradient[1].withOpacity(0.3),
                                      ]),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                    ),
                                    child: Icon(Icons.link_rounded,
                                        size: 16, color: t.textSecondary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Référence image',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight:
                                                      FontWeight.w600,
                                                  color:
                                                      t.textSecondary)),
                                          const SizedBox(height: 2),
                                          Text(book.imageUrl!,
                                              maxLines: 1,
                                              overflow:
                                                  TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  color: t.accentGradient[1]
                                                      .withOpacity(0.7))),
                                        ]),
                                  ),
                                ]),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(
      {required IconData icon,
      Color color = Colors.white,
      required VoidCallback onTap}) {
    final t = AppTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: t.overlayDark,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: t.glassBorder),
            ),
            child: IconButton(
              icon: Icon(icon, color: color, size: 22),
              onPressed: onTap,
            ),
          ),
        ),
      ),
    );
  }
}
