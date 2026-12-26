import 'package:flutter/material.dart';
import 'video_page.dart';

class TranslatePage extends StatelessWidget {
  const TranslatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const VideoPage(
      title: 'Translate',
      buttonText: 'Translate to Arabic',
      icon: "assets/icon/svg/languages.svg",
      prompt: 'Translate all speech in this video into Arabic. Write clear paragraphs. Return only the Arabic translation.',
      textDirection: TextDirection.rtl,
    );
  }
}
