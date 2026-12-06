import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

class TimerAudioPage extends StatefulWidget {
  const TimerAudioPage({super.key});

  @override
  State<TimerAudioPage> createState() => _TimerAudioPageState();
}

class _TimerAudioPageState extends State<TimerAudioPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timer, Progress & Record Player'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.timer_outlined), text: 'Timer / Stop'),
            Tab(icon: Icon(Icons.calendar_month_outlined), text: 'Progress'),
            Tab(icon: Icon(Icons.album_outlined), text: 'Record Player'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          StudyTimerStopwatchTab(),
          StudyProgressTab(),
          RecordPlayerTab(),
        ],
      ),
    );
  }
}

class StudyTimerStopwatchTab extends StatefulWidget {
  const StudyTimerStopwatchTab({super.key});

  @override
  State<StudyTimerStopwatchTab> createState() => _StudyTimerStopwatchTabState();
}

class _StudyTimerStopwatchTabState extends State<StudyTimerStopwatchTab> {
  bool _isStopwatchMode = false;

  // Timer state
  int _secondsRemaining = 25 * 60;
  Timer? _timer;
  bool _isRunning = false;
  int _selectedMinutes = 25;

  // Stopwatch state
  int _stopwatchSeconds = 0;
  Timer? _stopwatchTimer;
  bool _stopwatchRunning = false;

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatchTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    if (_isRunning) return;
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _stopTimer();
        _logSession(_selectedMinutes);
        _showFinishedDialog('Study Session Complete! Great job.');
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _stopTimer();
    setState(() => _secondsRemaining = _selectedMinutes * 60);
  }

  void _setMinutes(int mins) {
    _stopTimer();
    setState(() {
      _selectedMinutes = mins;
      _secondsRemaining = mins * 60;
    });
  }

  Future<void> _logSession(int minutes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final raw = prefs.getString('study_progress') ?? '{}';
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final current = (map[today] as num?)?.toInt() ?? 0;
      map[today] = current + minutes;
      await prefs.setString('study_progress', jsonEncode(map));
    } catch (_) {}
  }

  void _showFinishedDialog(String msg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Time\'s Up! 🎉'),
        content: Text(msg),
        actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  void _startStopwatch() {
    if (_stopwatchRunning) return;
    setState(() => _stopwatchRunning = true);
    _stopwatchTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _stopwatchSeconds++);
    });
  }

  void _stopStopwatch() {
    _stopwatchTimer?.cancel();
    setState(() => _stopwatchRunning = false);
  }

  void _resetStopwatch() {
    _stopStopwatch();
    setState(() => _stopwatchSeconds = 0);
  }

  String _formatTime(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment<bool>(value: false, label: Text('Timer')),
            ButtonSegment<bool>(value: true, label: Text('Stopwatch')),
          ],
          selected: {_isStopwatchMode},
          onSelectionChanged: (s) => setState(() => _isStopwatchMode = s.first),
        ),
        const SizedBox(height: 32),
        if (!_isStopwatchMode) ...[
          const Text('Pomodoro Timer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChoiceChip(label: const Text('25m'), selected: _selectedMinutes == 25, onSelected: (_) => _setMinutes(25)),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('45m'), selected: _selectedMinutes == 45, onSelected: (_) => _setMinutes(45)),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('60m'), selected: _selectedMinutes == 60, onSelected: (_) => _setMinutes(60)),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.primary, width: 6),
                color: scheme.primaryContainer.withOpacity(0.3),
              ),
              alignment: Alignment.center,
              child: Text(
                _formatTime(_secondsRemaining),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _isRunning ? _stopTimer : _startTimer,
                icon: Icon(_isRunning ? Icons.pause : Icons.play_arrow),
                label: Text(_isRunning ? 'Pause' : 'Start'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
        ] else ...[
          const Text('Stopwatch', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 32),
          Center(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.secondary, width: 6),
                color: scheme.secondaryContainer.withOpacity(0.3),
              ),
              alignment: Alignment.center,
              child: Text(
                _formatTime(_stopwatchSeconds),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FilledButton.icon(
                onPressed: _stopwatchRunning ? _stopStopwatch : _startStopwatch,
                icon: Icon(_stopwatchRunning ? Icons.pause : Icons.play_arrow),
                label: Text(_stopwatchRunning ? 'Stop' : 'Start'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _resetStopwatch,
                icon: const Icon(Icons.refresh),
                label: const Text('Reset'),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class StudyProgressTab extends StatefulWidget {
  const StudyProgressTab({super.key});

  @override
  State<StudyProgressTab> createState() => _StudyProgressTabState();
}

class _StudyProgressTabState extends State<StudyProgressTab> {
  Map<String, int> _progress = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('study_progress') ?? '{}';
      final map = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _progress = map.map((k, v) => MapEntry(k, (v as num).toInt()));
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sortedKeys = _progress.keys.toList()..sort((a, b) => b.compareTo(a));

    int totalMins = 0;
    for (final m in _progress.values) {
      totalMins += m;
    }

    return _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                color: scheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Global Study Progress', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text('Total Time Tracked: $totalMins minutes'),
                      const SizedBox(height: 4),
                      Text('Days Studied: ${_progress.length}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Daily Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              sortedKeys.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('No study sessions logged yet. Use the Timer tab to study!', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
                    )
                  : Column(
                      children: [
                        for (final date in sortedKeys)
                          Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: Icon(Icons.check_circle, color: scheme.primary),
                              title: Text(date, style: const TextStyle(fontWeight: FontWeight.bold)),
                              trailing: Text('${_progress[date]} mins', style: TextStyle(fontWeight: FontWeight.bold, color: scheme.primary)),
                            ),
                          ),
                      ],
                    ),
            ],
          );
  }
}

class RecordPlayerTab extends StatefulWidget {
  const RecordPlayerTab({super.key});

  @override
  State<RecordPlayerTab> createState() => _RecordPlayerTabState();
}

class _RecordPlayerTabState extends State<RecordPlayerTab> with SingleTickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _activeTrack;
  bool _isPlaying = false;
  late AnimationController _animController;

  final List<Map<String, String>> _playlist = [
    {'title': '1. Nature Rain', 'url': 'https://cdn.pixabay.com/download/audio/2021/08/09/audio_2164c9103c.mp3?filename=nature-copyright-free-rain-sounds-331497.mp3'},
    {'title': '2. City Street & Windy', 'url': 'https://cdn.pixabay.com/download/audio/2022/05/16/audio_db32c81577.mp3?filename=city-street-windy-airplane-cars-field-recording-mastered-200620-0012-01-23894.mp3'},
    {'title': '3. Nature Windy Day', 'url': 'https://cdn.pixabay.com/download/audio/2022/05/16/audio_db32c81577.mp3?filename=nature-windy-day-23531.mp3'},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(seconds: 4));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _playTrack(Map<String, String> track) async {
    try {
      if (_activeTrack == track['title'] && _isPlaying) {
        await _audioPlayer.pause();
        _animController.stop();
        setState(() => _isPlaying = false);
      } else {
        await _audioPlayer.stop();
        await _audioPlayer.setSourceUrl(track['url']!);
        await _audioPlayer.setReleaseMode(ReleaseMode.loop);
        await _audioPlayer.resume();
        _animController.repeat();
        setState(() {
          _activeTrack = track['title'];
          _isPlaying = true;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Audio error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2B0A0E),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'My Playlist',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, fontFamily: 'serif', color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          const Text(
            'at Study Session',
            style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B1E26),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('• • •', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          Icon(Icons.favorite, color: Colors.pinkAccent, size: 18),
                        ],
                      ),
                      const SizedBox(height: 12),
                      for (int i = 0; i < _playlist.length; i++) ...[
                        InkWell(
                          onTap: () => _playTrack(_playlist[i]),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${i + 1}. ${_playlist[i]['title']}',
                                  style: TextStyle(
                                    fontWeight: _activeTrack == _playlist[i]['title'] ? FontWeight.bold : FontWeight.normal,
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 4,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    RotationTransition(
                      turns: _animController,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black,
                          border: Border.all(color: Colors.grey.shade800, width: 8),
                          boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 8)],
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF8B1E26),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _isPlaying ? 'Now Playing:\n$_activeTrack' : 'Record paused',
                      style: const TextStyle(color: Colors.white70, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
