import 'package:flutter/material.dart';
import 'video_page.dart';

class SpeechToTextPage extends StatelessWidget {
  const SpeechToTextPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const VideoPage(
      title: 'Speech to Text',
      buttonText: 'Get text',
      icon: "assets/icon/svg/file_text.svg",
      prompt: 'Transcribe all speech in this video in its original language. Write clear paragraphs. Return only the transcript.',
    );
  }
}
