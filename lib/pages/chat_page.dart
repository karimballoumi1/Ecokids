import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../services/local_model_service.dart';
import '../providers/chat_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/markdown_message.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _backendController;
  final FocusNode _backendFocusNode = FocusNode();
  bool _savingBackend = false;
  LocalModelService? _modelService;
  bool _ownsModelService = false;
  bool _backendInitialized = false;
  bool _showBackendConfig = false;
  final String _robotAnimationUrl =
      'https://assets4.lottiefiles.com/packages/lf20_touohxv0.json';

  bool _isArabic(String text) {
    // Detect if the text contains Arabic characters
    final arabicRegex = RegExp(r"[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]");
    return arabicRegex.hasMatch(text);
  }

  @override
  void initState() {
    super.initState();
    _backendController = TextEditingController();
    // Scroll vers le bas après le build initial
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    LocalModelService? inherited;
    try {
      inherited = Provider.of<LocalModelService>(context, listen: false);
    } on ProviderNotFoundException {
      inherited = null;
    }

    if (_modelService == null) {
      if (inherited != null) {
        _modelService = inherited;
      } else {
        _modelService = LocalModelService();
        _ownsModelService = true;
      }
    }

    if (!_backendInitialized && _modelService != null) {
      _backendController.text = _modelService!.baseUrl;
      _backendInitialized = true;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _backendController.dispose();
    _scrollController.dispose();
    _backendFocusNode.dispose();
    if (_ownsModelService) {
      _modelService?.dispose();
    }
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final modelService = _modelService;

    if (text.isEmpty || chatProvider.sending) return;
    if (modelService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service IA non disponible.')),
      );
      return;
    }

    chatProvider.addMessage('user', text);
    chatProvider.setSending(true);
    _controller.clear();
    _scrollToBottom();

    chatProvider.addMessage('assistant', '');
    _scrollToBottom();

    try {
      if (chatProvider.useStreaming) {
        await _streamGeminiResponse(text, chatProvider, modelService);
      } else {
        await _fetchGeminiResponse(text, chatProvider, modelService);
      }
    } catch (e) {
      if (!mounted) return;
      var errorMsg = e.toString().replaceFirst('Exception: ', '');
      chatProvider.updateLastMessage('Erreur: $errorMsg');
      _scrollToBottom();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg.split('\n').first),
          duration: const Duration(seconds: 5),
          backgroundColor: Colors.red[700],
        ),
      );
    } finally {
      if (mounted) chatProvider.setSending(false);
    }
  }

  Future<void> _fetchGeminiResponse(
      String text, ChatProvider chatProvider, LocalModelService modelService) async {
    final response = await modelService.sendMessage(text);
    if (!mounted) return;

    if (chatProvider.shouldStop) {
      chatProvider.updateLastMessage('$response [Arrêté par l\'utilisateur]');
    } else {
      chatProvider.updateLastMessage(response);
    }
    _scrollToBottom();
  }

  Future<void> _streamGeminiResponse(String text, ChatProvider chatProvider,
      LocalModelService modelService) async {
    final stream = modelService.sendMessageStream(text);
    final buffer = StringBuffer();
    var updateCounter = 0;

    await for (final chunk in stream) {
      if (!mounted) return;
      if (chunk.isEmpty) continue;

      buffer.write(chunk);

      if (chatProvider.shouldStop) {
        chatProvider.updateLastMessage(
          '${buffer.toString()} [Arrêté par l\'utilisateur]',
        );
        return;
      }

      chatProvider.updateLastMessage(buffer.toString());
      _scrollToBottom();
    }

    if (buffer.isEmpty) {
      throw Exception('Réponse vide renvoyée par Gemini.');
    }

    chatProvider.updateLastMessage(buffer.toString());
    _scrollToBottom();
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

  Future<void> _saveBackendUrl() async {
    if (_savingBackend) return;
    final input = _backendController.text.trim();
    final modelService = _modelService;
    final chatProvider = context.read<ChatProvider>();

    if (modelService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service IA non disponible.')),
      );
      return;
    }

    setState(() => _savingBackend = true);
    try {
      final target = input.isEmpty ? null : input;
      await modelService.persistBaseUrl(target);
      await chatProvider.updateBaseUrl(target);
      if (!mounted) return;
      _backendController.text = modelService.baseUrl;
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Backend défini sur ${modelService.baseUrl}'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur configuration backend: $e'),
          backgroundColor: Colors.red[700],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _savingBackend = false);
      }
    }
  }

  void _toggleBackendPanel() {
    setState(() {
      _showBackendConfig = !_showBackendConfig;
    });

    if (_showBackendConfig) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          _backendFocusNode.requestFocus();
        }
      });
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void _showEditMessageDialog(BuildContext context, int index, String currentContent) {
    final controller = TextEditingController(text: currentContent);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Message'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter new message',
            border: OutlineInputBorder(),
          ),
          maxLines: null,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Provider.of<ChatProvider>(context, listen: false)
                    .editMessage(index, controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _clearChat() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    chatProvider.clearMessages();
  }

  Map<String, String> _localizedTexts(String languageCode) {
    switch (languageCode) {
      case 'ar':
        return {
          'title': 'المساعد الذكي',
          'subtitle': 'مرحباً! أنا مساعدك الذكي، جاهز لمساعدتك متى احتجت.',
          'chip_multi': 'متعدد اللغات',
          'chip_fast': 'ردود سريعة',
          'chip_ideas': 'أفكار مبتكرة',
          'backend_title': 'إعدادات الخادم المحلي',
          'backend_hint': 'ex: 192.168.1.20:8080',
          'backend_helper':
              'أدخل عنوان الـIP المحلي ثم اضغط حفظ. اتركه فارغاً للعنوان التلقائي.',
          'backend_save': 'حفظ',
          'backend_current': 'العنوان الحالي',
          'empty_title': 'ابدأ المحادثة',
          'empty_subtitle':
              'اكتب سؤالك الأول أو اطلب مساعدة، أنا جاهز!',
          'input_hint': 'اكتب رسالتك هنا...',
          'copy': 'نسخ',
          'copied': 'تم نسخ الرسالة'
        };
      case 'en':
        return {
          'title': 'AI Assistant',
          'subtitle':
              "Hello! I'm your AI assistant, ready to help whenever you need.",
          'chip_multi': 'Multilingual',
          'chip_fast': 'Quick replies',
          'chip_ideas': 'Creative ideas',
          'backend_title': 'Local backend settings',
          'backend_hint': 'ex: 192.168.1.20:8080',
          'backend_helper':
              'Enter your local IP and tap save. Leave empty to restore defaults.',
          'backend_save': 'Save',
          'backend_current': 'Current URL',
          'empty_title': 'Start the conversation',
          'empty_subtitle': 'Ask your first question, I am ready to help!',
          'input_hint': 'Type your message here...',
          'copy': 'Copy',
          'copied': 'Message copied'
        };
      default:
        return {
          'title': 'Assistant IA',
          'subtitle':
              'Bonjour ! Je suis votre assistant IA, prêt à vous aider quand vous le souhaitez.',
          'chip_multi': 'Multilingue',
          'chip_fast': 'Réponses rapides',
          'chip_ideas': 'Idées créatives',
          'backend_title': 'Configuration du serveur local',
          'backend_hint': 'ex: 192.168.1.20:8080',
          'backend_helper':
              'Saisissez l\'IP locale puis appuyez sur sauvegarder. Laissez vide pour revenir au défaut.',
          'backend_save': 'Enregistrer',
          'backend_current': 'URL actuelle',
          'empty_title': 'Démarrons une conversation',
          'empty_subtitle':
              'Posez votre première question ou demandez un conseil, je suis prêt !',
          'input_hint': 'Écrivez votre message ici...',
          'copy': 'Copier',
          'copied': 'Message copié'
        };
    }
  }

  Widget _buildBackendSection(ThemeData theme, bool isDark,
      Map<String, String> texts, LocalModelService modelService) {
    final helperColor = isDark ? Colors.white70 : Colors.black54;
    final borderColor = isDark ? Colors.white24 : Colors.black12;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF141A35) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.07),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.router, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    texts['backend_title'] ?? 'Configuration',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF1F2342),
                    ),
                  ),
                ),
                Text(
                  texts['backend_current'] ?? 'Current URL',
                  style: TextStyle(
                    fontSize: 12,
                    color: helperColor,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    modelService.baseUrl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _backendController,
              focusNode: _backendFocusNode,
              decoration: InputDecoration(
                labelText: 'URL',
                hintText: texts['backend_hint'],
                prefixIcon: const Icon(Icons.link),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              keyboardType: TextInputType.url,
              autocorrect: false,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveBackendUrl(),
            ),
            const SizedBox(height: 8),
            Text(
              texts['backend_helper'] ?? '',
              style: TextStyle(fontSize: 12, color: helperColor),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton.icon(
                onPressed: _savingBackend ? null : _saveBackendUrl,
                icon: _savingBackend
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(texts['backend_save'] ?? 'Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(bool isDark, IconData icon, String label) {
    const contentColor = Colors.white;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(isDark ? 0.15 : 0.22),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(isDark ? 0.25 : 0.35),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: contentColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: contentColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ThemeData theme, bool isDark,
      Map<String, String> texts, bool isRtl) {
    final gradientColors = isDark
        ? [const Color(0xFF1D2546), const Color(0xFF111731)]
        : [theme.colorScheme.primary, theme.colorScheme.primaryContainer];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.30),
              blurRadius: 22,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment:
                    isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    texts['title'] ?? '',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    texts['subtitle'] ?? '',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 13,
                    ),
                    textAlign: isRtl ? TextAlign.right : TextAlign.left,
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    alignment:
                        isRtl ? WrapAlignment.end : WrapAlignment.start,
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _buildFeatureChip(
                          isDark, Icons.language, texts['chip_multi'] ?? ''),
                      _buildFeatureChip(
                          isDark, Icons.flash_on, texts['chip_fast'] ?? ''),
                      _buildFeatureChip(isDark, Icons.lightbulb_outline,
                          texts['chip_ideas'] ?? ''),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 110,
              width: 110,
              child: Lottie.network(
                _robotAnimationUrl,
                repeat: true,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme, bool isDark,
      Map<String, String> texts, bool isRtl) {
    return Center(
      key: const ValueKey('empty_state'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 160,
              width: 160,
              child: Lottie.network(
                _robotAnimationUrl,
                repeat: true,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              texts['empty_title'] ?? '',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : const Color(0xFF22264B),
              ),
              textAlign: isRtl ? TextAlign.right : TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              texts['empty_subtitle'] ?? '',
              textAlign: isRtl ? TextAlign.right : TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white54 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);
    final messages = chatProvider.messages;
    final sending = chatProvider.sending;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final languageCode = languageProvider.currentLanguage;
    Provider.of<ChatProvider>(context, listen: false)
        .updateLanguage(languageCode);
    final localizedTexts = _localizedTexts(languageCode);
    final isRtl = languageCode == 'ar';
    final clearLabel = languageProvider.translate('clear');
    final copyTooltip = localizedTexts['copy'] ?? 'Copy';
    final copiedLabel = localizedTexts['copied'] ?? 'Message copied';
    final inputBackgroundColor =
        isDark ? const Color(0xFF1F1F1F) : Colors.grey.shade100;
    final inputBorderColor =
        isDark ? Colors.white.withOpacity(0.08) : Colors.black12;
    final iconColor = isDark ? Colors.white70 : Colors.black54;
    final backgroundGradient = isDark
        ? const [Color(0xFF0D1224), Color(0xFF05070F)]
        : const [Color(0xFFF4F7FF), Colors.white];

    return Scaffold(
      backgroundColor: backgroundGradient.last,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              mainAxisAlignment:
                  isRtl ? MainAxisAlignment.start : MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: _toggleBackendPanel,
                  tooltip: localizedTexts['backend_title'] ?? 'Configuration',
                  icon: Icon(
                    _showBackendConfig ? Icons.settings_suggest : Icons.settings,
                    color: theme.colorScheme.primary,
                  ),
                ),

                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: sending ? null : _clearChat,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(clearLabel),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: isDark ? 6 : 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: backgroundGradient,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            if (_showBackendConfig)
              Consumer<LocalModelService>(
                builder: (context, modelService, _) => Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 12),
                  child: _buildBackendSection(
                      theme, isDark, localizedTexts, modelService),
                ),
              ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF141A35) : Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.5 : 0.12),
                      blurRadius: 30,
                      offset: const Offset(0, 18),
                    ),
                  ],
                  border: Border.all(
                    color: theme.colorScheme.primary.withOpacity(0.08),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: messages.isEmpty
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.only(bottom: 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildHeader(
                                  context, theme, isDark, localizedTexts, isRtl),
                              const SizedBox(height: 12),
                              _buildEmptyState(
                                  context, theme, isDark, localizedTexts, isRtl),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
                          itemCount: messages.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return _buildHeader(context, theme, isDark,
                                  localizedTexts, isRtl);
                            }
                            final message = messages[index - 1];
                            final isUser = message['role'] == 'user';
                            final content = message['content'] ?? '';
                            final hasContent = content.trim().isNotEmpty;
                            final bubbleIconColor = isUser
                                ? Colors.white70
                                : (isDark
                                    ? Colors.white70
                                    : theme.colorScheme.primary
                                        .withOpacity(0.8));

                            return Align(
                              alignment: isUser
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: GestureDetector(
                                onLongPress: isUser
                                    ? () => _showEditMessageDialog(
                                        context, index - 1, content)
                                    : null,
                                child: Container(
                                  margin: const EdgeInsets.symmetric(vertical: 8),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 16,
                                  ),
                                  constraints: BoxConstraints(
                                    maxWidth:
                                        MediaQuery.of(context).size.width * 0.75,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: isUser
                                        ? LinearGradient(
                                            colors: [
                                              theme.colorScheme.primary,
                                              theme.colorScheme.primary
                                                  .withOpacity(0.85),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                    color: isUser
                                        ? null
                                        : (isDark
                                            ? const Color(0xFF1E2646)
                                            : const Color(0xFFF3F5FF)),
                                    borderRadius: BorderRadius.only(
                                      topLeft: Radius.circular(isUser ? 18 : 8),
                                      topRight: Radius.circular(isUser ? 8 : 18),
                                      bottomLeft: const Radius.circular(18),
                                      bottomRight: const Radius.circular(18),
                                    ),
                                    border: isUser
                                        ? null
                                        : Border.all(
                                            color: theme.colorScheme.primary
                                                .withOpacity(isDark ? 0.18 : 0.12),
                                          ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withOpacity(isDark ? 0.45 : 0.08),
                                        blurRadius: 20,
                                        offset: const Offset(0, 12),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                        top: hasContent ? 6 : 0,
                                        right: hasContent ? 28 : 0,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Flexible(
                                            child: isUser
                                                ? Text(
                                                    content,
                                                    textDirection:
                                                        _isArabic(content)
                                                            ? TextDirection.rtl
                                                            : TextDirection.ltr,
                                                    textAlign: _isArabic(content)
                                                        ? TextAlign.right
                                                        : TextAlign.left,
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 15,
                                                      height: 1.4,
                                                    ),
                                                  )
                                                : MarkdownMessage(
                                                    content: content,
                                                    isUser: isUser,
                                                    isDark: isDark,
                                                    textColor: isDark
                                                        ? Colors.white70
                                                        : const Color(0xFF202441),
                                                    textDirection:
                                                        _isArabic(content)
                                                            ? TextDirection.rtl
                                                            : TextDirection.ltr,
                                                  ),
                                          ),
                                          if (!isUser &&
                                              index == messages.length - 1 &&
                                              sending &&
                                              content.isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.only(left: 4),
                                              child: Container(
                                                width: 2,
                                                height: 18,
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? Colors.white70
                                                      : theme
                                                          .colorScheme.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(1),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (hasContent && !isUser)
                                      Positioned(
                                        top: 0,
                                        right: 0,
                                        child: Tooltip(
                                          message: copyTooltip,
                                          child: Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              onTap: () {
                                                Clipboard.setData(
                                                  ClipboardData(text: content),
                                                );
                                                if (!mounted) return;
                                                ScaffoldMessenger.of(context)
                                                  ..hideCurrentSnackBar()
                                                  ..showSnackBar(
                                                    SnackBar(
                                                      content:
                                                          Text(copiedLabel),
                                                      duration: const Duration(
                                                          seconds: 1),
                                                    ),
                                                  );
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.all(4),
                                                child: Icon(
                                                  Icons.copy_rounded,
                                                  size: 18,
                                                  color: bubbleIconColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                          },
                        ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: inputBackgroundColor,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: inputBorderColor),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black.withOpacity(0.6)
                                  : Colors.black12,
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                minLines: 1,
                                maxLines: 5,
                                textInputAction: TextInputAction.send,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textDirection:
                                    isRtl ? TextDirection.rtl : TextDirection.ltr,
                                textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                style: TextStyle(
                                  color: isDark ? Colors.white : Colors.black87,
                                  fontSize: 16,
                                ),
                                decoration: InputDecoration(
                                  hintText: localizedTexts['input_hint'],
                                  hintTextDirection:
                                      isRtl ? TextDirection.rtl : TextDirection.ltr,
                                  hintStyle: TextStyle(
                                    color: iconColor.withOpacity(0.7),
                                  ),
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                                onSubmitted: (_) => _sendMessage(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (sending) ...[
                      Material(
                        color: Colors.red.withOpacity(0.12),
                        shape: const CircleBorder(),
                        child: IconButton(
                          onPressed: () {
                            chatProvider.stopGeneration();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('🛑 Génération arrêtée'),
                                duration: Duration(seconds: 2),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          },
                          icon: const Icon(Icons.stop_circle, color: Colors.red),
                          tooltip: 'Arrêter la génération',
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Material(
                      color: sending
                          ? theme.colorScheme.primary.withOpacity(0.5)
                          : theme.colorScheme.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: sending ? null : _sendMessage,
                        child: SizedBox(
                          height: 52,
                          width: 52,
                          child: Center(
                            child: sending
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(
                                    Icons.send_rounded,
                                    color: Colors.white,
                                  ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: theme.colorScheme.secondary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          Navigator.pushNamed(context, '/voice_chat');
                        },
                        child: const SizedBox(
                          height: 52,
                          width: 52,
                          child: Center(
                            child: Icon(
                              Icons.mic,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
