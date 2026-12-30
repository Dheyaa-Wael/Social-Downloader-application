import 'package:flutter/material.dart';
import 'package:social_downloader/main.dart';
import 'package:social_downloader/download_page.dart';

Content tiktok = Content();

bool isTiktokURL(String url) {
  Uri? uri = Uri.tryParse(url.trim());
  try {
    if (uri == null || uri.host.isEmpty || !uri.hasScheme) return false;
    String host = uri.host.toLowerCase();
    if (host == "tiktok.com" ||
        host == "tiktokv.com" ||
        host == "www.tiktok.com" ||
        host == "vt.tiktok.com" ||
        host == "vm.tiktok.com" ||
        host == "m.Tiktok.com") {return true;}
    return false;
  } catch (e) {
    return false;
  }
}

class TiktokPage extends StatefulWidget {
  const TiktokPage({super.key});

  @override
  State<TiktokPage> createState() => _TiktokPageState();
}

class _TiktokPageState extends State<TiktokPage> {
  GlobalKey<FormState> formstate = GlobalKey();
  bool downloading = false;
  bool gettinginfo = false;
  bool hasInfo = false;
  double progress = 0;
  double total = 0;
  double downloaded = 0;

  @override
  void dispose() {
    tiktok.clearContentInfo();
    hasInfo = false;
    progress = 0;
    total = 0;
    downloaded = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: PageAppBar(
        pageIcon: (appTheme == "light")? "assets/images/brand-logos/tiktok_for_light_mode.svg" : "assets/images/brand-logos/tiktok_for_dark_mode.svg",
        pageName: "TikTok Page",
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Form(
                key: formstate,
                child: ContentField(
                  content: tiktok,
                  isValid: isTiktokURL,
                  label: "TikTok URL",
                ),
              ),
            ),
            SizedBox(height: 30),
            gettinginfo
                ? LinearProgressIndicator()
                : MaterialButton(
                    onPressed: () async {
                      if (formstate.currentState!.validate()) {
                        setState(() {});
                        formstate.currentState!.save();
                        FocusScope.of(context).unfocus();
                        try {
                          setState(() {
                            gettinginfo = true;
                          });
                          final videoInfo = await channel.invokeMethod<Map>('getContentInfo', {
                            'url': tiktok.url,
                            'folder': '/storage/emulated/0/Download',
                          });
                          tiktok.setContentInfo(videoInfo);
                          setState(() {
                            gettinginfo = false;
                            hasInfo = true;
                          });
                        } on Exception catch (e) {
                            hasInfo = false;
                            String msg;
                            msg = "Unexpected error: $e";
                            if (mounted) {
                              ScaffoldMessenger.of(context,).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                            }
                          }
                          setState(() {
                            gettinginfo = false;
                          });
                      } else {
                        print("invalid");
                      }
                    },
                    height: 40,
                    color: Colors.black,
                    textColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(10),
                    ),
                    child: Text("Send URL",style: TextStyle(color: Color.fromARGB(255,254,40,88)),),
                  ),
            SizedBox(height: 50),
            ShortVideoCard(content: tiktok),
            ProgressSpinner(
              label: "Getting TikTok Content Information...",
              color: (appTheme == "light")? Colors.black : Colors.white,
              secondcolor: getAppColor(appColors["platform_brand"]["tiktok_cyan"])!,
              thirdcolor: getAppColor(appColors["platform_brand"]["tiktok_red"])!,
            ),
            Container(
              width: double.infinity,
              height: 1100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color.fromARGB(255, 220, 217, 217),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${tiktok.title}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktok.contentChannel}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktok.duration}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktok.views} View",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktok.likes} Likes",
                      style: TextStyle(fontSize: 22),
                    ),
                    downloading? SizedBox() : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (!downloading && hasInfo) ...[
                          MaterialButton(
                            onPressed: () async {
                              try {
                                setState(() {
                                  downloading = true;
                                  total = 0;
                                  downloaded = 0;
                                  progress = 0;
                                });
                                final downloadFuture = channel.invokeMethod('downloadVideo', {'resolution': 1440});
                                final results = await Future.wait([
                                  downloadFuture,
                                  tiktok.downloadProgress((t,d,p) {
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
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("the video Saved to Downloads"),duration: Duration(seconds: 5),));
                                setState(() {
                                  hasInfo = false;
                                  downloading = false;
                                  tiktok.clearContentInfo();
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
                                  tiktok.clearContentInfo();
                                });
                              }
                            },
                            height: 40,
                            color: Colors.red,
                            textColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(10)),
                            child: Text("Download Video"),
                          ),
                          MaterialButton(
                            onPressed: () async {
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
                                  tiktok.downloadProgress((t,d,p) {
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
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("the audio saved to Downloads"),duration: Duration(seconds: 5),));
                                setState(() {
                                  hasInfo = false;
                                  downloading = false;
                                  tiktok.clearContentInfo();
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
                                  tiktok.clearContentInfo();
                                });
                              }
                            },
                            height: 40,
                            color: Colors.blue,
                            textColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(10)),
                            child: Text("Download Audio"),
                          ),
                        ]
                      ],
                    ),
                    SizedBox(height: 10),
                    if (downloading) ...[
                      LinearProgressIndicator(value: progress,),
                      Text('${(progress * 100).toStringAsFixed(0)}%'),
                    ],
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
