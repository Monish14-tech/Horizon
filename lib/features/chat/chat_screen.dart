import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/services/gemini_service.dart';
import '../../data/services/user_prefs.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  final List<Map<String, String>> _messages = [
    {'role': 'model', 'text': 'Hi ${UserPrefs.userName}! I am your AI Analyser. Ask me anything about your goals, habits, or exams.'}
  ];
  
  bool _isLoading = false;

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _controller.clear();
      _isLoading = true;
    });
    
    _scrollToBottom();

    // Stream the response
    String currentResponse = "";
    setState(() {
      _messages.add({'role': 'model', 'text': ''});
    });

    try {
      // Create a history up to this point (excluding the newly added empty model message)
      final history = _messages.sublist(0, _messages.length - 1).map((m) => {
        'role': m['role']!,
        'text': m['text']!
      }).toList();

      await for (final chunk in GeminiService.streamChat(history, text)) {
        if (!mounted) return;
        setState(() {
          currentResponse += chunk;
          _messages.last['text'] = currentResponse;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.last['text'] = "Oops! I'm having trouble connecting to my brain right now.";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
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
    final textColor = Theme.of(context).textTheme.bodyLarge?.color;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: AppTheme.violet.withOpacity(0.2), shape: BoxShape.circle),
                    child: const Text('✨', style: TextStyle(fontSize: 20)),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Horizon AI', style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w800, color: textColor)),
                      Text('Always online', style: GoogleFonts.inter(fontSize: 12, color: AppTheme.green)),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            
            // Chat Area
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(24),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  final isUser = msg['role'] == 'user';
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Row(
                      mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (!isUser) ...[
                          Container(
                            width: 32, height: 32,
                            decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.violet),
                            child: const Center(child: Text('✨', style: TextStyle(fontSize: 14))),
                          ),
                          const SizedBox(width: 12),
                        ],
                        
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            decoration: BoxDecoration(
                              color: isUser ? AppTheme.violet : (isDark ? AppTheme.bgSecondary : Colors.white),
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(20),
                                topRight: const Radius.circular(20),
                                bottomLeft: Radius.circular(isUser ? 20 : 0),
                                bottomRight: Radius.circular(isUser ? 0 : 20),
                              ),
                              border: isUser ? null : Border.all(color: Colors.grey.withOpacity(0.1)),
                              boxShadow: isUser ? AppTheme.glowViolet : [
                                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                              ],
                            ),
                            child: Text(
                              msg['text']!,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: isUser ? Colors.white : textColor,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ),
                        
                        if (isUser) ...[
                          const SizedBox(width: 12),
                          Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle, 
                              color: isDark ? AppTheme.bgSecondary : Colors.grey[200]
                            ),
                            child: Center(
                              child: Text(UserPrefs.userName.isNotEmpty ? UserPrefs.userName[0].toUpperCase() : 'U', 
                                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: textColor)),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // Input Area
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.bgPrimary : Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        hintText: 'Ask Horizon AI...',
                        hintStyle: const TextStyle(color: Colors.grey),
                        filled: true,
                        fillColor: isDark ? AppTheme.bgSecondary : const Color(0xFFF0F2F8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: _isLoading ? null : _sendMessage,
                    child: Container(
                      width: 48, height: 48,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.violet),
                      child: _isLoading 
                        ? const Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
