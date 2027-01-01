import 'package:flutter/material.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'video_page.dart';

class SummaryPage extends StatelessWidget {
  const SummaryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return VideoPage(
      title: S.of(context).Summary,
      buttonText: S.of(context).Summarize,
      icon: "assets/icon/svg/text_align_start.svg",
      prompt: 'Summarize this video in Arabic. Use "## " headings for: overview, main points in order, and conclusion. Use "- " bullets for the points. No tables.',
    );
  }
}
