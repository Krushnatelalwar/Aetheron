import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import '../core/theme/app_colors.dart';
import '../widgets/holographic_panel.dart';

class AIChatbotScreen extends StatefulWidget {
  const AIChatbotScreen({super.key});

  @override
  State<AIChatbotScreen> createState() => _AIChatbotScreenState();
}

class _AIChatbotScreenState extends State<AIChatbotScreen> {
  final TextEditingController _msgController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [
    {
      'isBot': true,
      'text': 'System Online. How can I assist with Solapur Water Governance today?',
    }
  ];
  bool _isTyping = false;

  void _sendMessage(String text) {
    if (text.isEmpty) return;
    setState(() {
      _messages.add({'isBot': false, 'text': text});
      _isTyping = true;
    });
    _msgController.clear();

    // Mock AI Response
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({
            'isBot': true,
            'text': _getMockResponse(text),
          });
        });
      }
    });
  }

  String _getMockResponse(String query) {
    final q = query.toLowerCase();
    if (q.contains('schedule') || q.contains('timing')) {
      return 'Today\'s Supply Schedule for Solapur:\n\n'
          '• Ward 12 (Central): 5:30 PM - 7:30 PM\n'
          '• Sector 4 (South): 8:00 AM - 10:00 AM (Complete)\n'
          '• Ward 8 (Near Market): 7:00 PM - 9:00 PM\n\n'
          'Please ensure flow control valves are adjusted accordingly.';
    }
    if (q.contains('points') || q.contains('rewards')) {
      return 'JalPoints are earned by reporting verified water leaks and using water responsibly.\n\n'
          '• Reported Leak: 50 Points\n'
          '• Leak Verified by Admin: +100 Points\n'
          '• Low Consumption Month: 200 Points\n\n'
          'You can redeem these for municipal tax rebates soon.';
    }
    if (q.contains('report') || q.contains('leak') || q.contains('broken')) {
      return 'To report a leak:\n1. Go to the "REPORT ISSUE" screen.\n2. Use the camera to capture evidence.\n3. Turn on GPS to tag the exact location.\n\nOur AI will prioritize critical leaks for immediate maintenance.';
    }
    if (q.contains('sensor') || q.contains('iot') || q.contains('wokwi')) {
      return 'Our IOT INFRASTRUCTURE monitor connects live to Wokwi simulation data. It tracks:\n'
          '• Real-time Pressure (PSI)\n'
          '• Reservoir Levels\n'
          '• Flow Rates\n'
          '• Rainfall through digital sensors.';
    }
    if (q.contains('solapur') || q.contains('city')) {
      return 'Solapur Smart Water AI is a futuristic governance initiative to solve the city\'s distribution issues using digital twin technology, real-time sensing, and citizen participation.';
    }
    return 'Interesting query. I\'m analyzing Solapur\'s water grid data. Did you know that Ward 12 currently shows optimal pressure at 42 PSI? If you spot anomalies, please use the Report feature.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.primary : AppColors.secondary;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('AI GOVERNANCE ASSISTANT'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final m = _messages[index];
                return _buildChatBubble(m['text'], m['isBot'], isDark);
              },
            ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Analyzing Solapur Water Grid Data...', 
                  style: TextStyle(
                    color: accentColor, 
                    fontSize: 10, 
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ),
          
          // Suggested Questions
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildQueryChip('Water Schedule', accentColor, isDark),
                _buildQueryChip('How to earn points?', accentColor, isDark),
                _buildQueryChip('How to report a leak?', accentColor, isDark),
                _buildQueryChip('Solapur Water Quality', accentColor, isDark),
              ],
            ),
          ),
          const SizedBox(height: 8),
          
          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: (isDark ? AppColors.surfaceDark : Colors.white).withOpacity(0.5),
              border: Border(top: BorderSide(color: accentColor.withOpacity(0.1))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: accentColor.withOpacity(0.2)),
                    ),
                    child: TextField(
                      controller: _msgController,
                      style: TextStyle(
                        color: isDark ? Colors.white : AppColors.textPrimaryLight, 
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ask about conservation, schedule...',
                        hintStyle: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight, 
                          fontSize: 12,
                        ),
                        border: InputBorder.none,
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
                  child: IconButton(
                    icon: Icon(Icons.bolt, color: isDark ? AppColors.backgroundDark : Colors.white),
                    onPressed: () => _sendMessage(_msgController.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueryChip(String label, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label, style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : AppColors.textPrimaryLight)),
        backgroundColor: (isDark ? AppColors.surfaceDark : Colors.white).withOpacity(0.5),
        side: BorderSide(color: color.withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        onPressed: () => _sendMessage(label),
      ),
    );
  }

  Widget _buildChatBubble(String text, bool isBot, bool isDark) {
    return Align(
      alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: HolographicPanel(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          glowColor: isBot ? (isDark ? AppColors.primary : AppColors.secondary) : AppColors.accentGreen,
          borderRadius: 20,
          child: Text(
            text,
            style: TextStyle(
              color: isBot 
                ? (isDark ? Colors.white : AppColors.textPrimaryLight) 
                : AppColors.accentGreen,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
