import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:social_downloader/main.dart';
import 'package:social_downloader/tiktok_page.dart';

Map instagramVideo = {
  "url": "",
  "channel": "instagram account",
  "title": "video title",
  "duration": "00:00",
  "views": "0",
  "likes": "0",
  "thumbnail": "https://imgs.search.brave.com/YTk2Sc8gr8_1nZY14fHzp8O_wakDNGyZZoQ0Spllcbo/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMucGV4ZWxzLmNv/bS9waG90b3MvNTc0/OTc1Ny9wZXhlbHMt/cGhvdG8tNTc0OTc1/Ny5qcGVnP2NzPXRp/bnlzcmdiJmRwcj0x/Jnc9NTAw",
};
bool hasInfo = false;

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

void clearVideoInfo(Map instagramVideo) {
  instagramVideo["url"] = "";
  instagramVideo["channel"] = "instagram account";
  instagramVideo["title"] = "video title";
  instagramVideo["duration"] = "00:00";
  instagramVideo["views"] = "0";
  instagramVideo["likes"] = "0";
  instagramVideo["thumbnail"] = "https://imgs.search.brave.com/YTk2Sc8gr8_1nZY14fHzp8O_wakDNGyZZoQ0Spllcbo/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMucGV4ZWxzLmNv/bS9waG90b3MvNTc0/OTc1Ny9wZXhlbHMt/cGhvdG8tNTc0OTc1/Ny5qcGVnP2NzPXRp/bnlzcmdiJmRwcj0x/Jnc9NTAw";
  hasInfo = false;
}

class InstagramPage extends StatefulWidget {
  const InstagramPage({super.key});

  @override
  State<InstagramPage> createState() => _InstagramPageState();
}

class _InstagramPageState extends State<InstagramPage> {
  GlobalKey<FormState> formstate = GlobalKey();
  bool downloading = false;
  bool preparing = false;
  bool gettinginfo = false;
  double progress = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Instagram Page", style: GoogleFonts.syne(fontSize: 25,color: Colors.white),),
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.white),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
              Color(0xFFf9ce34),
              Color(0xFFee2a7b),
              Color(0xFF6228d7),
              ],
            ),
          ),
        ),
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
                  } else if (!isInstagramURL(value)) {
                    return "Enter valid Instagram Link";
                  }
                  return null;
                },
                onSaved: (value) {
                  instagramVideo["url"] = value;
                },
                decoration: InputDecoration(
                  label: Text("instagram URL"),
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
                            'url': instagramVideo["url"],
                            'folder': '/storage/emulated/0/Download',
                          });
                          instagramVideo["channel"] = videoInfo!["channel"];
                          instagramVideo["title"] = videoInfo["title"];
                          instagramVideo["duration"] = videoInfo["duration_string"];
                          instagramVideo["views"] = videoInfo["views"];
                          instagramVideo["likes"] = videoInfo["likes"];
                          if (videoInfo["thumbnail"] == null) {
                            instagramVideo["thumbnail"] = "https://imgs.search.brave.com/YTk2Sc8gr8_1nZY14fHzp8O_wakDNGyZZoQ0Spllcbo/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly9pbWFn/ZXMucGV4ZWxzLmNv/bS9waG90b3MvNTc0/OTc1Ny9wZXhlbHMt/cGhvdG8tNTc0OTc1/Ny5qcGVnP2NzPXRp/bnlzcmdiJmRwcj0x/Jnc9NTAw";
                          } else {
                            instagramVideo["thumbnail"] = videoInfo["thumbnail"];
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
                      child: Image.network(instagramVideo["thumbnail"]),
                    ),
                    Text(
                      "${instagramVideo["title"]}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagramVideo["channel"]}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagramVideo["duration"]}",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagramVideo["views"]} Views",
                      style: TextStyle(fontSize: 22),
                    ),
                    Text(
                      "${instagramVideo["likes"]} Likes",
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
                                  clearVideoInfo(instagramVideo);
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
                                  clearVideoInfo(instagramVideo);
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
                                  clearVideoInfo(instagramVideo);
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
