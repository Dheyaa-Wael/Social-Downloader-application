import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:social_downloader/main.dart';
import "package:social_downloader/download_page.dart";

List<DropdownMenuItem<dynamic>> availableResolution = [];
int selectedResolution = 144;
Content youtube = Content();

bool isYoutubeURL(String url) {
  Uri? uri = Uri.tryParse(url.trim());
  try {
    if (uri == null || uri.host.isEmpty || !uri.hasScheme) return false;
    String host = uri.host.toLowerCase();
    if (host == "youtube.com" || host == "www.youtube.com" || host == "youtu.be" || host == "m.youtube.com") return true;
    return false;
  } catch(e) {
    return false;
  }
}

class YoutubePage extends StatefulWidget {
  const YoutubePage({super.key});

  @override
  State<YoutubePage> createState() => _YoutubePageState();
}

class _YoutubePageState extends State<YoutubePage> {
  GlobalKey<FormState> formstate = GlobalKey();
  bool downloading = false;
  double progress = 0;
  bool gettinginfo = false;
  bool hasInfo = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10,),
          child: Row(
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: SvgPicture.asset(
                  "assets/icon/svg/arrow_left.svg",
                  height: 24,
                  width: 24,
                  colorFilter: ColorFilter.mode(getAppColor(appColors[appTheme]["text_primary"])!, BlendMode.srcIn),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SvgPicture.asset(
                  "assets/images/brand-logos/youtube.svg",
                  height: 28,
                  width: 28,
                ),
              ),
              Text(
                "YouTube Page",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight(700),
                  color: getAppColor(appColors[appTheme]["text_primary"])
                ),
              )
            ],
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: ListView(),
      ),
    );
  }
}
