import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:social_downloader/download_page.dart';
import 'package:social_downloader/main.dart';

Content instagram = Content();

bool isInstagramURL(String url) {
  Uri? uri = Uri.tryParse(url.trim());
  try {
    if (uri == null || uri.host.isEmpty || !uri.hasScheme) return false;
    String host = uri.host.toLowerCase();
    if (host == "instagram.com" ||
        host == "m.instagram.com" ||
        host == "www.instagram.com" ||
        host == "instagr.am" ||
        host == "instagr.in") {return true;}
    return false;
  } catch (e) {
    return false;
  }
}

class InstagramPage extends StatefulWidget {
  const InstagramPage({super.key});

  @override
  State<InstagramPage> createState() => _InstagramPageState();
}

class _InstagramPageState extends State<InstagramPage> {
  GlobalKey<FormState> formstate = GlobalKey();
  bool downloading = false;
  bool gettinginfo = false;
  bool hasInfo = false;
  double progress = 0;
  double total = 0;
  double downloaded= 0;

  @override
  void dispose() {
    instagram.clearContentInfo();
    hasInfo = false;
    total = 0;
    downloaded = 0;
    progress = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PageAppBar(
        pageIcon: "assets/images/brand-logos/instagram.svg",
        pageName: "Instagram Page",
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
                  content: instagram,
                  isValid: isInstagramURL,
                  label: "Instagram URL",
                ),
              ),
            ),
            SizedBox(height: 30),
            gettinginfo
                ? LinearProgressIndicator()
                : MaterialButton(
                    onPressed: () async {
                      if (formstate.currentState!.validate()) {
                        formstate.currentState!.save();
                        FocusScope.of(context).unfocus();
                        try {
                          setState(() {
                            gettinginfo = true;
                          });
                          final videoInfo = await channel.invokeMethod<Map>('getContentInfo', {
                            'url': instagram.url,
                            'folder': '/storage/emulated/0/Download',
                          });
                          instagram.setContentInfo(videoInfo);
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
                    color: const Color.fromARGB(255, 131, 58, 180),
                    textColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(10),
                    ),
                    child: Text("Send URL"),
                  ),
            SizedBox(height: 50),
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
                    ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(10),
                      child: hasInfo?  Image.network(instagram.thumbnail!) : Image.asset(instagram.thumbnail!),
                    ),
                    Text(
                      "${instagram.title}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagram.contentChannel}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagram.duration}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagram.views} Views",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagram.likes} Likes",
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
                                  instagram.downloadProgress((t,d,p) {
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
                                  total = 0;
                                  downloaded = 0;
                                  progress = 0;
                                  instagram.clearContentInfo();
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
                                  instagram.clearContentInfo();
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
                                  instagram.downloadProgress((t,d,p) {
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
                                  total = 0;
                                  downloaded = 0;
                                  progress = 0;
                                  instagram.clearContentInfo();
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
                                  instagram.clearContentInfo();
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
                      LinearProgressIndicator(value: progress),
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
