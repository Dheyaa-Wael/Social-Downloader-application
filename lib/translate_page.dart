import 'package:flutter/material.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'video_page.dart';

class TranslatePage extends StatelessWidget {
  const TranslatePage({super.key});

  @override
  Widget build(BuildContext context) {
    return VideoPage(
      title: S.of(context).Translate,
      buttonText: S.of(context).TranslateArabic,
      icon: "assets/icon/svg/languages.svg",
      prompt: 'Translate all speech in this video into Arabic. Write clear paragraphs. Return only the Arabic translation.',
      textDirection: TextDirection.rtl,
    );
  }
}
