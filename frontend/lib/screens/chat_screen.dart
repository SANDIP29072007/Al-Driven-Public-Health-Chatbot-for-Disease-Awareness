import 'package:flutter/material.dart';
import '../core/constants.dart';
import '../core/api_service.dart';
import '../models/message_model.dart';
import '../widgets/quick_reply_buttons.dart';
import '../widgets/disclaimer_widget.dart';

class ChatScreen extends StatefulWidget {
  final String language;

  const ChatScreen({
    super.key,
    required this.language,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<MessageModel> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;
  bool _isOnline = false;

  @override
  void initState() {
    super.initState();
    ApiService.forceOfflineNotifier.addListener(_onForceOfflineChanged);
    _checkOnlineStatus();
    // Add default initial greeting based on selected language
    _addInitialGreeting();
  }

  @override
  void dispose() {
    ApiService.forceOfflineNotifier.removeListener(_onForceOfflineChanged);
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onForceOfflineChanged() {
    _checkOnlineStatus();
  }

  Future<void> _checkOnlineStatus() async {
    final online = await ApiService.isBackendOnline();
    if (mounted) {
      setState(() {
        _isOnline = online;
      });
    }
  }

  @override
  void didUpdateWidget(covariant ChatScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      _messages.clear();
      _addInitialGreeting();
      _checkOnlineStatus();
    }
  }

  void _addInitialGreeting() {
    String greeting = "";
    if (widget.language == "hi") {
      greeting = "नमस्ते! मैं आपका जन स्वास्थ्य सहायक **निरोगी भारत** हूँ। मैं रोगों से बचाव, लक्षणों की जांच और टीकों के बारे में जानकारी प्रदान कर सकता हूँ। आज मैं आपकी क्या मदद कर सकता हूँ?";
    } else if (widget.language == "gu") {
      greeting = "નમસ્તે! હું આપનો જન આરોગ્ય સાથી **નિરોગી ભારત** છું. હું રોગોથી બચાવ, લક્ષણ તપાસ અને રસીકરણ અંગે માર્ગદર્શન આપી શકું છું. આજે હું આપને શું મદદ કરું?";
    } else {
      greeting = "Hello! I am your AI Public Health Companion **Nirogi Bharat**. I am here to help raise disease awareness, track child immunization schedules, and triage common symptoms. How can I assist you today?";
    }
    setState(() {
      _messages.add(MessageModel(
        text: greeting,
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
  }

  Future<void> _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;
    _textController.clear();

    // 1. Add User message to stream
    final userMessage = MessageModel(
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    setState(() {
      _messages.add(userMessage);
      _isTyping = true;
    });
    _scrollToBottom();

    // 2. Fetch AI Response (Direct client-side Groq, automatically falls back to offline dictionary)
    try {
      final historyList = <Map<String, String>>[];
      final relevantMessages = _messages.where((m) => m.text.isNotEmpty).toList();
      final startIdx = relevantMessages.length > 8 ? relevantMessages.length - 8 : 0;
      for (int idx = startIdx; idx < relevantMessages.length; idx++) {
        final msg = relevantMessages[idx];
        historyList.add({
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.text,
        });
      }

      final res = await ApiService.sendGeneralGroqMessage(
        message: text,
        language: widget.language,
        history: historyList,
      );

      final aiMessage = MessageModel.fromJson(res, false);
      setState(() {
        _messages.add(aiMessage);
        _isTyping = false;
        _isOnline = true;
      });
      _scrollToBottom();
    } catch (_) {
      setState(() {
        _isTyping = false;
        _isOnline = false;
      });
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
    final placeholderText = AppConstants.get('chat_placeholder', widget.language);

    return Scaffold(
      backgroundColor: AppConstants.lightBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Premium Local Header Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  )
                ],
                border: Border(
                  bottom: BorderSide(
                    color: Colors.black12.withValues(alpha: 0.05),
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat_bubble_rounded,
                          color: AppConstants.primaryColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.get('chat_tab', widget.language),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.darkBgColor,
                            ),
                          ),
                          Text(
                            widget.language == "hi"
                                ? "जन स्वास्थ्य एआई"
                                : widget.language == "gu"
                                    ? "જન આરોગ્ય એઆઈ"
                                    : "Public Health AI Companion",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.black.withValues(alpha: 0.4),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  
                  // Pulse Status Pill
                  GestureDetector(
                    onTap: _showEngineSelectorBottomSheet,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isOnline 
                            ? Colors.green.withValues(alpha: 0.08) 
                            : Colors.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _isOnline 
                              ? Colors.green.withValues(alpha: 0.2) 
                              : Colors.orange.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _isOnline ? Colors.green : Colors.orange,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isOnline 
                                ? (widget.language == "hi" ? "ऑनलाइन (एआई)" : widget.language == "gu" ? "ઓનલાઇન (એઆઈ)" : "Online Live AI")
                                : (widget.language == "hi" ? "ऑफ़लाइन मोड" : widget.language == "gu" ? "ઑફલાઇન મોડ" : "Offline Mode"),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: _isOnline ? Colors.green[800] : Colors.orange[800],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_drop_down,
                            size: 14,
                            color: _isOnline ? Colors.green[800] : Colors.orange[800],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Prominent Medical Warning Panel
            DisclaimerWidget(language: widget.language),

          // Offline warning banner
          ValueListenableBuilder<bool>(
            valueListenable: ApiService.forceOfflineNotifier,
            builder: (context, forceOffline, _) {
              if (!forceOffline) return const SizedBox.shrink();
              final isHi = widget.language == "hi";
              final isGu = widget.language == "gu";

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.cloud_off, color: Colors.orange[800], size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHi 
                                ? "ऑफ़लाइन निरोगी भारत इंजन सक्रिय है" 
                                : isGu 
                                    ? "ઓફલાઇન નિરોગી ભારત એન્જિન સક્રિય છે" 
                                    : "Offline Nirogi Bharat Engine Active",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Colors.orange[900],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isHi 
                                ? "ऐप्लिकेशन बिना इंटरनेट के स्थानीय A-Z डेटाबेस का उपयोग कर रही है।" 
                                : isGu 
                                    ? "એપ્લિકેશન ઇન્ટરનેટ વગર સ્થાનિક A-Z ડેટાબેઝનો ઉપયોગ કરી રહી છે." 
                                    : "Using embedded A-to-Z disease database with zero data usage.",
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange[800],
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ApiService.forceOffline = false;
                        _checkOnlineStatus();
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        isHi ? "ऑनलाइन जाएं" : isGu ? "ઓનલાઇન થાઓ" : "Go Online",
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Message Stream List View
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return _buildChatBubble(msg);
              },
            ),
          ),

            // Typing Indicator
            if (_isTyping)
              Padding(
                padding: const EdgeInsets.only(left: 24, bottom: 8),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      widget.language == "hi"
                          ? "निरोगी भारत टाइप कर रहा है..."
                          : widget.language == "gu"
                              ? "નિરોગી ભારત લખી રહ્યો છે..."
                              : "Nirogi Bharat is compiling guidelines...",
                      style: const TextStyle(fontSize: 12, color: Colors.black45, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),

            // Horizontal Recommendation suggestions
            QuickReplyButtons(
              language: widget.language,
              onSelected: _handleSubmitted,
            ),

            const SizedBox(height: 4),

            // Text Entry Form Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  )
                ],
                border: Border.all(color: Colors.black12.withValues(alpha: 0.05)),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      onSubmitted: _handleSubmitted,
                      decoration: InputDecoration(
                        hintText: placeholderText,
                        hintStyle: const TextStyle(color: Colors.black38, fontSize: 13, fontWeight: FontWeight.w500),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppConstants.primaryColor, AppConstants.secondaryColor],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      onPressed: () => _handleSubmitted(_textController.text),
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

  Widget _buildChatBubble(MessageModel message) {
    final isUser = message.isUser;
    
    IconData avatarIcon = Icons.healing_rounded;
    Color avatarColor = AppConstants.primaryColor;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              margin: const EdgeInsets.only(right: 6, bottom: 2),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: avatarColor.withValues(alpha: 0.08),
                shape: BoxShape.circle,
                border: Border.all(color: avatarColor.withValues(alpha: 0.15)),
              ),
              child: Icon(
                avatarIcon,
                color: avatarColor,
                size: 12,
              ),
            ),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser ? AppConstants.primaryColor : Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
                  bottomRight: isUser ? Radius.zero : const Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ],
                border: isUser ? null : Border.all(color: Colors.black12.withValues(alpha: 0.04)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildFormattedText(message.text, isUser),
                  if (!isUser && message.sources.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.menu_book_outlined, size: 10, color: AppConstants.primaryColor),
                        const SizedBox(width: 4),
                        Text(
                          widget.language == "hi"
                              ? "सत्यापित स्रोत: "
                              : widget.language == "gu"
                                  ? "સત્યાપિત સ્ત્રોત: "
                                  : "Sources: ",
                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.black45),
                        ),
                        Flexible(
                          child: Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: message.sources.map((src) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppConstants.primaryColor.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  src.replaceAll(".md", ""),
                                  style: const TextStyle(
                                    fontSize: 8,
                                    fontWeight: FontWeight.bold,
                                    color: AppConstants.primaryDarkColor,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (isUser) ...[
            const SizedBox(width: 20),
          ],
        ],
      ),
    );
  }

  Widget _buildFormattedText(String text, bool isUser) {
    if (isUser) {
      return Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
      );
    }

    final List<Widget> widgets = [];
    final lines = text.split('\n');

    for (var line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        widgets.add(const SizedBox(height: 6));
        continue;
      }

      // Check for headings
      if (trimmed.startsWith('###')) {
        final headingText = trimmed.replaceFirst('###', '').trim();
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            headingText,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryColor,
            ),
          ),
        ));
      } else if (trimmed.startsWith('**') && trimmed.endsWith('**') && !trimmed.substring(2, trimmed.length - 2).contains('**')) {
        // Entire line is bold
        final boldText = trimmed.substring(2, trimmed.length - 2).trim();
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            boldText,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ));
      } else if (trimmed.startsWith('*') || trimmed.startsWith('-')) {
        // Bullet list item
        final bulletText = trimmed.substring(1).trim();
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 5, right: 6),
                child: Icon(Icons.fiber_manual_record, size: 6, color: AppConstants.primaryColor),
              ),
              Expanded(
                child: _buildRichTextSpan(bulletText),
              ),
            ],
          ),
        ));
      } else {
        // Standard text line
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: _buildRichTextSpan(trimmed),
        ));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  Widget _buildRichTextSpan(String lineText) {
    final List<InlineSpan> spans = [];
    final regExp = RegExp(r'\*\*(.*?)\*\*');
    int lastMatchEnd = 0;

    for (final match in regExp.allMatches(lineText)) {
      if (match.start > lastMatchEnd) {
        spans.add(TextSpan(
          text: lineText.substring(lastMatchEnd, match.start),
          style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.4),
        ));
      }
      spans.add(TextSpan(
        text: match.group(1),
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          height: 1.4,
        ),
      ));
      lastMatchEnd = match.end;
    }

    if (lastMatchEnd < lineText.length) {
      spans.add(TextSpan(
        text: lineText.substring(lastMatchEnd),
        style: const TextStyle(color: Colors.black87, fontSize: 13, height: 1.4),
      ));
    }

    return RichText(
      text: TextSpan(children: spans),
    );
  }

  void _showEngineSelectorBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return ValueListenableBuilder<bool>(
          valueListenable: ApiService.forceOfflineNotifier,
          builder: (context, forceOffline, _) {
            final isHi = widget.language == "hi";
            final isGu = widget.language == "gu";

            final title = isHi 
                ? "सक्रिय मित्रा इंजन चुनें" 
                : isGu 
                    ? "સક્રિય મિત્રા એન્જિન પસંદ કરો" 
                    : "Select Active AI Engine";

            final sub = isHi 
                ? "ऐप्लिकेशन किस मोड में काम करेगी" 
                : isGu 
                    ? "એપ્લિકેશન કયા મોડમાં કામ કરશે" 
                    : "Configure how Nirogi Bharat processes clinical queries";

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    sub,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Online Engine Card
                  InkWell(
                    onTap: () {
                      ApiService.forceOffline = false;
                      _checkOnlineStatus();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: !forceOffline
                            ? Colors.green.withValues(alpha: 0.05)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: !forceOffline
                              ? Colors.green.withValues(alpha: 0.3)
                              : Colors.grey[200]!,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: !forceOffline ? Colors.green[100] : Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.bolt,
                              color: !forceOffline ? Colors.green[800] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      isHi 
                                          ? "ऑनलाइन लाइव एआई" 
                                          : isGu 
                                              ? "ઓનલાઇન લાઇવ એઆઈ" 
                                              : "Online Live AI Engine",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: !forceOffline ? Colors.green[900] : Colors.black87,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (!forceOffline)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.green[800],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isHi ? "सक्रिय" : isGu ? "સક્રિય" : "ACTIVE",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isHi 
                                      ? "क्लीनिकल RAG और लाइव जेमिनी एआई मॉडल का उपयोग करता है (ऑनलाइन मोड)"
                                      : isGu 
                                          ? "ક્લિનિકલ RAG અને લાઇવ જેમિની એઆઈ નો ઉપયોગ કરે છે (ઓનલાઇન મોડ)"
                                          : "Leverages cloud RAG retrieval with neural Gemini-3.5 models",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Offline Engine Card
                  InkWell(
                    onTap: () {
                      ApiService.forceOffline = true;
                      _checkOnlineStatus();
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: forceOffline
                            ? Colors.orange.withValues(alpha: 0.05)
                            : Colors.grey[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: forceOffline
                              ? Colors.orange.withValues(alpha: 0.3)
                              : Colors.grey[200]!,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: forceOffline ? Colors.orange[100] : Colors.grey[200],
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.cloud_off,
                              color: forceOffline ? Colors.orange[800] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      isHi 
                                          ? "ऑफ़लाइन निरोगी भारत इंजन" 
                                          : isGu 
                                              ? "ઓફલાઇન નિરોગી ભારત એન્જિન" 
                                              : "Offline Nirogi Bharat Engine",
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: forceOffline ? Colors.orange[900] : Colors.black87,
                                      ),
                                    ),
                                    const Spacer(),
                                    if (forceOffline)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[800],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          isHi ? "सक्रिय" : isGu ? "સક્રિય" : "ACTIVE",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isHi 
                                      ? "100% इंटरनेट मुक्त, स्थानीय A-Z चिकित्सा निर्देशिका डेटाबेस (4-पार्ट रिप्लाई)"
                                      : isGu 
                                          ? "100% ઇન્ટરનેટ મુક્ત, સ્થાનિક A-Z તબીબી ડેટાબેઝ માર્ગદર્શન (4-પાર્ટ રિપ્લાય)"
                                          : "100% internet-free, runs locally using embedded A-to-Z disease database",
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
