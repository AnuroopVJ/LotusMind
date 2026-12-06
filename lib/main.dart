import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'reflections.dart';
import 'mermaid_view.dart';
import 'flashcards.dart';
import 'timer_audio.dart';
import 'safety_banner.dart';
import 'pattern_ledger.dart';
import 'wellbeing_hub.dart';
import 'privacy_center.dart';
import 'app_blocker.dart';
import 'global_calendar.dart';
import 'quiz_page.dart';

const kNvidiaApiKey = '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';
const kNvidiaUrl = 'https://integrate.api.nvidia.com/v1/chat/completions';
const kModel = 'minimaxai/minimax-m3.1-flash';

const kSystemPrompt = '''You are Lotusmind, a token-efficient AI study assistant for students.
Be concise, accurate, and direct.
- When helpful for explaining concepts, cycles, or relationships, include small ASCII diagrams or Mermaid.js flowchart/graph blocks (```mermaid ... ```) or Chart.js graphs (```chart ... ```).
- If the user asks for a quiz, output a JSON block formatted exactly like this:
```json-quiz
{
  "title": "Quiz Title",
  "questions": [
    {
      "question": "Question text here?",
      "options": ["Option A", "Option B", "Option C", "Option D"],
      "answerIndex": 0
    }
  ]
}
```
- Keep answers brief and token-efficient.
- Analyze uploaded PDF text or images accurately when provided.''';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChatApp());
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lotusmind',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          ChatPage(),
          FlashcardsPage(),
          TimerAudioPage(),
          ReflectionsPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Study',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            selectedIcon: Icon(Icons.style),
            label: 'Flashcards',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: 'Timer & Audio',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note),
            label: 'Reflect',
          ),
        ],
      ),
    );
  }
}

class _Msg {
  _Msg(this.role, this.content, {this.isCrisis = false}) : model = null;
  final String role;
  String content;
  final bool isCrisis;
  String? model;
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _client = http.Client();
  final _input = TextEditingController();
  final _custom = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <_Msg>[];

  double _temperature = 0.3;
  bool _stream = true;
  bool _sending = false;

  // File attachment state
  Uint8List? _attachedBytes;
  String? _attachedFileName;
  String? _attachedFileType;

  @override
  void dispose() {
    _client.close();
    _input.dispose();
    _custom.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg', 'txt'],
        withData: true,
      );

      if (result != null && result.files.single.bytes != null) {
        final file = result.files.single;
        setState(() {
          _attachedBytes = file.bytes;
          _attachedFileName = file.name;
          _attachedFileType = file.extension?.toLowerCase();
        });
        _snack('Attached: ${file.name}');
      }
    } catch (e) {
      _snack('Could not attach file: $e');
    }
  }

  void _clearAttachment() {
    setState(() {
      _attachedBytes = null;
      _attachedFileName = null;
      _attachedFileType = null;
    });
  }

  Future<void> _send([String? promptOverride]) async {
    final text = promptOverride ?? _input.text.trim();
    if ((text.isEmpty && _attachedBytes == null) || _sending) return;

    if (kNvidiaApiKey == 'YOUR_NVIDIA_API_KEY') {
      _snack('Please set your NVIDIA API Key in lib/main.dart');
      return;
    }

    String fullPrompt = text;

    if (_attachedBytes != null && _attachedFileName != null) {
      if (_attachedFileType == 'pdf') {
        try {
          final PdfDocument doc = PdfDocument(inputBytes: _attachedBytes!);
          final String pdfText = PdfTextExtractor(doc).extractText();
          doc.dispose();
          fullPrompt = '[Attached PDF Document: $_attachedFileName]\n--- Document Content ---\n$pdfText\n-----------------------\n\nUser Question: $text';
        } catch (e) {
          _snack('Could not parse PDF: $e');
          return;
        }
      } else if (['png', 'jpg', 'jpeg'].contains(_attachedFileType)) {
        fullPrompt = '[Attached Image File: $_attachedFileName]\nUser Question: $text';
      } else if (_attachedFileType == 'txt') {
        final fileText = utf8.decode(_attachedBytes!);
        fullPrompt = '[Attached Text File: $_attachedFileName]\n--- Content ---\n$fileText\n-----------------\n\nUser Question: $text';
      }
    }

    setState(() {
      _messages.add(_Msg('user', text.isEmpty ? 'Analyze $_attachedFileName' : text));
      if (promptOverride == null) _input.clear();
      _clearAttachment();
      _sending = true;
    });
    _scrollToEnd();

    final history = _messages.where((m) => !m.isCrisis && m.content.isNotEmpty).toList();
    final recent = history.length > 4 ? history.sublist(history.length - 4) : history;
    if (recent.isNotEmpty) {
      recent.last.content = fullPrompt;
    }

    String systemContent = kSystemPrompt;
    final custom = _custom.text.trim();
    if (custom.isNotEmpty) {
      systemContent += '\nUser Instructions: $custom';
    }

    final body = jsonEncode({
      'model': kModel,
      'messages': [
        {'role': 'system', 'content': systemContent},
        for (final m in recent) {'role': m.role, 'content': m.content},
      ],
      'temperature': _temperature,
      'max_tokens': 500,
      'stream': _stream,
    });

    final reply = _Msg('assistant', '');
    try {
      final req = http.Request('POST', Uri.parse(kNvidiaUrl))
        ..headers.addAll({
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $kNvidiaApiKey',
          'Accept': _stream ? 'text/event-stream' : 'application/json',
        })
        ..body = body;

      final res = await _client.send(req).timeout(const Duration(seconds: 45));

      if (res.statusCode != 200) {
        final err = await res.stream.bytesToString();
        throw Exception('NVIDIA Error (${res.statusCode}): $err');
      }

      reply.model = kModel;

      if (_stream) {
        setState(() => _messages.add(reply));
        await for (final line
            in res.stream
                .transform(utf8.decoder)
                .transform(const LineSplitter())) {
          if (!line.startsWith('data:')) continue;
          final data = line.substring(5).trim();
          if (data == '[DONE]') break;
          try {
            final delta = jsonDecode(data)['choices'][0]['delta']['content'];
            if (delta is String && delta.isNotEmpty) {
              setState(() => reply.content += delta);
              _scrollToEnd();
            }
          } catch (_) {
            // ignore
          }
        }
        if (reply.content.isEmpty) {
          setState(() => _messages.remove(reply));
          throw Exception('Empty reply. Try again.');
        }
      } else {
        final data = jsonDecode(await res.stream.bytesToString());
        reply.content = data['choices'][0]['message']['content'] as String;
        setState(() => _messages.add(reply));
      }
    } catch (e) {
      _snack(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _sending = false);
      _scrollToEnd();
    }
  }

  void _newChat() => setState(() {
    _messages.clear();
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lastUserMsg = _messages.where((m) => m.role == 'user').isNotEmpty ? _messages.where((m) => m.role == 'user').last.content : '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lotusmind Study Assistant'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Global Calendar',
            icon: const Icon(Icons.calendar_month_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GlobalCalendarPage())),
          ),
          IconButton(
            tooltip: 'App Blocker',
            icon: const Icon(Icons.block_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AppBlockerPage())),
          ),
          IconButton(
            tooltip: 'Pattern Ledger',
            icon: const Icon(Icons.insights_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PatternLedgerPage())),
          ),
          IconButton(
            tooltip: 'Support Hub',
            icon: const Icon(Icons.favorite_outline),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WellbeingHubPage())),
          ),
          IconButton(
            tooltip: 'Privacy Center',
            icon: const Icon(Icons.security_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyCenterPage())),
          ),
          IconButton(
            tooltip: 'New chat',
            icon: const Icon(Icons.add_comment_outlined),
            onPressed: _sending ? null : _newChat,
          ),
        ],
      ),
      body: Column(
        children: [
          SafetyBannerWidget(text: lastUserMsg),
          _buildSettings(),
          const Divider(height: 1),
          _buildQuickChips(),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome, size: 48, color: scheme.primary),
                          const SizedBox(height: 16),
                          Text(
                            'How can I help you study today?',
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ask questions, upload PDFs/images, or request Mermaid diagrams & quizzes.',
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) => _bubble(_messages[i], scheme),
                  ),
          ),
          if (_sending) const LinearProgressIndicator(minHeight: 2),
          _buildInput(),
        ],
      ),
    );
  }

  Widget _buildSettings() {
    return ExpansionTile(
      title: const Text('Assistant Preferences'),
      leading: const Icon(Icons.tune),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        TextField(
          controller: _custom,
          maxLength: 300,
          minLines: 1,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Custom instructions',
            hintText: 'e.g. Use bullet points and simple terms',
            border: OutlineInputBorder(),
          ),
        ),
        Row(
          children: [
            const Text('Creativity'),
            Expanded(
              child: Slider(
                value: _temperature,
                divisions: 10,
                label: _temperature.toStringAsFixed(1),
                onChanged: (v) => setState(() => _temperature = v),
              ),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Stream responses'),
          value: _stream,
          onChanged: (v) => setState(() => _stream = v),
        ),
      ],
    );
  }

  Widget _buildQuickChips() {
    const suggestions = [
      'Summarize uploaded document',
      'Draw a Mermaid flowchart',
      'Explain like I am 5',
      'Create a quick quiz',
    ];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => ActionChip(
          label: Text(suggestions[i]),
          onPressed: _sending ? null : () => _send(suggestions[i]),
        ),
      ),
    );
  }

  Widget _buildMessageContent(String content, ColorScheme scheme) {
    final codeBlockRegex = RegExp(r'```(?:json-quiz|json|mermaid)?\s*([\s\S]*?)```');
    final matches = codeBlockRegex.allMatches(content);

    if (matches.isEmpty) {
      return MarkdownBody(
        data: content,
        selectable: true,
        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
      );
    }

    final widgets = <Widget>[];
    String cleanContent = content;

    for (final match in matches) {
      final codeContent = match.group(1)?.trim() ?? '';
      
      try {
        final map = jsonDecode(codeContent) as Map<String, dynamic>;
        if (map.containsKey('questions') && map['questions'] is List) {
          cleanContent = cleanContent.replaceAll(match.group(0) ?? '', '');
          final title = map['title'] as String? ?? 'Study Quiz';
          final questions = (map['questions'] as List).map((q) => QuizQuestion.fromJson(q)).toList();
          widgets.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: FilledButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => QuizTestPage(title: title, questions: questions)),
                  );
                },
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('Take Interactive Quiz 📝'),
              ),
            ),
          );
          continue;
        }
      } catch (_) {}

      final fullBlock = match.group(0) ?? '';
      if (fullBlock.startsWith('```mermaid')) {
        cleanContent = cleanContent.replaceAll(fullBlock, '');
        widgets.add(MermaidDiagramWidget(mermaidCode: codeContent));
      }
    }

    if (cleanContent.trim().isNotEmpty) {
      widgets.insert(
        0,
        MarkdownBody(
          data: cleanContent,
          selectable: true,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
        ),
      );
    }

    if (widgets.isEmpty) {
      return MarkdownBody(
        data: content,
        selectable: true,
        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: widgets,
    );
  }

  Widget _bubble(_Msg m, ColorScheme scheme) {
    final isUser = m.role == 'user';
    final color = m.isCrisis
        ? scheme.errorContainer
        : isUser
        ? scheme.primaryContainer
        : scheme.surfaceContainerHighest;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMessageContent(m.content, scheme),
            if (!isUser && !m.isCrisis && m.model != null) ...[
              const SizedBox(height: 8),
              Text(
                'minimax · ${m.model}',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInput() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_attachedFileName != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.attach_file, size: 16),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        _attachedFileName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: _clearAttachment,
                      child: const Icon(Icons.close, size: 16),
                    ),
                  ],
                ),
              ),
            Row(
              children: [
                IconButton(
                  onPressed: _sending ? null : _pickFile,
                  icon: const Icon(Icons.attach_file),
                  tooltip: 'Upload PDF or Image',
                ),
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    onSubmitted: (_) => _send(),
                    decoration: const InputDecoration(
                      hintText: 'Ask a question or upload a document...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _sending ? null : _send,
                  icon: const Icon(Icons.send),
                  tooltip: 'Send',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
