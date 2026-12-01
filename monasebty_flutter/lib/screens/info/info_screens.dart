import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/i18n/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_config_provider.dart';

class HelpScreen extends StatelessWidget {
  final VoidCallback onOpenContact;
  final VoidCallback onOpenChatbot;
  final VoidCallback onExplore;

  const HelpScreen({
    super.key,
    required this.onOpenContact,
    required this.onOpenChatbot,
    required this.onExplore,
  });

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();
    final isWide = MediaQuery.sizeOf(context).width >= 900;

    final steps = [
      (
        icon: Icons.search,
        title: loc.t('1. Browse & Filter'),
        body: loc.t('Explore venues, catering, photography, bridal styling, and invitation cards by category, city, and budget.'),
      ),
      (
        icon: Icons.favorite_border,
        title: loc.t('2. Shortlist & Estimate'),
        body: loc.t('Save your favourites locally or add packages to your backend-synced Wedding Budget Estimator.'),
      ),
      (
        icon: Icons.event_available,
        title: loc.t('3. Request Bookings & Customize Cards'),
        body: loc.t('Check vendor availability via WhatsApp, customize invitation cards in the studio, or submit direct booking requests.'),
      ),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1080),
        child: ListView(
          padding: EdgeInsets.symmetric(horizontal: isWide ? 32 : 16, vertical: 24),
          children: [
            Text(
              loc.t('Planning Help & Guide'),
              style: AppTheme.displayStyle(loc.locale, fontSize: isWide ? 40 : 30),
            ),
            const SizedBox(height: 8),
            Text(
              loc.t('Everything you need to plan with calm, clarity, and verified local contacts.'),
              style: const TextStyle(color: AppColors.muted, fontSize: 15),
            ),
            const SizedBox(height: 22),
            ...steps.map((s) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Icon(s.icon, color: AppColors.forest),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(s.body, style: const TextStyle(color: AppColors.muted, height: 1.45)),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: onExplore,
                  icon: const Icon(Icons.explore_outlined, size: 18),
                  label: Text(loc.t('Explore Vendors')),
                ),
                OutlinedButton.icon(
                  onPressed: onOpenChatbot,
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: Text(loc.t('Ask Wedding Assistant')),
                ),
                OutlinedButton.icon(
                  onPressed: onOpenContact,
                  icon: const Icon(Icons.mail_outline, size: 18),
                  label: Text(loc.t('Contact Support')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+923');
  final _messageCtrl = TextEditingController();
  bool _sending = false;
  String? _feedback;
  bool _isError = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _sending = true;
      _feedback = null;
    });
    final config = context.read<AppConfigProvider>();
    try {
      final msg = await config.publicService.submitContactInquiry(
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        message: _messageCtrl.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _feedback = msg;
        _isError = false;
        _nameCtrl.clear();
        _messageCtrl.clear();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _feedback = e.toString();
        _isError = true;
      });
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.watch<LocaleProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(loc.t('Contact Us'))),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    loc.t('Every lovely day starts with a conversation.'),
                    style: AppTheme.displayStyle(loc.locale, fontSize: 30),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Send a question to the Monasebty team via the backend inquiry endpoint.',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      helperText: 'Letters, spaces, or hyphens (min 2 chars)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone Number',
                      helperText: 'Backend format: +923xxxxxxxxx',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _messageCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Message (10 - 500 characters)',
                    ),
                  ),
                  if (_feedback != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: (_isError ? AppColors.danger : AppColors.success)
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _feedback!,
                        style: TextStyle(
                          color: _isError ? AppColors.danger : AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: _sending ? null : _submit,
                    child: _sending
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(loc.t('Send Inquiry')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  static const _storageKey = 'weddingChatHistory';
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  List<Map<String, String>> _messages = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as List;
        setState(() {
          _messages = decoded
              .map((e) => Map<String, String>.from(e as Map))
              .toList();
        });
        return;
      } catch (_) {}
    }
    setState(() {
      _messages = [
        {
          'sender': 'bot',
          'text': 'Welcome to Monasebty Chat! How can I assist you with your wedding planning today?',
        }
      ];
    });
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, jsonEncode(_messages));
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _loading) return;
    if (preset == null) _inputCtrl.clear();

    setState(() {
      _messages.add({'sender': 'user', 'text': text});
      _loading = true;
    });
    await _saveHistory();

    final config = context.read<AppConfigProvider>();
    try {
      final reply = await config.publicService.queryChatbot(text);
      if (!mounted) return;
      setState(() {
        _messages.add({
          'sender': 'bot',
          'text': reply.isEmpty ? 'How else can I help you plan your wedding?' : reply,
        });
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add({
          'sender': 'bot',
          'text': 'Could not reach chatbot endpoint: $e',
        });
        _loading = false;
      });
    }
    await _saveHistory();
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monasebty Wedding Assistant'),
        actions: [
          TextButton(
            onPressed: () async {
              setState(() {
                _messages = [
                  {
                    'sender': 'bot',
                    'text': 'Chat cleared! Ask me about venues, cards, or planning.',
                  }
                ];
              });
              await _saveHistory();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (_, idx) {
                    final msg = _messages[idx];
                    final isUser = msg['sender'] == 'user';
                    return Align(
                      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 520),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isUser ? AppColors.forest : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: isUser ? null : Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          msg['text'] ?? '',
                          style: TextStyle(
                            color: isUser ? Colors.white : AppColors.ink,
                            height: 1.4,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (_loading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text('Thinking...', style: TextStyle(color: AppColors.muted)),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'Suggest wedding venues',
                      'How do budget estimates work?',
                      'Tell me about wedding cards',
                    ]
                        .map((prompt) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(prompt, style: const TextStyle(fontSize: 12)),
                                onPressed: () => _send(prompt),
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _inputCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Ask about venues, deals, or planning...',
                          ),
                          onSubmitted: (_) => _send(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: _loading ? null : () => _send(),
                        child: const Icon(Icons.send, size: 18),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
