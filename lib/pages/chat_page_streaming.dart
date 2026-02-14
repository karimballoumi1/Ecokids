import 'package:flutter/material.dart';
import '../services/ai_service_streaming.dart';
import '../widgets/markdown_message.dart';

class ChatPageStreaming extends StatefulWidget {
  const ChatPageStreaming({super.key});
  @override
  State<ChatPageStreaming> createState() => _ChatPageStreamingState();
}

class _ChatPageStreamingState extends State<ChatPageStreaming> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIServiceStreaming _api = AIServiceStreaming();
  final List<Map<String, dynamic>> _messages = [];
  bool _sending = false;
  bool _useStreaming = true; // Toggle pour activer/désactiver le streaming

  bool _isArabic(String text) {
    final arabicRegex = RegExp(r"[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]");
    return arabicRegex.hasMatch(text);
  }

  @override
  void initState() {
    super.initState();
    _messages.add({
      'role': 'assistant',
      'content': 'Bonjour ! Je suis votre assistant IA rapide. Comment puis-je vous aider ?',
      'isStreaming': false,
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add({'role': 'user', 'content': text, 'isStreaming': false});
      _sending = true;
      _controller.clear();
    });
    _scrollToBottom();

    if (_useStreaming) {
      // Mode streaming : affichage mot par mot
      await _sendMessageWithStreaming(text);
    } else {
      // Mode rapide : réponse complète
      await _sendMessageFast(text);
    }

    setState(() => _sending = false);
  }

  Future<void> _sendMessageWithStreaming(String text) async {
    // Ajouter un message vide pour l'assistant
    final messageIndex = _messages.length;
    setState(() {
      _messages.add({
        'role': 'assistant',
        'content': '',
        'isStreaming': true,
      });
    });
    _scrollToBottom();

    try {
      String fullResponse = '';
      await for (var token in _api.sendMessageStream(text)) {
        fullResponse += token;
        setState(() {
          _messages[messageIndex] = {
            'role': 'assistant',
            'content': fullResponse,
            'isStreaming': true,
          };
        });
        _scrollToBottom();
      }

      // Marquer comme terminé
      setState(() {
        _messages[messageIndex] = {
          'role': 'assistant',
          'content': fullResponse,
          'isStreaming': false,
        };
      });
    } catch (e) {
      setState(() {
        _messages[messageIndex] = {
          'role': 'assistant',
          'content': 'Erreur: ${e.toString()}',
          'isStreaming': false,
        };
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _sendMessageFast(String text) async {
    final messageIndex = _messages.length;
    setState(() {
      _messages.add({
        'role': 'assistant',
        'content': '...',
        'isStreaming': false,
      });
    });
    _scrollToBottom();

    try {
      final reply = await _api.sendMessage(text);
      setState(() {
        _messages[messageIndex] = {
          'role': 'assistant',
          'content': reply,
          'isStreaming': false,
        };
      });
      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages[messageIndex] = {
          'role': 'assistant',
          'content': 'Erreur: ${e.toString()}',
          'isStreaming': false,
        };
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _clearChat() {
    if (_sending) return;
    setState(() => _messages.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Assistant IA Rapide"),
        backgroundColor: Colors.green[700],
        actions: [
          // Toggle streaming
          IconButton(
            onPressed: _sending
                ? null
                : () {
                    setState(() => _useStreaming = !_useStreaming);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(_useStreaming
                            ? 'Mode streaming activé (mot par mot)'
                            : 'Mode rapide activé (réponse complète)'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
            icon: Icon(_useStreaming ? Icons.stream : Icons.flash_on),
            tooltip: _useStreaming ? 'Mode streaming' : 'Mode rapide',
          ),
          IconButton(
            onPressed: _sending ? null : _clearChat,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Effacer l\'historique',
          ),
        ],
      ),
      body: Column(
        children: [
          // Indicateur de mode
          Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            color: _useStreaming ? Colors.blue[50] : Colors.orange[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _useStreaming ? Icons.stream : Icons.flash_on,
                  size: 16,
                  color: _useStreaming ? Colors.blue : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  _useStreaming
                      ? 'Mode streaming (affichage progressif)'
                      : 'Mode rapide (réponse instantanée)',
                  style: TextStyle(
                    fontSize: 12,
                    color: _useStreaming ? Colors.blue[900] : Colors.orange[900],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline,
                            size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'Commencez une conversation',
                          style:
                              TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final m = _messages[index];
                      final isUser = m['role'] == 'user';
                      final isStreaming = m['isStreaming'] == true;

                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 14),
                          constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.8),
                          decoration: BoxDecoration(
                            color: isUser
                                ? Colors.green[700]
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: isUser
                                    ? Text(
                                        m['content'] ?? '',
                                        textDirection: _isArabic(m['content'] ?? '')
                                            ? TextDirection.rtl
                                            : TextDirection.ltr,
                                        textAlign: _isArabic(m['content'] ?? '')
                                            ? TextAlign.right
                                            : TextAlign.left,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      )
                                    : MarkdownMessage(
                                        content: m['content'] ?? '',
                                        isUser: isUser,
                                        isDark: Theme.of(context).brightness == Brightness.dark,
                                        textColor: Colors.black87,
                                        textDirection: _isArabic(m['content'] ?? '')
                                            ? TextDirection.rtl
                                            : TextDirection.ltr,
                                      ),
                              ),
                              if (isStreaming) ...[
                                const SizedBox(width: 8),
                                SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.green[700]!),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Écrire un message...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _sendMessage,
                    icon: _sending
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    color: Colors.green[700],
                    tooltip: 'Envoyer',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
