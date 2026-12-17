import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'gemini_service.dart';

/// Shared layout for the four AI pages.
class VideoPage extends StatefulWidget {
  const VideoPage({
    super.key,
    required this.title,
    required this.buttonText,
    required this.icon,
    required this.prompt,
    this.needsQuestion = false,
    this.textDirection = TextDirection.ltr,
  });

  final String title;
  final String buttonText;
  final IconData icon;
  final String prompt;
  final bool needsQuestion;
  final TextDirection textDirection;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  final _url = TextEditingController();
  final _question = TextEditingController();
  String _result = '';
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _url.dispose();
    _question.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final question = _question.text.trim();

    String? problem;
    if (GeminiService.videoId(_url.text) == null) {
      problem = 'Enter a valid YouTube video URL.';
    } else if (widget.needsQuestion && question.isEmpty) {
      problem = 'Write your question about the video.';
    }
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _result = '';
    });

    try {
      final prompt = widget.needsQuestion
          ? '${widget.prompt}\n\nQuestion: $question'
          : widget.prompt;
      final text = await GeminiService.ask(_url.text, prompt);
      if (mounted) setState(() => _result = text);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Turns "## " into headings and "- " into bullets.
  Widget _line(String line) {
    var text = line.replaceAll('**', '').trim();
    var style = const TextStyle(fontSize: 17, height: 1.5);
    if (text.startsWith('#')) {
      text = text.replaceFirst(RegExp(r'^#+\s*'), '');
      style = const TextStyle(fontSize: 21, fontWeight: FontWeight.bold);
    } else if (text.startsWith('- ') || text.startsWith('* ')) {
      text = '•  ${text.substring(2)}';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text(text, style: style),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontSize: 25)),
        backgroundColor: Colors.amberAccent,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(widget.icon, size: 80),
          const SizedBox(height: 20),
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(
              labelText: 'YouTube video URL',
              prefixIcon: Icon(Icons.link),
              border: OutlineInputBorder(),
            ),
          ),
          if (widget.needsQuestion) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _question,
              minLines: 1,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Your question',
                prefixIcon: Icon(Icons.help_outline),
                border: OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 15),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.amberAccent,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.all(15),
            ),
            onPressed: _loading ? null : _submit,
            child: Text(widget.buttonText, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(height: 20),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (_result.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: 'Copy',
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _result));
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Copied')));
                        },
                      ),
                    ),
                    Directionality(
                      textDirection: RegExp(r'^[^A-Za-z]*[\u0600-\u06FF]').hasMatch(_result)
                          ? TextDirection.rtl
                          : widget.textDirection,
                      child: SelectionArea(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _result.split('\n').map(_line).toList(),
                        ),
                      ),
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
