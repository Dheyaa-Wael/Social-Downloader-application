import 'package:flutter/material.dart';
import 'package:social_downloader/instagram_page.dart';
import 'package:social_downloader/tiktok_page.dart';
import 'youtube_page.dart';
import 'speech_to_text_page.dart';
import 'translate_page.dart';
import 'summary_page.dart';
import 'ask_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Page',style: TextStyle(fontSize: 25),),
        backgroundColor: Colors.amberAccent,
        centerTitle: true,
      ),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(10),
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text("Supported Platforms:",style: TextStyle(fontSize: 22),),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const YoutubePage()));
                    },
                    child: SizedBox(
                      height: 80,
                      width: 120,
                      child: Card(
                        color: const Color.fromARGB(255, 255, 0, 0),
                        child: Center(
                          child: Image.asset("assets/images/youtube_white_icon.png",height: 40,width: 40,)
                        )
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TiktokPage()));
                    },
                    child: SizedBox(
                      height: 80,
                      width: 120,
                      child: Card(
                        color: Colors.black,
                        child: Icon(Icons.tiktok,color: Colors.white,size: 40,)
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const InstagramPage()));
                    },
                    child: SizedBox(
                      height: 80,
                      width: 120,
                      child: Card(
                        color: Colors.purple,
                        child: Center(
                          child: Image.asset("assets/images/instagram-white-icon.png",height: 40,width: 40,),
                        )
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text("AI Tools:",style: TextStyle(fontSize: 22),),
              ),
              GridView(
                physics: ScrollPhysics(parent: NeverScrollableScrollPhysics()),
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: (MediaQuery.of(context).size.width < 500)? 2 : 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SpeechToTextPage()));
                    },
                    child: Card(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.description_outlined,size: 80,),
                          SizedBox(height: 10),
                          Text('Speech to Text', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TranslatePage()));
                    },
                    child: Card(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.translate,size: 80,),
                          SizedBox(height: 10),
                          Text('Translate', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const SummaryPage()));
                    },
                    child: Card(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.summarize,size: 80,),
                          SizedBox(height: 10),
                          Text('Summary', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AskPage()));
                    },
                    child: Card(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.message,size: 80,),
                          SizedBox(height: 10),
                          Text('Ask', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}