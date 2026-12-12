import 'package:flutter/material.dart';
import 'package:social_downloader/instagram_page.dart';
import 'package:social_downloader/tiktok_page.dart';
import 'youtube_page.dart';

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
          child: GridView(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: (MediaQuery.of(context).size.width < 500)? 2 : 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            children: [
              InkWell(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const YoutubePage()));
                },
                child: Card(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/youtube_logo.png", width: 100, height: 100),
                      SizedBox(height: 10),
                      Text('YouTube', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const TiktokPage()));
                },
                child: Card(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/tiktok-logo.png", width: 100, height: 100),
                      SizedBox(height: 10),
                      Text('TikTok', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (context) => const InstagramPage()));
                },
                child: Card(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/instagram-logo.png", width: 100, height: 100),
                      SizedBox(height: 10),
                      Text('Instagram', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}