import 'package:flutter/material.dart';
import 'package:social_downloader/main.dart';

Map youtubeVideo = {
  "url" : "",
  "channel" : "youtube channel",
  "title" : "video title",
  "duration" : "00:00",
  "views" : "0",
  "likes" : "0",
  "thumbnail" : "https://imgs.search.brave.com/h-EqhIljG8_RZjWto2cCXHy449iMQ5HFvwrLsZIBn04/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly93d3cu/YW5pbWF0cm9uLmNv/bS9ibG9nL3dwLWNv/bnRlbnQvdXBsb2Fk/cy8yMDIzLzAzL0Jl/c3QtWW91VHViZS1Q/cm9maWxlLVBpY3R1/cmUtdGl0bGUtaW1h/Z2UtMTAyNHg2ODMu/anBn",
};
bool hasInfo = false;
Map<String,dynamic> formats = {
    "2160" : false,
    "1440" : false,
    "1080" : false,
    "720" : false,
    "480" : false,
    "360" : false,
    "240" : false,
    "144" : false,
  };
List<DropdownMenuItem<dynamic>> resolution = [
  DropdownMenuItem(value: 144,child: Text("144p"),),
  DropdownMenuItem(value: 240,child: Text("240p"),),
  DropdownMenuItem(value: 360,child: Text("360p"),),
  DropdownMenuItem(value: 480,child: Text("480p"),),
  DropdownMenuItem(value: 720,child: Text("720p"),),
  DropdownMenuItem(value: 1080,child: Text("1080p"),),
  DropdownMenuItem(value: 1440,child: Text("1440p"),),
  DropdownMenuItem(value: 2160,child: Text("2160p"),),
];
List<DropdownMenuItem<dynamic>> availableResolution = [];
int selectedResolution = 144;
Map downloadState = {
  "downloaded" : false,
  "state": "idle",
  "message": "No download in progress.",
};
Map videoSizes = {
    "2160_size" : "0",
    "1440_size" : "0",
    "1080_size" : "0",
    "720_size" : "0",
    "480_size" : "0",
    "360_size" : "0",
    "240_size" : "0",
    "144_size" : "0",
};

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

void clearVideoInfo(Map youtubeVideo) {
  youtubeVideo["url"] = "";
  youtubeVideo["channel"] = "youtube channel";
  youtubeVideo["title"] = "video title";
  youtubeVideo["duration"] = "00:00";
  youtubeVideo["views"] = "0";
  youtubeVideo["likes"] = "0";
  youtubeVideo["thumbnail"] = "https://imgs.search.brave.com/h-EqhIljG8_RZjWto2cCXHy449iMQ5HFvwrLsZIBn04/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly93d3cu/YW5pbWF0cm9uLmNv/bS9ibG9nL3dwLWNv/bnRlbnQvdXBsb2Fk/cy8yMDIzLzAzL0Jl/c3QtWW91VHViZS1Q/cm9maWxlLVBpY3R1/cmUtdGl0bGUtaW1h/Z2UtMTAyNHg2ODMu/anBn";
  formats = {
    "2160" : false,
    "1440" : false,
    "1080" : false,
    "720" : false,
    "480" : false,
    "360" : false,
    "240" : false,
    "144" : false,
  };
  videoSizes = {
    "2160_size" : "0",
    "1440_size" : "0",
    "1080_size" : "0",
    "720_size" : "0",
    "480_size" : "0",
    "360_size" : "0",
    "240_size" : "0",
    "144_size" : "0",
  };
  hasInfo = false;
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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("YouTube Page", style: TextStyle(fontSize: 25,color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 255, 0, 0),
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
                  }
                  else if(!isYoutubeURL(value)) {
                    return "Enter valid YouTube Link";
                  }
                  return null;
                },
                onSaved: (value) {
                  youtubeVideo["url"] = value;
                },
                decoration: InputDecoration(
                  label: Text("YouTube URL"),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                
              ),
            ),
            SizedBox(height: 30),
            gettinginfo? LinearProgressIndicator() : MaterialButton(
              onPressed: () async {
                if (formstate.currentState!.validate()) {
                  formstate.currentState!.save();
                  FocusScope.of(context).unfocus();
                  try {
                    setState(() {gettinginfo = true;});
                    final videoInfo = await channel.invokeMethod<Map>('getContentInfo', {
                      'url': youtubeVideo["url"],
                      'folder': '/storage/emulated/0/Download',
                    });
                    youtubeVideo["channel"] = videoInfo!["channel"];
                    youtubeVideo["title"] = videoInfo["title"];
                    youtubeVideo["duration"] = videoInfo["duration_string"];
                    youtubeVideo["views"] = videoInfo["views"];
                    youtubeVideo["likes"] = videoInfo["likes"];
                    if (videoInfo["thumbnail"] == null) {
                      youtubeVideo["thumbnail"] = "https://imgs.search.brave.com/h-EqhIljG8_RZjWto2cCXHy449iMQ5HFvwrLsZIBn04/rs:fit:860:0:0:0/g:ce/aHR0cHM6Ly93d3cu/YW5pbWF0cm9uLmNv/bS9ibG9nL3dwLWNv/bnRlbnQvdXBsb2Fk/cy8yMDIzLzAzL0Jl/c3QtWW91VHViZS1Q/cm9maWxlLVBpY3R1/cmUtdGl0bGUtaW1h/Z2UtMTAyNHg2ODMu/anBn";
                    } else {
                      youtubeVideo["thumbnail"] = videoInfo["thumbnail"];
                    }
                    formats = Map<String, dynamic>.from(videoInfo["formats"]);
                    videoSizes = (videoInfo["sizes"]);
                    setState(() {
                      availableResolution = resolution.where((element) => (formats[element.value.toString()] == true)).toList();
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
              height: 40,
              color: const Color.fromARGB(255, 255, 0, 0),
              textColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(10)),
              child: Text("Send URL"),
            ),
            SizedBox(
              height: 50,
            ),
            Container(
              width: double.infinity,
              height: (MediaQuery.of(context).size.width < 400)? 1100 : 1400,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color.fromARGB(255, 220, 217, 217),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Center(
                      child: ClipRRect(
                        borderRadius: BorderRadiusGeometry.circular(10),
                        child: Image.network(youtubeVideo["thumbnail"]),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text("Title: ${youtubeVideo["title"]}",style: TextStyle(fontSize: 22),),
                        Text("Channel: ${youtubeVideo["channel"]}",style: TextStyle(fontSize: 22),),
                        Text("Duration: ${youtubeVideo["duration"]}",style: TextStyle(fontSize: 22),),
                        Text("Views: ${youtubeVideo["views"]}",style: TextStyle(fontSize: 22),),
                        Text("Likes: ${youtubeVideo["likes"]}",style: TextStyle(fontSize: 22),),
                      ]
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Formats: ",style: TextStyle(color: Colors.blue,fontSize: 24),),
                        Row(children: [
                          Text("144p:     ",style: TextStyle(fontSize: 20),),
                          formats["144"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["144"] ? Text("      ${videoSizes["144_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("240p:     ",style: TextStyle(fontSize: 20),),
                          formats["240"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["240"] ? Text("      ${videoSizes["240_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("360p:     ",style: TextStyle(fontSize: 20),),
                          formats["360"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["360"] ? Text("      ${videoSizes["360_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("480p:     ",style: TextStyle(fontSize: 20),),
                          formats["480"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["480"] ? Text("      ${videoSizes["480_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("720p:     ",style: TextStyle(fontSize: 20),),
                          formats["720"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["720"] ? Text("      ${videoSizes["720_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("1080p:     ",style: TextStyle(fontSize: 20),),
                          formats["1080"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["1080"] ? Text("      ${videoSizes["1080_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("1440p:     ",style: TextStyle(fontSize: 20),),
                          formats["1440"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["1440"] ? Text("      ${videoSizes["1440_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("2160p:     ",style: TextStyle(fontSize: 20),),
                          formats["2160"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          formats["2160"] ? Text("      ${videoSizes["2160_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                      ],
                    ),
                    Text("Select Resolution: ",style: TextStyle(color: Colors.blue,fontSize: 24),),
                    Container(
                      padding: EdgeInsets.all(10),
                      width: 150,
                      child: DropdownButton(
                        items: availableResolution, 
                        value: selectedResolution,
                        onChanged: (value) {
                          setState(() {
                            selectedResolution = value;
                          });
                        },
                      ),
                    ),
                    downloading?SizedBox() : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (!downloading && hasInfo) ...[
                          MaterialButton(
                            onPressed: () async {
                              try{
                                setState(() {
                                  downloading = true;
                                  progress = 0;
                                });
                                final downloadFuture = channel.invokeMethod('downloadVideo', {'resolution': selectedResolution});
                                final results = await Future.wait([
                                  downloadFuture,
                                  downloadProgress((sp) {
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
                                  downloading = false;
                                  clearVideoInfo(youtubeVideo);
                                });
                              } on Exception catch (e) {
                                String msg = "Unexpected error: $e";
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                                }
                                setState(() {
                                  downloading = false;
                                  progress = 0;
                                  clearVideoInfo(youtubeVideo);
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
                                  downloadProgress((sp) {
                                    setState(() {
                                      progress = sp;
                                    });
                                  },),
                                ]);
                                final download = results[0] as Map?;
                                final filePath = download?['file_path'] as String?;
                                await channel.invokeMethod('scanMedia',{'path': filePath},);
                                // final message = await saveAudio(path!);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("the audio saved to Downlaods"),duration: Duration(seconds: 5),));
                                setState(() {
                                  downloading = false;
                                  clearVideoInfo(youtubeVideo);
                                });
                              } on Exception catch (e) {
                                String msg = "Unexpected error: $e";
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                                }
                                setState(() {
                                  downloading = false;
                                  progress = 0;
                                  clearVideoInfo(youtubeVideo);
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
                    SizedBox(height: 10,),
                    if (downloading) ...[
                      LinearProgressIndicator(value: progress ),
                      Text('${(progress * 100).toStringAsFixed(0)}%')
                    ],
                    SizedBox(height: 10,)
                  ],
                )
              ),
            )
          ],
        ),
      ),
    );
  }
}
