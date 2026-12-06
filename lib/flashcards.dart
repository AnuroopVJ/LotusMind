import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Flashcard {
  Flashcard({required this.id, required this.question, required this.answer});
  final String id;
  final String question;
  final String answer;

  Map<String, dynamic> toJson() => {'id': id, 'question': question, 'answer': answer};
  factory Flashcard.fromJson(Map<String, dynamic> json) => Flashcard(
        id: json['id'] as String,
        question: json['question'] as String,
        answer: json['answer'] as String,
      );
}

class FlashcardGroup {
  FlashcardGroup({required this.id, required this.title, required this.cards});
  final String id;
  final String title;
  final List<Flashcard> cards;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'cards': cards.map((c) => c.toJson()).toList(),
      };

  factory FlashcardGroup.fromJson(Map<String, dynamic> json) => FlashcardGroup(
        id: json['id'] as String,
        title: json['title'] as String,
        cards: (json['cards'] as List? ?? []).map((c) => Flashcard.fromJson(c)).toList(),
      );
}

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key});

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  List<FlashcardGroup> _groups = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGroups();
  }

  Future<void> _loadGroups() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('flashcard_groups');
      if (raw != null) {
        final list = jsonDecode(raw) as List;
        _groups = list.map((g) => FlashcardGroup.fromJson(g)).toList();
      }
    } catch (_) {
      // ignore
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _saveGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _groups.map((g) => g.toJson()).toList();
    await prefs.setString('flashcard_groups', jsonEncode(list));
  }

  void _addGroup() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Flashcard Group'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Group Title (e.g. Physics Formulas)'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Create')),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      setState(() {
        _groups.add(FlashcardGroup(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: name,
          cards: [],
        ));
      });
      await _saveGroups();
    }
  }

  void _deleteGroup(String id) async {
    setState(() => _groups.removeWhere((g) => g.id == id));
    await _saveGroups();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Flashcards'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _groups.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.style_outlined, size: 48, color: scheme.primary),
                        const SizedBox(height: 16),
                        const Text('No flashcard groups yet.', style: TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        const Text('Create a group to start studying terms and formulas.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _groups.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final group = _groups[i];
                    return Card(
                      child: ListTile(
                        leading: Icon(Icons.folder_outlined, color: scheme.primary),
                        title: Text(group.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${group.cards.length} cards'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.play_arrow_rounded),
                              tooltip: 'Study Group',
                              onPressed: group.cards.isEmpty
                                  ? null
                                  : () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => StudyFlashcardsPage(group: group),
                                        ),
                                      ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _deleteGroup(group.id),
                            ),
                          ],
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditGroupPage(
                                group: group,
                                onUpdate: (updated) async {
                                  setState(() {
                                    _groups[i] = updated;
                                  });
                                  await _saveGroups();
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGroup,
        icon: const Icon(Icons.add),
        label: const Text('New Group'),
      ),
    );
  }
}

class EditGroupPage extends StatefulWidget {
  const EditGroupPage({super.key, required this.group, required this.onUpdate});
  final FlashcardGroup group;
  final ValueChanged<FlashcardGroup> onUpdate;

  @override
  State<EditGroupPage> createState() => _EditGroupPageState();
}

class _EditGroupPageState extends State<EditGroupPage> {
  late FlashcardGroup _group;

  @override
  void initState() {
    super.initState();
    _group = widget.group;
  }

  void _addCard() async {
    final qController = TextEditingController();
    final aController = TextEditingController();
    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Flashcard'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: qController, decoration: const InputDecoration(labelText: 'Question / Term')),
            const SizedBox(height: 12),
            TextField(controller: aController, decoration: const InputDecoration(labelText: 'Answer / Definition')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Add')),
        ],
      ),
    );

    if (added == true && qController.text.trim().isNotEmpty && aController.text.trim().isNotEmpty) {
      final newCard = Flashcard(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        question: qController.text.trim(),
        answer: aController.text.trim(),
      );
      setState(() {
        _group = FlashcardGroup(
          id: _group.id,
          title: _group.title,
          cards: [..._group.cards, newCard],
        );
      });
      widget.onUpdate(_group);
    }
  }

  void _deleteCard(String cardId) {
    setState(() {
      _group = FlashcardGroup(
        id: _group.id,
        title: _group.title,
        cards: _group.cards.where((c) => c.id != cardId).toList(),
      );
    });
    widget.onUpdate(_group);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_group.title)),
      body: _group.cards.isEmpty
          ? const Center(child: Text('No flashcards in this group yet. Tap "+" to add.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _group.cards.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final card = _group.cards[i];
                return Card(
                  child: ListTile(
                    title: Text('Q: ${card.question}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('A: ${card.answer}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _deleteCard(card.id),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCard,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class StudyFlashcardsPage extends StatefulWidget {
  const StudyFlashcardsPage({super.key, required this.group});
  final FlashcardGroup group;

  @override
  State<StudyFlashcardsPage> createState() => _StudyFlashcardsPageState();
}

class _StudyFlashcardsPageState extends State<StudyFlashcardsPage> {
  int _currentIndex = 0;
  bool _showAnswer = false;

  void _next() {
    setState(() {
      _showAnswer = false;
      if (_currentIndex < widget.group.cards.length - 1) {
        _currentIndex++;
      } else {
        _currentIndex = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.group.cards[_currentIndex];
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('Studying: ${widget.group.title}')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            LinearProgressIndicator(value: (_currentIndex + 1) / widget.group.cards.length),
            const SizedBox(height: 16),
            Text('Card ${_currentIndex + 1} of ${widget.group.cards.length}', style: const TextStyle(color: Colors.grey)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() => _showAnswer = !_showAnswer),
              child: Card(
                elevation: 4,
                color: _showAnswer ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Container(
                  width: double.infinity,
                  height: 280,
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _showAnswer ? 'Answer' : 'Question',
                        style: TextStyle(fontWeight: FontWeight.bold, color: scheme.primary),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _showAnswer ? card.answer : card.question,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      const Text('(Tap card to flip)', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: _next,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Next Card'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
            ),
          ],
        ),
      ),
    );
  }
}
