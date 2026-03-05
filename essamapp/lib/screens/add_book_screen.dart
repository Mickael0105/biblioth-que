import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/book.dart';
import '../utils/app_theme.dart';

class AddBookScreen extends StatefulWidget {
  final Book? book;
  const AddBookScreen({super.key, this.book});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen>
    with TickerProviderStateMixin {
  final _key = GlobalKey<FormState>();
  late TextEditingController _title, _author, _image, _year, _summary;
  String _selectedCategory = 'Fiction';

  final _categories = [
    'Fiction', 'Non-Fiction', 'Science', 'History',
    'Philosophy', 'Biography', 'Children',
  ];

  late AnimationController _bgCtrl;
  late AnimationController _formCtrl;
  late Animation<double> _formFade;
  late Animation<Offset> _formSlide;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.book?.title);
    _author = TextEditingController(text: widget.book?.author);
    _image = TextEditingController(text: widget.book?.imageUrl ?? '');
    _year = TextEditingController(text: widget.book?.year);
    _summary = TextEditingController(text: widget.book?.summary);
    _selectedCategory = widget.book?.category ?? 'Fiction';

    _image.addListener(() => setState(() {}));

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
    _formCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _formFade = CurvedAnimation(parent: _formCtrl, curve: Curves.easeOut);
    _formSlide = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _formCtrl, curve: Curves.easeOutCubic));
    _formCtrl.forward();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _formCtrl.dispose();
    _title.dispose();
    _author.dispose();
    _image.dispose();
    _year.dispose();
    _summary.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_key.currentState!.validate()) return;
    final b = Book(
      id: widget.book?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      author: _author.text.trim(),
      category: _selectedCategory,
      imageUrl: _image.text.trim(),
      year: _year.text.trim(),
      summary: _summary.text.trim(),
      favorite: widget.book?.favorite ?? false,
    );
    Navigator.of(context).pop(b);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    final hasImage = _image.text.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedBuilder(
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
                opacity: _formFade,
                child: SlideTransition(
                  position: _formSlide,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // Header
                      Row(children: [
                        Container(
                          decoration: BoxDecoration(
                            color: t.cardSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: t.glassBorder),
                          ),
                          child: IconButton(
                            icon: Icon(Icons.arrow_back_rounded, color: t.textPrimary),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: [t.textPrimary, t.accentGradient[1]],
                            ).createShader(bounds),
                            child: Text(
                              widget.book == null ? 'Ajouter un livre' : 'Modifier le livre',
                              style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: t.textPrimary),
                            ),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 24),

                      // Image preview
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: t.blurSigma, sigmaY: t.blurSigma),
                          child: Container(
                            height: 180,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: t.glassColor,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: t.glassBorder, width: 1.5),
                            ),
                            child: hasImage
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Image.network(
                                      _image.text.trim(),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => _placeholderImage(),
                                    ),
                                  )
                                : _placeholderImage(),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Form
                      ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: t.glassColor,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: t.glassBorder, width: 1.5),
                            ),
                            child: Form(
                              key: _key,
                              child: Column(children: [
                                _glassField(_title, 'Titre', Icons.title_rounded),
                                const SizedBox(height: 14),
                                _glassField(_author, 'Auteur', Icons.person_outline_rounded),
                                const SizedBox(height: 14),
                                _categoryDropdown(),
                                const SizedBox(height: 14),
                                _glassField(_image, 'URL de l\'image', Icons.image_rounded, required: false),
                                const SizedBox(height: 14),
                                _glassField(_year, 'Année', Icons.calendar_month_rounded),
                                const SizedBox(height: 14),
                                _glassField(_summary, 'Résumé', Icons.description_rounded,
                                    maxLines: 4, required: false),
                                const SizedBox(height: 24),

                                // Save button
                                SizedBox(
                                  width: double.infinity,
                                  height: 56,
                                  child: GestureDetector(
                                    onTap: _submit,
                                    child: Container(
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: t.accentGradient),
                                        borderRadius: BorderRadius.circular(18),
                                        boxShadow: [
                                          BoxShadow(
                                            color: t.accentGradient[0].withOpacity(0.4),
                                            blurRadius: 15,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                                        const Icon(Icons.save_rounded, color: Colors.white),
                                        const SizedBox(width: 8),
                                        Text(
                                          widget.book == null ? 'Enregistrer' : 'Mettre à jour',
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white),
                                        ),
                                      ]),
                                    ),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholderImage() {
    final t = AppTheme.of(context);
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      ShaderMask(
        shaderCallback: (bounds) =>
            LinearGradient(colors: t.accentGradient).createShader(bounds),
        child: Icon(Icons.add_photo_alternate_rounded,
            size: 48, color: t.textPrimary),
      ),
      const SizedBox(height: 8),
      Text('Aperçu de l\'image',
          style: TextStyle(color: t.textSecondary, fontSize: 13)),
    ]);
  }

  Widget _glassField(TextEditingController c, String label, IconData icon,
      {int maxLines = 1, bool required = true}) {
    final t = AppTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.inputBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.inputBorder),
      ),
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        style: TextStyle(color: t.textPrimary, fontSize: 15),
        validator: required ? (v) => (v == null || v.trim().isEmpty) ? 'Requis' : null : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: t.textSecondary, fontSize: 14),
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: t.accentGradient),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _categoryDropdown() {
    final t = AppTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.inputBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.inputBorder),
      ),
      child: Row(children: [
        Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: t.accentGradient),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.category_rounded, size: 16, color: Colors.white),
        ),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedCategory,
              isExpanded: true,
              dropdownColor: t.dropdownBg,
              icon: Icon(Icons.expand_more_rounded, color: t.textSecondary),
              style: TextStyle(color: t.textPrimary, fontSize: 15),
              items: _categories.map((c) {
                return DropdownMenuItem(value: c, child: Text(c));
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedCategory = v);
              },
            ),
          ),
        ),
        const SizedBox(width: 12),
      ]),
    );
  }

  List<Widget> _buildParticles() {
    final t = AppTheme.of(context);
    final rng = Random(55);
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
