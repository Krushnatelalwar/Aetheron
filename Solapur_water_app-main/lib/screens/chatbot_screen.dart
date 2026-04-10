import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/theme.dart';
import '../widgets/reusable_components.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  final List<Map<String, String>> _messages = [
    {"role": "bot", "text": "Hello! I am JalNirnay AI, your smart water assistant. How can I help you today?"}
  ];

  final List<String> _suggestedQueries = [
    "When will water supply come today?",
    "How to report a leakage?",
    "Rainwater harvesting tips?"
  ];

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": text.trim()});
      _isTyping = true;
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate network delay for AI response
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add({"role": "bot", "text": _getBotResponse(text)});
        });
        _scrollToBottom();
      }
    });
  }

  String _getBotResponse(String query) {
    final lowerQuery = query.toLowerCase();
    if (lowerQuery.contains("supply") || lowerQuery.contains("when")) {
      return "According to the schedule, your ward (Ward 12) will receive water today between 05:30 PM - 08:00 PM.";
    } else if (lowerQuery.contains("leakage") || lowerQuery.contains("report")) {
      return "You can report a leakage by navigating to the 'Report Issue' tab at the bottom of the screen. Tap the camera icon to upload a photo!";
    } else if (lowerQuery.contains("rainwater") || lowerQuery.contains("tips")) {
      return "Rainwater harvesting is a great way to conserve! Start by directing your rooftop runoff into a filtered storage tank or groundwater recharge pit.";
    }
    return "I've noted your query regarding '$query'. The municipal team will look into it in future updates!";
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: const Text('AI Water Assistant'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Suggested Queries
          if (_messages.length == 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _suggestedQueries.map((query) => Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      label: Text(query, style: const TextStyle(fontSize: 12, color: AppColors.primary)),
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
                      onPressed: () => _sendMessage(query),
                    ),
                  )).toList(),
                ),
              ),
            ),
          
          // Chat Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                final isBot = message["role"] == "bot";
                return Align(
                  alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    child: GlassCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      borderColor: isBot ? AppColors.primary.withOpacity(0.3) : Colors.greenAccent.withOpacity(0.3),
                      child: Text(
                        message["text"] ?? "",
                        style: TextStyle(color: isBot ? Colors.white : Colors.greenAccent[100]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Typing Indicator Placeholder
          if (_isTyping)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text("JalNirnay AI is typing...", style: TextStyle(color: AppColors.primary, fontStyle: FontStyle.italic, fontSize: 12)),
              ),
            ),

          // Message Input Field
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.02),
              border: Border(top: BorderSide(color: AppColors.primary.withOpacity(0.2))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    borderRadius: 30,
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                      ),
                      onSubmitted: _sendMessage,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: AppColors.bgDark),
                    onPressed: () => _sendMessage(_messageController.text),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
