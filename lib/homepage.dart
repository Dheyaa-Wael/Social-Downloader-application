import 'package:flutter/material.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'package:social_downloader/instagram_page.dart';
import 'package:social_downloader/tiktok_page.dart';
import 'package:social_downloader/main.dart';
import 'settings_page.dart';
import 'youtube_page.dart';
import 'speech_to_text_page.dart';
import 'translate_page.dart';
import 'summary_page.dart';
import 'ask_page.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            textDirection: TextDirection.ltr,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                textDirection: TextDirection.ltr,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0, 0, 10, 0),
                    child: ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(11),
                      child: Image.asset("assets/icon/icon-base.png",width: 40,height: 40,),
                    ),
                  ),
                  Text(
                    'Social Downloader',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight(700),
                      color: getAppColor(colors["text_primary"]!)
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: SvgPicture.asset("assets/icon/svg/download.svg",height: 20,width: 20,colorFilter: ColorFilter.mode(getAppColor(appColors["brand"]["primary"])!, BlendMode.srcIn),),
                  )
                ],
              ),
              Card(
                clipBehavior: Clip.antiAlias,
                color: getAppColor(colors["surface_card"]),
                shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: getAppColor(colors["border"])!,
                  width: 1,
                )
              ),
                child: InkWell(
                  splashColor: getAppColor(colors["border"]),
                  hoverColor: getAppColor(colors["border"]),
                  highlightColor: getAppColor(colors["border"]),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => SettingsPage(),));
                  },
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Center(
                      child: SvgPicture.asset(
                        "assets/icon/svg/settings.svg",
                        width: 20,
                        height: 20,
                        colorFilter: ColorFilter.mode(getAppColor(colors["text_primary"])!, BlendMode.srcIn),
                      )
                    )
                  ),
                )
              )
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0,32,0,8),
              child: Text(
                S.of(context).SupportedPlatforms,
                style: TextStyle(
                  fontSize: isArabic()? 18 : 14,
                  fontWeight: isArabic()? FontWeight(500) : FontWeight(700),
                  color: getAppColor(colors["text_secondary"])
                ),
              ),
            ),
            Row(
              spacing: 6,
              children: [
                Expanded(child: PlatformCard(
                  platformName: S.of(context).YouTube,
                  brandLogo: "assets/images/brand-logos/youtube.svg",
                  platformPage: YoutubePage(),
                )),
                Expanded(child: PlatformCard(
                  platformName: S.of(context).TikTok,
                  brandLogo: appTheme == "light"? "assets/images/brand-logos/tiktok_for_light_mode.svg" : "assets/images/brand-logos/tiktok_for_dark_mode.svg",
                  platformPage: TiktokPage(),
                )),
                Expanded(child: PlatformCard(
                  platformName: S.of(context).Instagram,
                  brandLogo: "assets/images/brand-logos/instagram.svg",
                  platformPage: InstagramPage(),
                )),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0,24,0,8),
              child: Text(
                S.of(context).AITools,
                style: TextStyle(
                  fontSize: isArabic()? 18 : 14,
                  fontWeight: isArabic()? FontWeight(500) : FontWeight(700),
                  color: getAppColor(colors["text_secondary"])
                ),
              ),
            ),
            Column(
              spacing: 6,
              children: [
                AiToolCard(toolName: S.of(context).SpeechtoText, toolIcon: "assets/icon/svg/file_text.svg",toolPage: SpeechToTextPage(),),
                AiToolCard(toolName: S.of(context).Translate, toolIcon: "assets/icon/svg/languages.svg",toolPage: TranslatePage(),),
                AiToolCard(toolName: S.of(context).Summary, toolIcon: "assets/icon/svg/text_align_start.svg",toolPage: SummaryPage(),),
                AiToolCard(toolName: S.of(context).Ask, toolIcon: "assets/icon/svg/message_square.svg",toolPage: AskPage(),),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class PlatformCard extends StatelessWidget{
  const PlatformCard({
    super.key, 
    required this.platformName, 
    required this.brandLogo,
    required this.platformPage,
  });

  final String brandLogo;
  final String platformName;
  final Widget platformPage;

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      color: getAppColor(colors["surface_card"]),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: getAppColor(colors["border"])!)
      ),
      child: InkWell(
        splashColor: getAppColor(colors["border"]),
        hoverColor: getAppColor(colors["border"]),
        highlightColor: getAppColor(colors["border"]),
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => platformPage,));
        },
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(0, 32, 0, 20),
              child: SvgPicture.asset(
                brandLogo,
                width: 44,
                height: 44,
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(0, 0, 0, 28),
              child: Text(
                platformName,
                style: TextStyle(
                  fontSize: isArabic()? 18 : 14,
                  fontWeight: isArabic()? FontWeight(400) : FontWeight(600),
                  color: getAppColor(colors["text_primary"])
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class AiToolCard extends StatelessWidget {
  const AiToolCard({
    super.key,
    required this.toolName,
    required this.toolIcon,
    required this.toolPage,
  });


  final String toolIcon;
  final String toolName;
  final Widget toolPage;

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: getAppColor(colors["border"])!,width: 1)
      ),
      color: getAppColor(colors["surface_card"]),
      child: InkWell(
        splashColor: getAppColor(colors["border"]),
        hoverColor: getAppColor(colors["border"]),
        highlightColor: getAppColor(colors["border"]),
        onTap: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (context) => toolPage,));
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 20),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: getAppColor(colors["accent_tint"]),
                    child: SizedBox(
                      height: 40,
                      width: 40,
                      child: Center(
                        child: SvgPicture.asset(
                          toolIcon,
                          height: 20,
                          width: 20,
                          colorFilter: ColorFilter.mode(getAppColor(appColors["brand"]["primary"])!, BlendMode.srcIn),
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  toolName,
                  style: TextStyle(
                    fontSize: isArabic()? 20 : 16,
                    fontWeight: isArabic()? FontWeight(400) : FontWeight(600),
                    color: getAppColor(colors["text_primary"]) 
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child:isArabic()? Transform.flip(
                flipX: true,
                child: SvgPicture.asset(
                  "assets/icon/svg/chevron_right.svg",
                  height: 24,
                  width: 24,
                  colorFilter: ColorFilter.mode(getAppColor(colors["text_primary"])!, BlendMode.srcIn),
                ),
              ) : SvgPicture.asset(
                "assets/icon/svg/chevron_right.svg",
                height: 24,
                width: 24,
                colorFilter: ColorFilter.mode(getAppColor(colors["text_primary"])!, BlendMode.srcIn),
              ),
            )
          ],
        ),
      ),
    );
  }
  
}