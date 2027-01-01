import 'package:flutter/material.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'video_page.dart';

class AskPage extends StatelessWidget {
  const AskPage({super.key});

  @override
  Widget build(BuildContext context) {
    return VideoPage(
      title: S.of(context).Ask,
      buttonText: S.of(context).Ask,
      icon: "assets/icon/svg/message_square.svg",
      prompt: 'Answer the question using only this video. Reply in the language of the question. If the video does not contain the answer, say so.',
      needsQuestion: true,
    );
  }
}
