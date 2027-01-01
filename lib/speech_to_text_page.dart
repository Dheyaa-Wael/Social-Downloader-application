import 'package:flutter/material.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'video_page.dart';

class SpeechToTextPage extends StatelessWidget {
  const SpeechToTextPage({super.key});

  @override
  Widget build(BuildContext context) {
    return VideoPage(
      title: S.of(context).SpeechtoText,
      buttonText: S.of(context).Gettext,
      icon: "assets/icon/svg/file_text.svg",
      prompt: 'Transcribe all speech in this video in its original language. Write clear paragraphs. Return only the transcript.',
    );
  }
}
