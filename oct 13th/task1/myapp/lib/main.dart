
import 'package:flutter/material.dart';

void main() => runApp(const NeonNotes());

class NeonNotes extends StatelessWidget {
  const NeonNotes({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101018),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB69CFF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const NotesPage(),
    );
  }
}

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final searchController = TextEditingController();
  final notes = <Map<String, dynamic>>[
    {'title': 'Build something cool', 'body': 'Turn ideas into reality.', 'color': 0xFF292344},
    {'title': 'Learn Flutter', 'body': 'Widgets, layouts, animations.', 'color': 0xFF203A36},
    {'title': 'Random idea 💡', 'body': 'Your next big project starts here.', 'color': 0xFF413023},
  ];

  final colors = [
    const Color(0xFF292344),
    const Color(0xFF203A36),
    const Color(0xFF413023),
    const Color(0xFF382333),
    const Color(0xFF243448),
  ];

  String query = '';

  void addNote() {
    final title = TextEditingController();
    final body = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          20, 12, 20,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'New note',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: body,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Write something...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  if (title.text.trim().isEmpty) return;

                  setState(() {
                    notes.insert(0, {
                      'title': title.text.trim(),
                      'body': body.text.trim(),
                      'color': colors[notes.length % colors.length].value,
                    });
                  });

                  Navigator.pop(context);
                },
                child: const Text('Create note'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = notes.where((note) {
      return note['title'].toString().toLowerCase().contains(query.toLowerCase()) ||
          note['body'].toString().toLowerCase().contains(query.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.bolt, color: Color(0xFFB69CFF), size: 30),
            SizedBox(width: 8),
            Text(
              'neon notes',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Clear search',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                searchController.clear();
                query = '';
              });
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addNote,
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'YOUR SPACE.',
              style: TextStyle(
                color: Color(0xFFB69CFF),
                letterSpacing: 3,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Thoughts, captured.',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              '${notes.length} notes and counting.',
              style: TextStyle(color: Colors.grey.shade400),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: searchController,
              onChanged: (value) => setState(() => query = value),
              decoration: InputDecoration(
                hintText: 'Search your notes...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF1B1B27),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(child: Text('No notes found ✨'))
                  : ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final note = filtered[index];
                  return Card(
                    color: Color(note['color'] as int),
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.sticky_note_2_outlined,
                            color: Color(0xFFB69CFF),
                            size: 28,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  note['title'] as String,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Text(
                                  note['body'] as String,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete note',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              setState(() => notes.remove(note));
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
