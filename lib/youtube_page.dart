import 'package:flutter/material.dart';
import 'package:social_downloader/main.dart';
import "package:social_downloader/download_page.dart";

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
bool hasInfo = false;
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
                  youtube.url = value;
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
                      'url': youtube.url,
                      'folder': '/storage/emulated/0/Download',
                    });
                    youtube.setContentInfo(videoInfo);
                    setState(() {
                      availableResolution = resolution.where((element) => (youtube.formats[element.value.toString()] == true)).toList();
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
                        child: hasInfo?  Image.network(youtube.thumbnail!) : Image.asset(youtube.thumbnail!),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Text("Title: ${youtube.title}",style: TextStyle(fontSize: 22),),
                        Text("Channel: ${youtube.contentChannel}",style: TextStyle(fontSize: 22),),
                        Text("Duration: ${youtube.duration}",style: TextStyle(fontSize: 22),),
                        Text("Views: ${youtube.views}",style: TextStyle(fontSize: 22),),
                        Text("Likes: ${youtube.likes}",style: TextStyle(fontSize: 22),),
                      ]
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Formats: ",style: TextStyle(color: Colors.blue,fontSize: 24),),
                        Row(children: [
                          Text("144p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["144"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["144"] ? Text("      ${youtube.sizes["144_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("240p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["240"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["240"] ? Text("      ${youtube.sizes["240_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("360p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["360"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["360"] ? Text("      ${youtube.sizes["360_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("480p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["480"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["480"] ? Text("      ${youtube.sizes["480_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("720p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["720"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["720"] ? Text("      ${youtube.sizes["720_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("1080p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["1080"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["1080"] ? Text("      ${youtube.sizes["1080_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("1440p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["1440"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["1440"] ? Text("      ${youtube.sizes["1440_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
                        ],),
                        Row(children: [
                          Text("2160p:     ",style: TextStyle(fontSize: 20),),
                          youtube.formats["2160"] ? Text("Available", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("Not available" , style: TextStyle(color: Colors.red,fontSize: 18),),
                          youtube.formats["2160"] ? Text("      ${youtube.sizes["2160_size"]}  MB", style: TextStyle(color: Colors.green,fontSize: 18),) : Text("")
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
                                  // youtube.downloadProgress((sp) {
                                  //   setState(() {
                                  //     progress = sp;
                                  //   });
                                  // },),
                                ]);
                                final download = results[0] as Map?;
                                final filePath = download?['file_path'] as String?;
                                await channel.invokeMethod('scanMedia',{'path': filePath},);
                                // final message = await saveVideo(path!);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("the video Saved to Downloads"),duration: Duration(seconds: 5),));
                                setState(() {
                                  hasInfo = false;
                                  downloading = false;
                                  youtube.clearContentInfo();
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
                                  youtube.clearContentInfo();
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
                                  // youtube.downloadProgress((sp) {
                                  //   setState(() {
                                  //     progress = sp;
                                  //   });
                                  // },),
                                ]);
                                final download = results[0] as Map?;
                                final filePath = download?['file_path'] as String?;
                                await channel.invokeMethod('scanMedia',{'path': filePath},);
                                // final message = await saveAudio(path!);
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("the audio saved to Downlaods"),duration: Duration(seconds: 5),));
                                setState(() {
                                  downloading = false;
                                  hasInfo = false;
                                  youtube.clearContentInfo();
                                });
                              } on Exception catch (e) {
                                String msg = "Unexpected error: $e";
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg),duration: Duration(seconds: 5),));
                                }
                                setState(() {
                                  downloading = false;
                                  progress = 0;
                                  hasInfo = false;
                                  youtube.clearContentInfo();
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
