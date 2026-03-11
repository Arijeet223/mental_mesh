import 'package:flutter/material.dart';
import '../services/api_service.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  static const String _userId = 'demo_user_priya';
  
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    try {
      final journals = await ApiService().getJournals(_userId);
      if (!mounted) return;
      final List<Map<String, dynamic>> loadedMessages = [];
      // Backend sorts DESCENDING (newest first). Let's reverse it.
      for (var j in journals.reversed) {
        loadedMessages.add({'sender': 'user', 'text': j['text']});
        if (j['mira_response'] != null) {
          loadedMessages.add({
            'sender': 'mira',
            'text': j['mira_response'],
            'emotion': j['emotion']
          });
        }
      }
      setState(() {
        _messages.addAll(loadedMessages);
        _isLoading = false;
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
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

  Future<void> _submitJournal() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    
    setState(() {
      _messages.add({'sender': 'user', 'text': text});
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      // Build history payload from existing messages before adding the new one
      final List<Map<String, String>> history = _messages.map((msg) {
        return {
          'role': msg['sender'] == 'user' ? 'user' : 'assistant',
          'content': msg['text'] as String,
        };
      }).toList();

      final response = await ApiService().submitJournal(_userId, text, history: history);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _messages.add({
          'sender': 'mira',
          'text': response['mira_response'] as String? ?? 'I am here for you.',
          'emotion': response['emotion'] as String?
        });
      });
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _messages.add({
          'sender': 'mira',
          'text': 'I am having trouble connecting right now, but I am still listening. Error: $e',
          'isError': true
        });
      });
      _scrollToBottom();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              itemCount: _messages.length + 1, // +1 for the header
              itemBuilder: (context, index) {
                if (index == 0) return _buildHeader();
                
                final msg = _messages[index - 1];
                if (msg['sender'] == 'user') {
                  return _buildUserMessage(msg['text']);
                } else {
                  return _buildMiraMessage(msg['text'], msg['emotion'], msg['isError'] == true);
                }
              },
            ),
          ),
          _buildInputArea(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRect(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor.withAlpha(240),
            border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.primary),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, '/home');
                }
              },
            ),
            title: const Text('MentalMesh', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(Icons.settings_outlined, color: Theme.of(context).colorScheme.primary),
                onPressed: () {
                  Navigator.pushNamed(context, '/settings');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                gradient: LinearGradient(
                  colors: [Theme.of(context).colorScheme.primary.withAlpha(80), Colors.teal.withAlpha(80)],
                ),
              ),
              child: Icon(Icons.person, size: 48, color: Theme.of(context).colorScheme.primary),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            )
          ],
        ),
        const SizedBox(height: 16),
        const Text('Journaling', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Your safe space for reflection', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildUserMessage(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Padding(
                  padding: EdgeInsets.only(right: 8, bottom: 4),
                  child: Text('You', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(4),
                    ),
                    boxShadow: [BoxShadow(color: Theme.of(context).colorScheme.primary.withAlpha(30), blurRadius: 10, offset: const Offset(0, 4))],
                  ),
                  child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            radius: 16,
            child: const Icon(Icons.person, size: 16, color: Colors.grey),
          )
        ],
      ),
    );
  }

  Widget _buildMiraMessage(String text, String? emotion, bool isError) {
    final primary = Theme.of(context).colorScheme.primary;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: primary.withAlpha(25),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.auto_awesome, size: 16, color: primary),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 8, bottom: 4),
                      child: Text('Mira', style: TextStyle(fontSize: 12, color: primary.withAlpha(200), fontWeight: FontWeight.bold)),
                    ),
                    if (emotion != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                        child: Text(emotion.toUpperCase(), style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.grey)),
                      )
                    ]
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isError ? Colors.red.withAlpha(25) : primary.withAlpha(25),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                      bottomLeft: Radius.circular(4),
                    ),
                  ),
                  child: Text(text, style: TextStyle(color: isError ? Colors.red : Colors.black87, fontSize: 16, height: 1.4)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor.withAlpha(240),
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.primary.withAlpha(25))),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(5), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.withAlpha(50)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(Icons.mood, color: Theme.of(context).colorScheme.primary),
                    onPressed: () async {
                      final RenderBox button = context.findRenderObject() as RenderBox;
                      final RenderBox overlay = Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
                      final RelativeRect position = RelativeRect.fromRect(
                        Rect.fromPoints(
                          button.localToGlobal(const Offset(0, -60), ancestor: overlay),
                          button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
                        ),
                        Offset.zero & overlay.size,
                      );
                      
                      final String? emoji = await showMenu<String>(
                        context: context,
                        position: position,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        items: const [
                          PopupMenuItem(value: '😔', child: Text('😔 Down')),
                          PopupMenuItem(value: '😟', child: Text('😟 Anxious')),
                          PopupMenuItem(value: '😐', child: Text('😐 Neutral')),
                          PopupMenuItem(value: '😊', child: Text('😊 Good')),
                          PopupMenuItem(value: '🤩', child: Text('🤩 Great')),
                        ],
                      );
                      
                      if (emoji != null && mounted) {
                        setState(() {
                          _controller.text = '${_controller.text} $emoji '.trimLeft();
                        });
                      }
                    },
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        hintText: 'How are you feeling right now?',
                        hintStyle: TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                      onSubmitted: (_) => _submitJournal(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Theme.of(context).colorScheme.primary, Colors.deepPurpleAccent],
              ),
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Theme.of(context).colorScheme.primary.withAlpha(80), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: IconButton(
              onPressed: _isLoading ? null : _submitJournal,
              icon: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.send, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
