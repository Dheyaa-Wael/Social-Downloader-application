import 'package:flutter/material.dart';
import 'package:social_downloader/main.dart';

Map tiktokVideo = {
  "url": "",
  "channel": "Tiktok account",
  "title": "video title",
  "duration": "00:00",
  "views": "0",
  "likes": "0",
  "thumbnail": "https://imgs.search.brave.com/D8CjFquzXR9MWJDrmdWhpdmtEMMvXKipiWBlahTow7o/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9jZG4u/cGl4YWJheS5jb20v/cGhvdG8vMjAyMC8w/Ny8xMC8wOC8zOS90/aWt0b2stNTM5MDA1/NV8xMjgwLmpwZw",
};
bool hasInfo = false;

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

Future<void> downloadProgress(Function(double) onReceive) async {
  while (true) {
    final res = await channel.invokeMethod<Map>('getProgress');
    double progress = res!["progress"].toDouble();
    var state = res["status"];
    onReceive(progress);
    if (state["state"] == 'completed' || state["state"] == 'error') break;
    Future.delayed(Duration(milliseconds: 500));
  }
}

void clearVideoInfo(Map tiktokVideo) {
  tiktokVideo["url"] = "";
  tiktokVideo["channel"] = "Tiktok account";
  tiktokVideo["title"] = "video title";
  tiktokVideo["duration"] = "00:00";
  tiktokVideo["views"] = "0";
  tiktokVideo["likes"] = "0";
  tiktokVideo["thumbnail"] = "https://imgs.search.brave.com/D8CjFquzXR9MWJDrmdWhpdmtEMMvXKipiWBlahTow7o/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9jZG4u/cGl4YWJheS5jb20v/cGhvdG8vMjAyMC8w/Ny8xMC8wOC8zOS90/aWt0b2stNTM5MDA1/NV8xMjgwLmpwZw";
  hasInfo = false;
}

class TiktokPage extends StatefulWidget {
  const TiktokPage({super.key});

  @override
  State<TiktokPage> createState() => _TiktokPageState();
}

class _TiktokPageState extends State<TiktokPage> {
  GlobalKey<FormState> formstate = GlobalKey();
  bool downloading = false;
  bool preparing = false;
  bool gettinginfo = false;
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
                  tiktokVideo["url"] = value;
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
                        try {
                          setState(() {
                            gettinginfo = true;
                          });
                          final videoInfo = await channel.invokeMethod<Map>('getContentInfo', {
                            'url': tiktokVideo["url"],
                            'folder': '/storage/emulated/0/Download',
                          });
                          tiktokVideo["channel"] = videoInfo!["channel"];
                          tiktokVideo["title"] = videoInfo["title"];
                          tiktokVideo["duration"] = videoInfo["duration_string"];
                          tiktokVideo["views"] = videoInfo["views"];
                          tiktokVideo["likes"] = videoInfo["likes"];
                          if (videoInfo["thumbnail"] == null) {
                            tiktokVideo["thumbnail"] = "https://imgs.search.brave.com/D8CjFquzXR9MWJDrmdWhpdmtEMMvXKipiWBlahTow7o/rs:fit:500:0:1:0/g:ce/aHR0cHM6Ly9jZG4u/cGl4YWJheS5jb20v/cGhvdG8vMjAyMC8w/Ny8xMC8wOC8zOS90/aWt0b2stNTM5MDA1/NV8xMjgwLmpwZw";
                          } else {
                            tiktokVideo["thumbnail"] = videoInfo["thumbnail"];
                          }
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
                      child: Image.network(tiktokVideo["thumbnail"]),
                    ),
                    Text(
                      "${tiktokVideo["title"]}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktokVideo["channel"]}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktokVideo["duration"]}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktokVideo["views"]} View",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${tiktokVideo["likes"]} Likes",
                      style: TextStyle(fontSize: 22),
                    ),
                    preparing? CircularProgressIndicator()
                        : (!downloading && !preparing && hasInfo)?
                          Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (!downloading && !preparing && hasInfo) ...[
                          MaterialButton(
                            onPressed: () async {
                              try {
                                setState(() {preparing = true;progress = 0;});
                                final download = channel.invokeMethod('downloadVideo', {'resolution': 1440});
                                await Future.wait([
                                  download,
                                  downloadProgress((sp) {
                                    setState(() {
                                      progress = sp;
                                    });
                                  },),
                                ]);
                                setState(() {
                                  preparing = false; 
                                  downloading = true; 
                                });
                                // final message = await saveVideo(path!);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("the video Saved to Downloads"),duration: Duration(seconds: 5),));
                                setState(() {
                                  downloading = false;
                                  clearVideoInfo(tiktokVideo);
                                });
                              } on Exception catch (e) {
                                String msg = "Unexpected error: $e";
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                                }
                                setState(() {
                                  preparing = false;
                                  downloading = false;
                                  progress = 0;
                                  clearVideoInfo(tiktokVideo);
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
                                setState(() {preparing = true;progress = 0;});
                                final download = channel.invokeMethod('downloadAudio');
                                await Future.wait([
                                  download,
                                  downloadProgress((sp) {
                                    setState(() {
                                      progress = sp;
                                    });
                                  },),
                                ]);
                                setState(() { 
                                  preparing = false;
                                  downloading = true; 
                                });
                                // final message = await saveAudio(path!);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("the audio saved to Downloads"),duration: Duration(seconds: 5),));
                                setState(() {
                                  downloading = false;
                                  clearVideoInfo(tiktokVideo);
                                });
                              } on Exception catch (e) {
                                String msg = "Unexpected error: $e";
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                                }
                                setState(() {
                                  preparing = false;
                                  downloading = false;
                                  progress = 0;
                                  clearVideoInfo(tiktokVideo);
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
                    ) : SizedBox(),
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
