import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';

const _paper = Color(0xFFE5E4DB);
const _ink = Color(0xFF5E5E50);
const _yellow = Color(0xFFF6EC50);
const _muted = Color(0xFFB6B4A7);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const NotesApp());
}

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.color = 0xFFF6EC50,
    this.pinned = false,
    this.archived = false,
  });

  final String id;
  final String title;
  final String body;
  final String time;
  final int color;
  final bool pinned;
  final bool archived;

  Note copyWith({
    String? title,
    String? body,
    String? time,
    int? color,
    bool? pinned,
    bool? archived,
  }) => Note(
    id: id,
    title: title ?? this.title,
    body: body ?? this.body,
    time: time ?? this.time,
    color: color ?? this.color,
    pinned: pinned ?? this.pinned,
    archived: archived ?? this.archived,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'time': time,
    'color': color,
    'pinned': pinned,
    'archived': archived,
  };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    time: json['time'] as String? ?? '',
    color: json['color'] as int? ?? _yellow.toARGB32(),
    pinned: json['pinned'] as bool? ?? false,
    archived: json['archived'] as bool? ?? false,
  );
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Compare',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _paper,
      colorScheme: ColorScheme.fromSeed(seedColor: _ink),
      fontFamily: 'Inter',
    ),
    home: const SplashScreen(),
  );
}

class NotesLibrary extends StatefulWidget {
  const NotesLibrary({super.key});

  @override
  State<NotesLibrary> createState() => _NotesLibraryState();
}

class _NotesLibraryState extends State<NotesLibrary> {
  final _searchController = TextEditingController();
  List<Note> _notes = _sampleNotes;
  int _filter = 0;
  int _selectedNavIndex = 0;
  bool _searching = false;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadNotes() async {
    try {
      final saved = await const MethodChannel('notes_storage')
          .invokeMethod<String>('load');
      if (saved == null || saved.isEmpty) return;
      final decoded = jsonDecode(saved) as List<dynamic>;
      final loaded = decoded
          .map((item) => Note.fromJson(item as Map<String, dynamic>))
          .toList();
      if (mounted && loaded.isNotEmpty) setState(() => _notes = loaded);
    } catch (_) {
      // A missing or unreadable local store falls back to the sample notes.
    }
  }

  Future<void> _persist() async {
    try {
      await const MethodChannel('notes_storage').invokeMethod<void>(
        'save',
        jsonEncode(_notes.map((note) => note.toJson()).toList()),
      );
    } catch (_) {
      // Notes stay usable in memory if local storage is unavailable.
    }
  }

  List<Note> get _visibleNotes {
    final query = _searchController.text.trim().toLowerCase();
    return _notes.where((note) {
      final matchesTab = _filter == 0
          ? !note.archived
          : _filter == 1
          ? note.pinned && !note.archived
          : note.archived;
      final matchesQuery =
          query.isEmpty ||
          note.title.toLowerCase().contains(query) ||
          note.body.toLowerCase().contains(query);
      return matchesTab && matchesQuery;
    }).toList()..sort((a, b) => a.pinned == b.pinned ? 0 : (a.pinned ? -1 : 1));
  }

  Future<void> _editNote([Note? note]) async {
    final result = await Navigator.of(context)
        .push<Note>(MaterialPageRoute(builder: (_) => NoteEditor(note: note)));
    if (result == null) return;
    setState(() {
      if (result is _DeletedNote) {
        _notes.removeWhere((item) => item.id == result.id);
        return;
      }
      final index = _notes.indexWhere((item) => item.id == result.id);
      if (index < 0) {
        _notes.insert(0, result);
      } else {
        _notes[index] = result;
      }
    });
    await _persist();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) _searchController.clear();
    });
  }

  void _openMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _paper,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _SheetHandle(),
              _MenuRow(
                icon: Icons.search,
                label: 'Search notes',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _searching = true);
                },
              ),
              _MenuRow(
                icon: Icons.archive_outlined,
                label: 'Archived notes',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _filter = 2);
                },
              ),
              _MenuRow(
                icon: Icons.push_pin_outlined,
                label: 'Pinned notes',
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _filter = 1);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notes = _visibleNotes;
    final pinnedCount = _notes.where((n) => n.pinned && !n.archived).length;
    final archiveCount = _notes.where((n) => n.archived).length;
    return Scaffold(
      body: DottedPaper(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              SizedBox(
                height: 66,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _openMenu,
                      icon: const Icon(Icons.menu_rounded, size: 27),
                      color: _ink,
                      padding: const EdgeInsets.only(left: 19, right: 14),
                    ),
                    Expanded(
                      child: _searching
                          ? TextField(
                              controller: _searchController,
                              autofocus: true,
                              onChanged: (_) => setState(() {}),
                              style: const TextStyle(color: _ink, fontSize: 17),
                              decoration: const InputDecoration(
                                hintText: 'SEARCH NOTES',
                                border: InputBorder.none,
                                hintStyle: TextStyle(color: _ink, fontSize: 15),
                              ),
                            )
                          : const Text(
                              'ALL NOTES',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: _ink,
                                fontSize: 23,
                                letterSpacing: 1.3,
                              ),
                            ),
                    ),
                    IconButton(
                      onPressed: _searching ? _toggleSearch : () => _editNote(),
                      icon: Icon(
                        _searching ? Icons.close : Icons.add,
                        size: 25,
                      ),
                      color: _ink,
                      padding: const EdgeInsets.only(left: 12, right: 18),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 42,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        _FilterChip(
                          label:
                              'All  ${_notes.where((n) => !n.archived).length}',
                          selected: _filter == 0,
                          onTap: () => setState(() => _filter = 0),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Pinned  $pinnedCount',
                          selected: _filter == 1,
                          onTap: () => setState(() => _filter = 1),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Archive  $archiveCount',
                          selected: _filter == 2,
                          onTap: () => setState(() => _filter = 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: notes.isEmpty
                    ? Center(
                        child: Text(
                          _searchController.text.isNotEmpty
                              ? 'No matching notes'
                              : 'Nothing here yet',
                          style: const TextStyle(color: _ink, fontSize: 15),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                        children: [
                          if (_filter == 0 && _searchController.text.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 12),
                              child: Text(
                                'Today · March 19',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          for (final note in notes)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: _NoteCard(
                                note: note,
                                onTap: () => _editNote(note),
                              ),
                            ),
                        ],
                      ),
              ),
              SafeArea(
                bottom: true,
                top: false,
                child: _BottomBar(
                  selectedIndex: _selectedNavIndex,
                  onTap: (index) {
                    setState(() => _selectedNavIndex = index);
                    if (index != 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ['', 'Compare', 'Offers', 'Orders', 'You'][index],
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NoteEditor extends StatefulWidget {
  const NoteEditor({super.key, this.note});
  final Note? note;

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late bool _pinned;
  late bool _archived;
  late int _color;

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _title = TextEditingController(text: note?.title ?? '');
    _body = TextEditingController(text: note?.body ?? '');
    _pinned = note?.pinned ?? false;
    _archived = note?.archived ?? false;
    _color = note?.color ?? _yellow.toARGB32();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty && body.isEmpty) {
      Navigator.pop(context);
      return;
    }
    final old = widget.note;
    Navigator.pop(
      context,
      Note(
        id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        title: title.isEmpty ? 'Untitled note' : title,
        body: body,
        time: 'Now',
        color: _color,
        pinned: _pinned,
        archived: _archived,
      ),
    );
  }

  Future<void> _delete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _paper,
        title: const Text('Delete this note?'),
        content: const Text('This note will be removed from your library.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true && mounted) {
      Navigator.pop(context, _DeletedNote(widget.note!.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DottedPaper(
        child: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 58,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _save,
                      icon: const Icon(Icons.arrow_back),
                      color: _ink,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => setState(() => _pinned = !_pinned),
                      icon: Icon(
                        _pinned ? Icons.push_pin : Icons.push_pin_outlined,
                      ),
                      color: _ink,
                    ),
                    IconButton(
                      onPressed: () => setState(() => _archived = !_archived),
                      icon: Icon(
                        _archived
                            ? Icons.unarchive_outlined
                            : Icons.archive_outlined,
                      ),
                      color: _ink,
                    ),
                    if (widget.note != null)
                      IconButton(
                        onPressed: _delete,
                        icon: const Icon(Icons.delete_outline),
                        color: _ink,
                      ),
                    IconButton(
                      onPressed: _save,
                      icon: const Icon(Icons.check),
                      color: _ink,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                  children: [
                    TextField(
                      controller: _title,
                      autofocus: widget.note == null,
                      maxLines: null,
                      style: const TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: _ink,
                        height: 1.3,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Title',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: _muted),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 18),
                      child: Text(
                        widget.note?.time ?? 'Today · March 19',
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ),
                    TextField(
                      controller: _body,
                      maxLines: null,
                      minLines: 14,
                      style: const TextStyle(
                        fontSize: 16,
                        color: _ink,
                        height: 1.7,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Start writing…',
                        border: InputBorder.none,
                        hintStyle: TextStyle(color: _muted),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: Row(
                    children: [
                      const Text(
                        'NOTE COLOR',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: .8,
                        ),
                      ),
                      const SizedBox(width: 14),
                      for (final color in const [
                        0xFFF6EC50,
                        0xFFE56A50,
                        0xFFC8C6B7,
                        0xFFB8C99B,
                      ])
                        GestureDetector(
                          onTap: () => setState(() => _color = color),
                          child: Container(
                            width: 23,
                            height: 23,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: Color(color),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _color == color
                                    ? _ink
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                      const Spacer(),
                      Text(
                        '${_body.text.length} chars',
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeletedNote extends Note {
  _DeletedNote(String id) : super(id: id, title: '', body: '', time: '');
}

class DottedPaper extends StatelessWidget {
  const DottedPaper({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DotPainter(),
    child: SizedBox.expand(child: child),
  );
}

class _DotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(_paper, BlendMode.src);
    final paint = Paint()..color = const Color(0xFFC9C8BE);
    for (double y = 3; y < size.height; y += 7) {
      for (double x = 3; x < size.width; x += 7) {
        canvas.drawCircle(Offset(x, y), .55, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? _ink : Colors.transparent,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _ink, width: .8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? _paper : _ink,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ),
  );
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.note, required this.onTap});
  final Note note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: _ink,
    borderRadius: BorderRadius.circular(21),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(21),
      child: SizedBox(
        height: 88,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 15, 18, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: Color(note.color),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _paper,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (note.pinned)
                    const Padding(
                      padding: EdgeInsets.only(right: 7),
                      child: Icon(Icons.push_pin, color: _yellow, size: 13),
                    ),
                  Text(
                    note.time,
                    style: const TextStyle(color: _muted, fontSize: 9),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                note.body.isEmpty ? 'No additional details' : note.body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: _paper,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onTap, required this.selectedIndex});
  final ValueChanged<int> onTap;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) => Container(
    height: 54,
    margin: const EdgeInsets.fromLTRB(5, 0, 5, 12),
    decoration: BoxDecoration(
      color: const Color(0xFFFAFAF1),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0xFFD4D5C9), width: .8),
    ),
    child: Row(
      children: [
        _NavItem(
          icon: Icons.home_outlined,
          selected: selectedIndex == 0,
          onTap: () => onTap(0),
        ),
        _NavItem(
          icon: Icons.swap_vert_rounded,
          selected: selectedIndex == 1,
          onTap: () => onTap(1),
        ),
        _NavItem(
          icon: Icons.sell_outlined,
          selected: selectedIndex == 2,
          onTap: () => onTap(2),
        ),
        _NavItem(
          icon: Icons.shopping_bag_outlined,
          selected: selectedIndex == 3,
          onTap: () => onTap(3),
        ),
        _NavItem(
          icon: Icons.person_outline_rounded,
          selected: selectedIndex == 4,
          onTap: () => onTap(4),
        ),
      ],
    ),
  );
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.onTap,
    this.selected = false,
  });
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Center(
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF292D23) : Colors.transparent,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20,
            color: selected ? const Color(0xFFFAFAF1) : const Color(0xFF34372C),
          ),
        ),
      ),
    ),
  );
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();
  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 4,
    margin: const EdgeInsets.only(bottom: 12),
    decoration: BoxDecoration(
      color: _muted,
      borderRadius: BorderRadius.circular(4),
    ),
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: _ink),
    title: Text(
      label,
      style: const TextStyle(color: _ink, fontWeight: FontWeight.w600),
    ),
    onTap: onTap,
  );
}

const _sampleNotes = <Note>[
  Note(
    id: '1',
    title: 'Grocery list',
    body: 'oat milk · lemons · cat food',
    time: '09:12',
    pinned: true,
  ),
  Note(
    id: '2',
    title: 'Ideas for the studio',
    body: 'Move the desk toward the window. Find a warm lamp.',
    time: 'Yesterday',
    color: 0xFFC9C8A0,
  ),
  Note(
    id: '3',
    title: 'Van Gogh exhibit',
    body: 'Saturday, 14:30 — meet Mia by the east entrance.',
    time: 'Mon',
    color: 0xFFD85C45,
  ),
  Note(
    id: '4',
    title: 'Books to borrow',
    body: 'The Creative Act / Ways of Seeing / On Photography',
    time: 'Mar 14',
    color: 0xFFAAA99D,
  ),
  Note(
    id: '5',
    title: 'Weekend plans',
    body: 'Farmers market, then walk by the river.',
    time: 'Mar 12',
    color: 0xFFC9C8A0,
  ),
  Note(
    id: '6',
    title: 'Project notes',
    body: 'Keep the first version small and focused.',
    time: 'Mar 10',
    pinned: true,
  ),
  Note(
    id: '7',
    title: 'Dinner recipe',
    body: 'Roasted tomatoes, chickpeas, herbs.',
    time: 'Mar 08',
    color: 0xFFD85C45,
  ),
  Note(
    id: '8',
    title: 'Things to remember',
    body: 'Pick up the parcel on the way home.',
    time: 'Mar 06',
    color: 0xFFAAA99D,
  ),
  Note(
    id: '9',
    title: 'Reading list',
    body: 'The Art of Noticing · Small Things Like These',
    time: 'Mar 04',
    color: 0xFFC9C8A0,
  ),
  Note(
    id: '10',
    title: 'Gift ideas',
    body: 'A ceramic mug in a warm green glaze.',
    time: 'Mar 02',
    pinned: true,
  ),
  Note(
    id: '11',
    title: 'Morning routine',
    body: 'Coffee, a few pages, then a short walk.',
    time: 'Feb 27',
    color: 0xFFAAA99D,
  ),
  Note(
    id: '12',
    title: 'Travel checklist',
    body: 'Charger · notebook · headphones · camera',
    time: 'Feb 22',
    color: 0xFFD85C45,
  ),
];
