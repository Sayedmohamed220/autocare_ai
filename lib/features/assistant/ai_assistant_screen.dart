import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/app_localizations.dart';
import '../settings/language_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AiAssistantScreen extends ConsumerStatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  ConsumerState<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends ConsumerState<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool get _isArabic => ref.read(languageProvider) == 'ar';

  List<String> get _suggestions => _isArabic
      ? const [
          'لماذا أضاءت لمبة فحص المحرك؟',
          'متى يجب تغيير زيت المحرك؟',
          'كيف أحسن استهلاك الوقود؟',
          'اشرح لي كود عطل OBD',
        ]
      : const [
          'Why is my check engine light on?',
          'When should I change my engine oil?',
          'How can I improve fuel efficiency?',
          'Explain an OBD error code',
        ];

  String _tr(String english, String arabic) => _isArabic ? arabic : english;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? suggestedText]) {
    final text = (suggestedText ?? _controller.text).trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _controller.clear();
    });

    // Local demo response only. Connect an AI API here in a later phase.
    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(
          text: _demoReply(text),
          isUser: false,
        ));
      });
      _scrollToBottom();
    });
    _scrollToBottom();
  }

  String _demoReply(String question) {
    final q = question.toLowerCase();
    final asksAboutOil = q.contains('oil') || question.contains('زيت');
    final asksAboutEngine = q.contains('check engine') ||
        q.contains('obd') ||
        q.contains('code') ||
        question.contains('محرك') ||
        question.contains('عطل') ||
        question.contains('كود');
    final asksAboutFuel = q.contains('fuel') ||
        q.contains('efficiency') ||
        question.contains('وقود') ||
        question.contains('استهلاك');

    if (asksAboutOil) {
      return _tr(
        'Engine oil service intervals depend on your car and the oil type. Check your owner’s manual for the recommended interval, and check the oil level regularly. This is a sample response; connect the AI service for vehicle-specific guidance.',
        'مواعيد تغيير زيت المحرك بتختلف حسب نوع السيارة والزيت المستخدم. راجع كتيب السيارة لمعرفة الموعد المناسب، وافحص مستوى الزيت بانتظام. دي إجابة تجريبية، وعند ربط خدمة الذكاء الاصطناعي هنقدر نقدم إرشادات مناسبة لسيارتك.',
      );
    }
    if (asksAboutEngine) {
      return _tr(
        'A warning light can have several causes. The safest next step is to read the diagnostic trouble code with an OBD scanner and check the vehicle symptoms. This is a demo reply, not a live diagnosis.',
        'لمبة التحذير ممكن يكون ليها أسباب مختلفة. أفضل خطوة هي قراءة كود العطل باستخدام جهاز OBD ومراجعة أعراض السيارة. دي إجابة تجريبية وليست تشخيصًا فعليًا للعطل.',
      );
    }
    if (asksAboutFuel) {
      return _tr(
        'Keep your tires properly inflated, follow scheduled maintenance, avoid unnecessary idling, and accelerate smoothly. These are general tips from the demo assistant.',
        'حافظ على ضغط الإطارات المناسب، والتزم بمواعيد الصيانة، وتجنب تشغيل المحرك دون داعٍ، وحاول التسارع بهدوء. دي نصائح عامة من المساعد التجريبي.',
      );
    }
    return _tr(
      'Thanks for your question! The AI Assistant screen is currently a UI preview with sample replies. When we connect an AI API, it will be able to provide more detailed answers about maintenance and car diagnostics.',
      'شكرًا على سؤالك! صفحة المساعد الذكي حاليًا واجهة تجريبية بتعرض ردودًا جاهزة. بعد ربط API للذكاء الاصطناعي، هيقدر يقدم إجابات أكثر تفصيلًا عن الصيانة وتشخيص أعطال السيارات.',
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(languageProvider);
    return Directionality(
      textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tr('AI Assistant', 'المساعد الذكي'),
                        style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w800, color: C.navy),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _tr('Your car care companion', 'مساعدك للعناية بسيارتك'),
                        style: const TextStyle(fontSize: 12, color: C.muted),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => ref.read(languageProvider.notifier).setLanguage(_isArabic ? 'en' : 'ar'),
                  style: TextButton.styleFrom(
                    foregroundColor: C.navy,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: C.line),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  ),
                  child: Text(_isArabic ? 'English' : 'عربي', style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: C.navy,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.auto_awesome, color: C.mint, size: 23),
                ),
              ],
            ),
          ),
          Expanded(
            child: _messages.isEmpty ? _buildWelcome() : _buildConversation(),
          ),
          _buildComposer(),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [C.navy, Color(0xFF17445A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.smart_toy_outlined, color: C.mint, size: 27),
              ),
              const SizedBox(height: 18),
              Text(
                _tr('Hello! How can I help with your car?', 'أهلًا بيك! أقدر أساعدك إزاي في سيارتك؟'),
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                _tr(
                  'Ask about maintenance, warning lights, or vehicle care.',
                  'اسأل عن الصيانة أو لمبات التحذير أو العناية بالسيارة.',
                ),
                style: TextStyle(color: Colors.white.withOpacity(0.78), fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Icon(Icons.circle, color: C.mint, size: 7),
                  const SizedBox(width: 7),
                  Text(
                    _tr('Assistant preview · API not connected', 'نسخة تجريبية · لم يتم ربط API'),
                    style: const TextStyle(color: C.mint, fontSize: 11, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          _tr('TRY ASKING', 'جرب تسأل'),
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.1, color: C.muted),
        ),
        const SizedBox(height: 10),
        for (final suggestion in _suggestions) ...[
          _SuggestionTile(
            text: suggestion,
            isArabic: _isArabic,
            onTap: () => _send(suggestion),
          ),
          const SizedBox(height: 9),
        ],
      ],
    );
  }

  Widget _buildConversation() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        return Align(
          alignment: message.isUser ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
          child: Container(
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            decoration: BoxDecoration(
              color: message.isUser ? C.navy : Colors.white,
              borderRadius: BorderRadius.circular(16).copyWith(
                bottomRight: message.isUser ? const Radius.circular(4) : null,
                bottomLeft: message.isUser ? null : const Radius.circular(4),
              ),
              border: message.isUser ? null : Border.all(color: C.line),
            ),
            child: Text(
              message.text,
              textDirection: _textDirectionFor(message.text),
              style: TextStyle(
                color: message.isUser ? Colors.white : C.navy,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        );
      },
    );
  }

  TextDirection _textDirectionFor(String text) {
    final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    return hasArabic ? TextDirection.rtl : TextDirection.ltr;
  }

  Widget _buildComposer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: const BoxDecoration(
        color: C.bg,
        border: Border(top: BorderSide(color: C.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                minLines: 1,
                maxLines: 4,
                textDirection: _isArabic ? TextDirection.rtl : TextDirection.ltr,
                textCapitalization: TextCapitalization.sentences,
                onSubmitted: (_) => _send(),
                decoration: InputDecoration(
                  hintText: _tr('Ask anything about your car...', 'اسأل أي سؤال عن سيارتك...'),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: C.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: C.line),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            SizedBox(
              height: 48,
              width: 48,
              child: FilledButton(
                onPressed: () => _send(),
                style: FilledButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: C.navy,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Icon(Icons.send_rounded, color: C.mint, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  final String text;
  final bool isArabic;
  final VoidCallback onTap;

  const _SuggestionTile({
    required this.text,
    required this.isArabic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.line),
          ),
          child: Row(
            children: [
              const Icon(Icons.chat_bubble_outline, size: 17, color: C.btn),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  text,
                  textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  style: const TextStyle(color: C.navy, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              Icon(
                isArabic ? Icons.arrow_back_ios_rounded : Icons.arrow_forward_ios_rounded,
                size: 13,
                color: C.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  const _ChatMessage({required this.text, required this.isUser});
}
