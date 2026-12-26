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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("TikTok Page", style: TextStyle(fontSize: 25,color: Color.fromARGB(255,254,40,88),)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: ListView(
          children: [
            SizedBox(height: 30),
            Form(
              key: formstate,
              child: TextFormField(
                validator: (value) {
                  if (value!.trim().isEmpty) {
                    return "the field is empty";
                  } else if (!isTiktokURL(value)) {
                    return "Enter valid TikTok Link";
                  }
                  return null;
                },
                onSaved: (value) {
                  tiktok.url = value;
                },
                decoration: InputDecoration(
                  label: Text("tiktok URL"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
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
                            'url': tiktok.url,
                            'folder': '/storage/emulated/0/Download',
                          });
                          tiktok.setContentInfo(videoInfo);
                          setState(() {
                            gettinginfo = false;
                            hasInfo = true;
                          });
                        } on Exception catch (e) {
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
                      child: hasInfo?  Image.network(tiktok.thumbnail!) : Image.asset(tiktok.thumbnail!),
                    ),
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
                                setState(() {downloading = true;progress = 0;});
                                final downloadFuture = channel.invokeMethod('downloadVideo', {'resolution': 1440});
                                final results = await Future.wait([
                                  downloadFuture,
                                  tiktok.downloadProgress((sp) {
                                    setState(() {
                                      progress = sp;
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
                                });
                              } on Exception catch (e) {
                                String msg = "Unexpected error: $e";
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                                }
                                setState(() {
                                  hasInfo = false;
                                  downloading = false;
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
                                setState(() {downloading = true;progress = 0;});
                                final downloadFuture = channel.invokeMethod('downloadAudio');
                                final results = await Future.wait([
                                  downloadFuture,
                                  tiktok.downloadProgress((sp) {
                                    setState(() {
                                      progress = sp;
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
                                });
                              } on Exception catch (e) {
                                String msg = "Unexpected error: $e";
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                                }
                                setState(() {
                                  hasInfo = false;
                                  downloading = false;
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
