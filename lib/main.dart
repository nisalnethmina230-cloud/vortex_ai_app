import 'dart:async';
import 'package:flutter/material.dart';

void main() {
  runApp(const VortexAiApp());
}

class VortexAiApp extends StatelessWidget {
  const VortexAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vortex AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B14),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF7C3AED),
          secondary: Color(0xFF38BDF8),
          surface: Color(0xFF13172A),
        ),
        useMaterial3: true,
      ),
      home: const VortexHomeScreen(),
    );
  }
}

class CreationItem {
  final String prompt;
  final String ratio;
  final String duration;
  final String style;
  final String timeAgo;

  const CreationItem({
    required this.prompt,
    required this.ratio,
    required this.duration,
    required this.style,
    required this.timeAgo,
  });
}

class VortexHomeScreen extends StatefulWidget {
  const VortexHomeScreen({super.key});

  @override
  State<VortexHomeScreen> createState() => _VortexHomeScreenState();
}

class _VortexHomeScreenState extends State<VortexHomeScreen> {
  int _navIndex = 0;
  int _modeIndex = 0; // 0: Text to Video, 1: Image to Video
  bool _isGenerating = false;
  double _progress = 0.0;
  CreationItem? _latestResult;

  final TextEditingController _promptController = TextEditingController(
    text: 'A futuristic neon city in the rain, ultra cinematic camera pan',
  );

  String _selectedRatio = '16:9';
  String _selectedDuration = '5s';
  String _selectedStyle = 'Cinematic';

  final List<String> _ratios = ['16:9', '9:16', '1:1'];
  final List<String> _durations = ['5s', '10s'];
  final List<String> _styles = ['Cinematic', 'Anime', '3D', 'Realistic'];

  final List<CreationItem> _history = [
    const CreationItem(
      prompt: 'Cyberpunk motorcycle riding across a glowing bridge at night',
      ratio: '9:16',
      duration: '5s',
      style: 'Cinematic',
      timeAgo: '2h ago',
    ),
  ];

  void _startGeneration() {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty || _isGenerating) return;

    setState(() {
      _isGenerating = true;
      _progress = 0.05;
    });

    Timer.periodic(const Duration(milliseconds: 180), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _progress += 0.08;
      });
      if (_progress >= 1.0) {
        timer.cancel();
        final item = CreationItem(
          prompt: _modeIndex == 1 ? '[Image->Video] $prompt' : prompt,
          ratio: _selectedRatio,
          duration: _selectedDuration,
          style: _selectedStyle,
          timeAgo: 'Just now',
        );
        setState(() {
          _isGenerating = false;
          _latestResult = item;
          _history.insert(0, item);
        });
      }
    });
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                ),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            const Text(
              'Vortex AI',
              style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.4),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF151B33),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt, color: Color(0xFF38BDF8), size: 16),
                SizedBox(width: 4),
                Text('120', style: TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
      body: _navIndex == 0 ? _buildGenerateTab() : _buildHistoryTab(),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0E1224),
        indicatorColor: const Color(0xFF7C3AED).withValues(alpha: 0.25),
        selectedIndex: _navIndex,
        onDestinationSelected: (idx) => setState(() => _navIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.movie_creation_outlined),
            selectedIcon: Icon(Icons.movie_creation),
            label: 'Generate',
          ),
          NavigationDestination(
            icon: Icon(Icons.collections_outlined),
            selectedIcon: Icon(Icons.collections),
            label: 'Creations',
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF13172A),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                _modeButton('Text to Video', 0),
                _modeButton('Image to Video', 1),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF13172A),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _promptController,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Describe the video you want to create...',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _modeIndex == 1 ? 'Source image: Ready (Demo)' : 'Prompt enhancer active',
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _promptController.text =
                              '${_promptController.text}, volumetric lighting, 8k, smooth motion';
                        });
                      },
                      icon: const Icon(Icons.auto_fix_high, size: 16, color: Color(0xFF38BDF8)),
                      label: const Text('Enhance', style: TextStyle(color: Color(0xFF38BDF8))),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('Aspect Ratio', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _chipRow(_ratios, _selectedRatio, (val) => setState(() => _selectedRatio = val)),
          const SizedBox(height: 16),
          const Text('Duration', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _chipRow(_durations, _selectedDuration, (val) => setState(() => _selectedDuration = val)),
          const SizedBox(height: 16),
          const Text('Style', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _chipRow(_styles, _selectedStyle, (val) => setState(() => _selectedStyle = val)),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                ),
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: _startGeneration,
                child: Text(
                  _isGenerating
                      ? 'Generating... ${(_progress * 100).clamp(0, 100).toInt()}%'
                      : 'Generate Video',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
          if (_isGenerating) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: _progress.clamp(0.0, 1.0),
              color: const Color(0xFF38BDF8),
              backgroundColor: const Color(0xFF1E293B),
            ),
          ],
          if (_latestResult != null && !_isGenerating) ...[
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF7C3AED).withValues(alpha: 0.25),
                    const Color(0xFF2563EB).withValues(alpha: 0.2),
                  ],
                ),
                border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.check_circle, color: Color(0xFF38BDF8), size: 18),
                      SizedBox(width: 8),
                      Text('Preview Ready (UI Build)', style: TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(_latestResult!.prompt, style: const TextStyle(color: Color(0xFFE2E8F0))),
                  const SizedBox(height: 6),
                  Text(
                    '${_latestResult!.ratio} • ${_latestResult!.duration} • ${_latestResult!.style}',
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _modeButton(String label, int index) {
    final active = _modeIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _modeIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            gradient: active
                ? const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFF2563EB)])
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : const Color(0xFF94A3B8),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chipRow(List<String> items, String selected, ValueChanged<String> onSelect) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = item == selected;
        return ChoiceChip(
          label: Text(item),
          selected: isSelected,
          selectedColor: const Color(0xFF7C3AED),
          backgroundColor: const Color(0xFF13172A),
          onSelected: (_) => onSelect(item),
        );
      }).toList(),
    );
  }

  Widget _buildHistoryTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _history.length,
      itemBuilder: (context, index) {
        final item = _history[index];
        return Card(
          color: const Color(0xFF13172A),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.play_circle_fill, color: Color(0xFF38BDF8), size: 36),
            title: Text(item.prompt, maxLines: 2, overflow: TextOverflow.ellipsis),
            subtitle: Text('${item.ratio} • ${item.duration} • ${item.style} • ${item.timeAgo}'),
          ),
        );
      },
    );
  }
}
