import "package:social_downloader/main.dart";

class Content {
  //attributes 
  String? url = "";
  String? contentChannel = "Channel";
  String? title = "video title";
  String? duration = "00:00";
  int views = 0;
  int likes = 0;
  String? thumbnail = "assets/images/illustrations/empty_state_light.png";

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

  Map<String,dynamic> sizes = {
    "2160_size" : "0",
    "1440_size" : "0",
    "1080_size" : "0",
    "720_size" : "0",
    "480_size" : "0",
    "360_size" : "0",
    "240_size" : "0",
    "144_size" : "0",
  };

  Map downloadState = {
    "downloaded" : false,
    "state": "idle",
    "message": "No download in progress.",
  };

  //Consturture
  Content() {
    url = "";
    contentChannel = "Channel";
    title = "video title";
    duration = "00:00";
    views = 0;
    likes = 0;
    thumbnail = "assets/images/illustrations/empty_state_light.png";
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
    sizes = {
      "2160_size" : "0",
      "1440_size" : "0",
      "1080_size" : "0",
      "720_size" : "0",
      "480_size" : "0",
      "360_size" : "0",
      "240_size" : "0",
      "144_size" : "0",
    };
    downloadState = {
      "downloaded" : false,
      "state": "idle",
      "message": "No download in progress.",
    };
  }

  //functions
  void clearContentInfo() {
    url = "";
    contentChannel = "Channel";
    title = "video title";
    duration = "00:00";
    views = 0;
    likes = 0;
    thumbnail = "assets/images/illustrations/empty_state_light.png";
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
    sizes = {
      "2160_size" : "0",
      "1440_size" : "0",
      "1080_size" : "0",
      "720_size" : "0",
      "480_size" : "0",
      "360_size" : "0",
      "240_size" : "0",
      "144_size" : "0",
    };
    downloadState = {
      "downloaded" : false,
      "state": "idle",
      "message": "No download in progress.",
    };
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

  void setContentInfo(Map? contentInfo) {
    contentChannel = contentInfo!["channel"];
    title = contentInfo["title"];
    duration = contentInfo["duration_string"];
    views = contentInfo["views"];
    likes = contentInfo["likes"];
    if (thumbnail == null) {
      thumbnail = "";
    } else {
      thumbnail = contentInfo["thumbnail"];
    }
    formats = Map<String, dynamic>.from(contentInfo["formats"]);
    sizes = Map<String, dynamic>.from(contentInfo["sizes"]);
  }
}