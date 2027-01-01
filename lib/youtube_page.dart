import 'package:flutter/material.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'package:social_downloader/main.dart';
import "package:social_downloader/download_page.dart";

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
  double total = 0;
  double downloaded = 0;
  bool gettinginfo = false;
  bool hasInfo = false;

  @override
  void dispose() {
    selectedResolution = 144;
    youtube.clearContentInfo();
    hasInfo = false;
    total = 0;
    downloaded = 0;
    progress = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Scaffold(
      appBar: PageAppBar(
        pageIcon: "assets/images/brand-logos/youtube.svg",
        pageName: S.of(context).YouTube
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Form(
                key: formstate,
                child: ContentField(
                  content: youtube,
                  isValid: isYoutubeURL,
                  label: S.of(context).LabelURL(S.of(context).YouTube),
                ),
              ),
            ),
            InkWell(
              onTap: () async {
                if (formstate.currentState!.validate()) {
                  formstate.currentState!.save();
                  FocusScope.of(context).unfocus();
                  try {
                    setState(() {gettinginfo = true;});
                    final videoInfo = await channel.invokeMethod<Map>('getContentInfo', {
                      'url': youtube.url,
                      'folder': '/storage/emulated/0/Download',
                    });
                    youtube.setContentInfo(videoInfo);
                    setState(() {
                      gettinginfo = false;
                      hasInfo = true;
                    });
                  } on Exception catch (e) {
                    String msg = "Unexpected error: $e";
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                    }
                  }
                  setState(() { gettinginfo = false;});
                }
                else {
                  print("invalid");
                }
              },
              child: ContentButton(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child:gettinginfo? ProgressSpinner(
                label: S.of(context).GettingInfo, 
                color: getAppColor(appColors["platform_brand"]["youtube"])!,
                secondcolor: (appTheme == "dark")? getAppColor(appColors["light"]["surface_card"]) : getAppColor(appColors["dark"]["surface_card"])!,
                thirdcolor: (appTheme == "dark")? getAppColor(appColors["dark"]["surface_card"]) : getAppColor(appColors["dark"]["surface_card"])!,
              ) 
              : hasInfo? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  YoutubeVideoCard(
                    content: youtube,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(0,12,0,0),
                    child: Text(
                      S.of(context).SelectResolution,
                      style: TextStyle(
                        fontSize: isArabic()? 18 : 14,
                        fontWeight: isArabic()? FontWeight(500) : FontWeight(700),
                        color: getAppColor(colors["text_secondary"])
                      ),
                    ),
                  ),
                  Card(
                    shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: getAppColor(colors["border"])!,
                      width: 1,
                    )
                  ),
                  color: getAppColor(colors["surface_card"]),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        children: [
                          ResolutionsRadio(
                            label: "144p", 
                            available: youtube.formats["144"], 
                            selected: (selectedResolution == 144), 
                            value: 144,
                            groupValue: selectedResolution,
                            size: youtube.sizes["144_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                          ResolutionsRadio(
                            label: "240p", 
                            available: youtube.formats["240"], 
                            selected: (selectedResolution == 240), 
                            value: 240,
                            groupValue: selectedResolution,
                            size: youtube.sizes["240_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                          ResolutionsRadio(
                            label: "360p", 
                            available: youtube.formats["360"], 
                            selected: (selectedResolution == 360), 
                            value: 360,
                            groupValue: selectedResolution,
                            size: youtube.sizes["360_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                          ResolutionsRadio(
                            label: "480p", 
                            available: youtube.formats["480"], 
                            selected: (selectedResolution == 480), 
                            value: 480,
                            groupValue: selectedResolution,
                            size: youtube.sizes["480_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                          ResolutionsRadio(
                            label: "720p", 
                            available: youtube.formats["720"], 
                            selected: (selectedResolution == 720), 
                            value: 720,
                            groupValue: selectedResolution,
                            size: youtube.sizes["720_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                          ResolutionsRadio(
                            label: "1080p", 
                            available: youtube.formats["1080"], 
                            selected: (selectedResolution == 1080), 
                            value: 1080,
                            groupValue: selectedResolution,
                            size: youtube.sizes["1080_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                          ResolutionsRadio(
                            label: "1440p", 
                            available: youtube.formats["1440"], 
                            selected: (selectedResolution == 1440), 
                            value: 1440,
                            groupValue: selectedResolution,
                            size: youtube.sizes["1440_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                          ResolutionsRadio(
                            label: "2160p", 
                            available: youtube.formats["2160"], 
                            selected: (selectedResolution == 2160), 
                            value: 2160,
                            groupValue: selectedResolution,
                            size: youtube.sizes["2160_size"], 
                            onChanged: (value) {
                              setState(() {
                                selectedResolution = value!;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: downloading? DownloadProgressBar(
                      progress: progress, 
                      total: total, 
                      downloaded: downloaded,
                    ) 
                    : Column(
                      spacing: 12,
                      children: [
                        InkWell(
                          onTap: () async {
                            try{
                              setState(() {
                                downloading = true;
                                total = 0;
                                downloaded = 0;
                                progress = 0;
                              });
                              final downloadFuture = channel.invokeMethod('downloadVideo', {'resolution': selectedResolution});
                              final results = await Future.wait([
                                downloadFuture,
                                youtube.downloadProgress((t,d,p) {
                                  setState(() {
                                    total = t;
                                    downloaded = d;
                                    progress = p;
                                  });
                                },),
                              ]);
                              final download = results[0] as Map?;
                              final filePath = download?['file_path'] as String?;
                              await channel.invokeMethod('scanMedia',{'path': filePath},);
                              // final message = await saveVideo(path!);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).VideoDownloaded),duration: Duration(seconds: 5),));
                              setState(() {
                                hasInfo = false;
                                downloading = false;
                                youtube.clearContentInfo();
                                total = 0;
                                downloaded = 0;
                                progress = 0;
                              });
                            } on Exception catch (e) {
                              String msg = "Unexpected error: $e";
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                              }
                              setState(() {
                                hasInfo = false;
                                downloading = false;
                                total = 0;
                                downloaded = 0;
                                progress = 0;
                                youtube.clearContentInfo();
                              });
                            }
                          },
                          child: DownloadVideoButton()
                        ),
                        InkWell(
                          onTap: () async {
                            try {
                              setState(() {
                                downloading = true;
                                total = 0;
                                downloaded = 0;
                                progress = 0;
                              });
                              final downloadFuture = channel.invokeMethod('downloadAudio');
                              final results = await Future.wait([
                                downloadFuture,
                                youtube.downloadProgress((t,d,p) {
                                  setState(() {
                                    total = t;
                                    downloaded = d;
                                    progress = p;
                                  });
                                },),
                              ]);
                              final download = results[0] as Map?;
                              final filePath = download?['file_path'] as String?;
                              await channel.invokeMethod('scanMedia',{'path': filePath},);
                              // final message = await saveAudio(path!);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(S.of(context).AudioDownloaded),duration: Duration(seconds: 5),));
                              setState(() {
                                downloading = false;
                                hasInfo = false;
                                youtube.clearContentInfo();
                                total = 0;
                                downloaded = 0;
                                progress = 0;
                              });
                            } on Exception catch (e) {
                              String msg = "Unexpected error: $e";
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                              }
                              setState(() {
                                downloading = false;
                                total = 0;
                                downloaded = 0;
                                progress = 0;
                                hasInfo = false;
                                youtube.clearContentInfo();
                              });
                            }
                          },
                          child: DownloadAudioButton(),
                        )
                      ],
                    ) 
                  )
                ],
              ) 
              : EmptyState(platform: S.of(context).YouTube)
            ),
          ],
        ),
      ),
    );
  }
}