import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';
import '../models/book.dart';
import '../utils/app_theme.dart';
import 'book_details.dart';
import 'favorites_screen.dart';
import 'add_book_screen.dart';
import 'settings_screen.dart';
import 'about_screen.dart';

class HomeScreen extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  final bool isAdmin;
  const HomeScreen(
      {super.key, required this.onThemeChanged, this.isAdmin = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin {
  List<Book> books = [];
  List<Book> displayed = [];
  String search = '';
  String selectedCategory = 'All';
  bool grid = true;
  int _navIndex = 0;

  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;
  late AnimationController _bgCtrl;

  final List<String> categories = [
    'All', 'Fiction', 'Non-Fiction', 'Science',
    'History', 'Philosophy', 'Biography', 'Children',
  ];

  static const Map<String, IconData> _categoryIcons = {
    'All': Icons.apps_rounded,
    'Fiction': Icons.auto_stories_rounded,
    'Non-Fiction': Icons.menu_book_rounded,
    'Science': Icons.science_rounded,
    'History': Icons.history_edu_rounded,
    'Philosophy': Icons.psychology_rounded,
    'Biography': Icons.person_search_rounded,
    'Children': Icons.child_care_rounded,
  };

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 6))
      ..repeat(reverse: true);
    _loadBooks();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('books') ?? [];
    if (data.isEmpty) {
      books = _sampleBooks();
    } else {
      books = data
          .map((e) => Book.fromMap(Map<String, dynamic>.from(jsonDecode(e))))
          .toList();
    }
    setState(() => displayed = List.from(books));
    _fadeCtrl.forward();
  }

  Future<void> _saveBooks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = books.map((b) => jsonEncode(b.toMap())).toList();
    await prefs.setStringList('books', data);
  }

  List<Book> _sampleBooks() {
    return [
      Book(id: '1', title: 'Le Petit Prince', author: 'Antoine de Saint-Exupéry', category: 'Fiction', year: '1943', imageUrl: 'https://covers.openlibrary.org/b/id/12844454-M.jpg', summary: 'Un pilote d\'avion rencontre un petit garçon venu d\'une autre planète. Un classique intemporel sur l\'amour, l\'amitié et le sens de la vie.'),
      Book(id: '2', title: 'Les Misérables', author: 'Victor Hugo', category: 'Fiction', year: '1862', imageUrl: 'https://covers.openlibrary.org/b/id/12818846-M.jpg', summary: 'L\'histoire de Jean Valjean, ancien forçat en quête de rédemption dans la France du XIXe siècle.'),
      Book(id: '3', title: 'Sapiens', author: 'Yuval Noah Harari', category: 'Non-Fiction', year: '2011', imageUrl: 'https://covers.openlibrary.org/b/id/10523091-M.jpg', summary: 'Une brève histoire de l\'humanité. Harari retrace l\'évolution de notre espèce.'),
      Book(id: '4', title: 'Thinking, Fast and Slow', author: 'Daniel Kahneman', category: 'Non-Fiction', year: '2011', imageUrl: 'https://covers.openlibrary.org/b/id/7355100-M.jpg', summary: 'Le prix Nobel Daniel Kahneman explore les deux systèmes qui gouvernent notre pensée.'),
      Book(id: '5', title: 'Cosmos', author: 'Carl Sagan', category: 'Science', year: '1980', imageUrl: 'https://covers.openlibrary.org/b/id/295544-M.jpg', summary: 'Un voyage extraordinaire à travers l\'univers, explorant les étoiles et les galaxies.'),
      Book(id: '6', title: 'A Brief History of Time', author: 'Stephen Hawking', category: 'Science', year: '1988', imageUrl: 'https://covers.openlibrary.org/b/id/8584390-M.jpg', summary: 'Stephen Hawking explique les concepts les plus complexes de la physique.'),
      Book(id: '7', title: 'Guns, Germs, and Steel', author: 'Jared Diamond', category: 'History', year: '1997', imageUrl: 'https://covers.openlibrary.org/b/id/8479576-M.jpg', summary: 'Pourquoi certaines civilisations ont-elles dominé le monde ?'),
      Book(id: '8', title: 'L\'Art de la Guerre', author: 'Sun Tzu', category: 'History', year: '-500', imageUrl: 'https://covers.openlibrary.org/b/id/12645114-M.jpg', summary: 'Le plus ancien traité de stratégie militaire au monde.'),
      Book(id: '9', title: 'Méditations', author: 'Marc Aurèle', category: 'Philosophy', year: '170', imageUrl: 'https://covers.openlibrary.org/b/id/9274159-M.jpg', summary: 'Les réflexions personnelles de l\'empereur romain sur la vertu et la sagesse.'),
      Book(id: '10', title: 'Le Prince', author: 'Nicolas Machiavel', category: 'Philosophy', year: '1532', imageUrl: 'https://covers.openlibrary.org/b/id/12851419-M.jpg', summary: 'Un traité politique fondateur sur l\'art de gouverner.'),
      Book(id: '11', title: 'Steve Jobs', author: 'Walter Isaacson', category: 'Biography', year: '2011', imageUrl: 'https://covers.openlibrary.org/b/id/7883019-M.jpg', summary: 'La biographie autorisée du fondateur d\'Apple.'),
      Book(id: '12', title: 'Becoming', author: 'Michelle Obama', category: 'Biography', year: '2018', imageUrl: 'https://covers.openlibrary.org/b/id/8525161-M.jpg', summary: 'L\'ancienne Première Dame des États-Unis raconte son parcours inspirant.'),
      Book(id: '13', title: 'Le Petit Nicolas', author: 'René Goscinny', category: 'Children', year: '1959', imageUrl: 'https://covers.openlibrary.org/b/id/375885-M.jpg', summary: 'Les aventures hilarantes d\'un écolier français et de ses amis.'),
      Book(id: '14', title: 'Charlie et la Chocolaterie', author: 'Roald Dahl', category: 'Children', year: '1964', imageUrl: 'https://covers.openlibrary.org/b/id/8512604-M.jpg', summary: 'Charlie gagne un ticket d\'or pour visiter la fabuleuse chocolaterie de Willy Wonka.'),
    ];
  }

  void _filter() {
    final s = search.trim().toLowerCase();
    setState(() {
      displayed = books.where((b) {
        final matchSearch = s.isEmpty ||
            b.title.toLowerCase().contains(s) ||
            b.author.toLowerCase().contains(s);
        final matchCategory =
            selectedCategory == 'All' || b.category == selectedCategory;
        return matchSearch && matchCategory;
      }).toList();
    });
  }

  void _toggleFavorite(Book b) {
    setState(() {
      final idx = books.indexWhere((x) => x.id == b.id);
      if (idx >= 0) {
        books[idx] = books[idx].copyWith(favorite: !books[idx].favorite);
        _saveBooks();
        _filter();
      }
    });
  }

  Future<void> _openAdd() async {
    final res = await Navigator.of(context)
        .push<Book?>(MaterialPageRoute(builder: (_) => AddBookScreen()));
    if (res != null) {
      setState(() {
        books.insert(0, res);
        search = '';
        selectedCategory = 'All';
      });
      await _saveBooks();
      _filter();
    }
  }

  Future<void> _openAddOrEdit(Book b) async {
    final res = await Navigator.of(context)
        .push<Book?>(MaterialPageRoute(builder: (_) => AddBookScreen(book: b)));
    if (res != null) {
      setState(() {
        final idx = books.indexWhere((x) => x.id == res.id);
        if (idx >= 0) books[idx] = res;
      });
      await _saveBooks();
      _filter();
    }
  }

  Widget _currentPage() {
    switch (_navIndex) {
      case 0:
        return _homePage();
      case 1:
        return FavoritesScreen(books: books, onToggle: _toggleFavorite);
      case 2:
        return const AboutScreen();
      case 3:
        return SettingsScreen(onThemeChanged: widget.onThemeChanged);
      default:
        return _homePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppTheme.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _currentPage(),
      ),
      floatingActionButton: _navIndex == 0 && widget.isAdmin
          ? Container(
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
              child: FloatingActionButton.extended(
                onPressed: _openAdd,
                backgroundColor: Colors.transparent,
                elevation: 0,
                label: const Text('Ajouter',
                    style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                icon: const Icon(Icons.add_rounded, color: Colors.white),
              ),
            )
          : null,
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final t = AppTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: t.navBg,
        border: Border(top: BorderSide(color: t.navBorder, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(t.isDark ? 0.3 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_outlined, Icons.home_rounded, 'Accueil'),
              _navItem(1, Icons.favorite_outline_rounded, Icons.favorite_rounded, 'Favoris'),
              _navItem(2, Icons.info_outline_rounded, Icons.info_rounded, 'À Propos'),
              _navItem(3, Icons.settings_outlined, Icons.settings_rounded, 'Réglages'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final t = AppTheme.of(context);
    final isSelected = _navIndex == index;
    final colors = [
      t.accentGradient,
      t.pinkGradient,
      [const Color(0xFF00CEC9), const Color(0xFF55EFC4)],
      [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)],
    ];

    return GestureDetector(
      onTap: () => setState(() => _navIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 12, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(colors: [
                  colors[index][0].withOpacity(0.2),
                  colors[index][1].withOpacity(0.1),
                ])
              : null,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? activeIcon : icon,
                size: isSelected ? 26 : 22,
                color: isSelected ? colors[index][0] : t.navInactive),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? colors[index][0] : t.navInactive)),
          ],
        ),
      ),
    );
  }

  // ────────── HOME PAGE ──────────
  Widget _homePage() {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                colors: [t.textPrimary, t.accentGradient[1]],
                              ).createShader(bounds),
                              child: Text('Bibliothèque',
                                  style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: t.textPrimary)),
                            ),
                            const SizedBox(height: 2),
                            Text('${books.length} livres disponibles',
                                style: TextStyle(fontSize: 14, color: t.textSecondary)),
                          ],
                        ),
                      ),
                      // Role chip
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: widget.isAdmin
                                ? [const Color(0xFF6C5CE7), const Color(0xFFA29BFE)]
                                : [const Color(0xFF00CEC9), const Color(0xFF55EFC4)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: (widget.isAdmin
                                      ? const Color(0xFF6C5CE7)
                                      : const Color(0xFF00CEC9))
                                  .withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                                widget.isAdmin
                                    ? Icons.admin_panel_settings_rounded
                                    : Icons.person_rounded,
                                color: Colors.white,
                                size: 16),
                            const SizedBox(width: 6),
                            Text(widget.isAdmin ? 'Admin' : 'Client',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Logout
                      Container(
                        decoration: BoxDecoration(
                          color: t.cardSurface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.glassBorder),
                        ),
                        child: IconButton(
                          tooltip: 'Se déconnecter',
                          onPressed: () {
                            Navigator.of(context, rootNavigator: true)
                                .pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (loginCtx) =>
                                      LoginScreen(onLogin: (isAdmin) {
                                        Navigator.of(loginCtx, rootNavigator: true)
                                            .pushAndRemoveUntil(
                                          MaterialPageRoute(
                                              builder: (_) => HomeScreen(
                                                  onThemeChanged: widget.onThemeChanged,
                                                  isAdmin: isAdmin)),
                                          (r) => false,
                                        );
                                      })),
                              (r) => false,
                            );
                          },
                          icon: Icon(Icons.logout_rounded, size: 20, color: t.iconPrimary),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Search bar ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: t.blurSigma, sigmaY: t.blurSigma),
                      child: Container(
                        decoration: BoxDecoration(
                          color: t.glassColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: t.glassBorder),
                        ),
                        child: TextField(
                          style: TextStyle(color: t.textPrimary, fontSize: 15),
                          decoration: InputDecoration(
                            prefixIcon: ShaderMask(
                              shaderCallback: (bounds) => LinearGradient(
                                      colors: t.accentGradient)
                                  .createShader(bounds),
                              child: Icon(Icons.search_rounded, color: t.textPrimary),
                            ),
                            hintText: 'Rechercher titre ou auteur...',
                            hintStyle: TextStyle(color: t.textMuted),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 16),
                          ),
                          onChanged: (v) {
                            search = v;
                            _filter();
                          },
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Category chips ──
                SizedBox(
                  height: 44,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (_, i) {
                      final c = categories[i];
                      final selected = selectedCategory == c;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () {
                            selectedCategory = c;
                            _filter();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: selected
                                  ? LinearGradient(colors: t.accentGradient)
                                  : null,
                              color: selected ? null : t.chipBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color:
                                      selected ? Colors.transparent : t.chipBorder),
                              boxShadow: selected
                                  ? [
                                      BoxShadow(
                                          color: t.accentGradient[0].withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3))
                                    ]
                                  : [],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                    _categoryIcons[c] ?? Icons.category_rounded,
                                    size: 16,
                                    color: selected
                                        ? Colors.white
                                        : t.textSecondary),
                                const SizedBox(width: 6),
                                Text(c,
                                    style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: selected
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                        color: selected
                                            ? Colors.white
                                            : t.textSecondary)),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                // ── View toggle ──
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${displayed.length} résultat${displayed.length > 1 ? 's' : ''}',
                        style: TextStyle(fontSize: 13, color: t.textSecondary, fontWeight: FontWeight.w500),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: t.chipBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: t.chipBorder),
                        ),
                        child: Row(children: [
                          _viewToggle(Icons.grid_view_rounded, grid, () {
                            setState(() => grid = true);
                          }),
                          _viewToggle(Icons.view_list_rounded, !grid, () {
                            setState(() => grid = false);
                          }),
                        ]),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // ── Book list / grid ──
                Expanded(
                  child: displayed.isEmpty
                      ? Center(
                          child: Column(mainAxisSize: MainAxisSize.min, children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                  color: t.cardSurface, shape: BoxShape.circle),
                              child: Icon(Icons.menu_book_rounded,
                                  size: 48, color: t.textMuted),
                            ),
                            const SizedBox(height: 16),
                            Text('Aucun livre trouvé',
                                style: TextStyle(fontSize: 16, color: t.textSecondary)),
                          ]),
                        )
                      : FadeTransition(
                          opacity: _fadeAnim,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: grid
                                ? GridView.count(
                                    crossAxisCount: 2,
                                    childAspectRatio: 0.62,
                                    mainAxisSpacing: 14,
                                    crossAxisSpacing: 14,
                                    children: displayed.map((b) => _bookCard(b)).toList())
                                : ListView.separated(
                                    itemCount: displayed.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                                    itemBuilder: (_, i) => _bookListTile(displayed[i])),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _viewToggle(IconData icon, bool active, VoidCallback onTap) {
    final t = AppTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          gradient: active ? LinearGradient(colors: t.accentGradient) : null,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20,
            color: active ? Colors.white : t.textMuted),
      ),
    );
  }

  Widget _bookCard(Book b) {
    final t = AppTheme.of(context);
    return GestureDetector(
      onTap: () async {
        final res = await Navigator.of(context).push(MaterialPageRoute(
            builder: (_) =>
                BookDetails(book: b, onToggleFavorite: _toggleFavorite)));
        if (res is Map) {
          if (res['deleted'] == true && res['id'] != null) {
            setState(() => books.removeWhere((x) => x.id == res['id']));
            _saveBooks();
            _filter();
            return;
          }
          if (res['edited'] is Book) {
            final edited = res['edited'] as Book;
            setState(() {
              final idx = books.indexWhere((x) => x.id == edited.id);
              if (idx >= 0) books[idx] = edited;
            });
            _saveBooks();
            _filter();
            return;
          }
        }
        setState(() {});
      },
      onLongPress: widget.isAdmin
          ? () async {
              final choice = await showModalBottomSheet<String>(
                  context: context,
                  backgroundColor: t.dialogBg,
                  shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
                  builder: (_) {
                    return SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Wrap(children: [
                          ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: t.accentGradient),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.edit_rounded, color: Colors.white),
                              ),
                              title: Text('Modifier', style: TextStyle(color: t.textPrimary)),
                              onTap: () => Navigator.of(context).pop('edit')),
                          ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(colors: t.pinkGradient),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.delete_rounded, color: Colors.white),
                              ),
                              title: Text('Supprimer', style: TextStyle(color: t.textPrimary)),
                              onTap: () => Navigator.of(context).pop('delete')),
                        ]),
                      ),
                    );
                  });
              if (choice == 'edit') {
                await _openAddOrEdit(b);
              } else if (choice == 'delete') {
                final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                          backgroundColor: t.dialogBg,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          title: Text('Supprimer le livre', style: TextStyle(color: t.textPrimary)),
                          content: Text('Voulez-vous vraiment supprimer ce livre ?',
                              style: TextStyle(color: t.textSecondary)),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: Text('Annuler', style: TextStyle(color: t.textSecondary))),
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
                  setState(() => books.removeWhere((x) => x.id == b.id));
                  _saveBooks();
                  _filter();
                }
              }
            }
          : null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            decoration: BoxDecoration(
              color: t.glassColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: t.glassBorder),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Hero(
                tag: 'book_${b.id}',
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                  child: Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [t.imagePlaceholderBg, t.imagePlaceholderBg2],
                      ),
                    ),
                    child: b.imageUrl != null && b.imageUrl!.isNotEmpty
                        ? Image.network(b.imageUrl!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Center(child: Icon(Icons.menu_book_rounded, size: 40, color: t.textMuted)))
                        : Center(child: Icon(Icons.menu_book_rounded, size: 40, color: t.textMuted)),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(b.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: t.textPrimary)),
                    const SizedBox(height: 2),
                    Text(b.author,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: t.textSecondary, fontSize: 12)),
                    const Spacer(),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [
                            t.accentGradient[0].withOpacity(0.2),
                            t.accentGradient[1].withOpacity(0.2),
                          ]),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(b.category,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: t.accentGradient[1])),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => _toggleFavorite(b),
                        child: Icon(
                            b.favorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                            size: 20,
                            color: b.favorite ? const Color(0xFFFD79A8) : t.iconMuted),
                      ),
                    ]),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _bookListTile(Book b) {
    final t = AppTheme.of(context);
    return GestureDetector(
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => BookDetails(book: b, onToggleFavorite: _toggleFavorite)));
        setState(() {});
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.glassColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.glassBorder),
            ),
            child: Row(children: [
              Hero(
                tag: 'book_${b.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 50,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          colors: [t.imagePlaceholderBg, t.imagePlaceholderBg2]),
                    ),
                    child: b.imageUrl != null && b.imageUrl!.isNotEmpty
                        ? Image.network(b.imageUrl!, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(Icons.menu_book_rounded, size: 24, color: t.textMuted))
                        : Icon(Icons.menu_book_rounded, size: 24, color: t.textMuted),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(b.title,
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: t.textPrimary)),
                  const SizedBox(height: 2),
                  Text('${b.author} • ${b.year}',
                      style: TextStyle(fontSize: 13, color: t.textSecondary)),
                ]),
              ),
              GestureDetector(
                onTap: () => _toggleFavorite(b),
                child: Icon(
                    b.favorite ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                    color: b.favorite ? const Color(0xFFFD79A8) : t.iconMuted),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildParticles() {
    final t = AppTheme.of(context);
    final rng = Random(42);
    return List.generate(12, (i) {
      final size = 3.0 + rng.nextDouble() * 7;
      final left = rng.nextDouble();
      final top = rng.nextDouble();
      return Positioned(
        left: left * MediaQuery.of(context).size.width,
        top: top * MediaQuery.of(context).size.height,
        child: AnimatedBuilder(
          animation: _bgCtrl,
          builder: (context, child) {
            return Opacity(
              opacity: 0.08 + _bgCtrl.value * 0.12,
              child: Transform.translate(
                offset: Offset(
                    sin(_bgCtrl.value * pi * 2 + i) * 8,
                    cos(_bgCtrl.value * pi * 2 + i) * 8),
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
