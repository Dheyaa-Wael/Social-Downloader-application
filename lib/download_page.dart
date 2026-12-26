import "package:social_downloader/main.dart";
import 'package:flutter/material.dart';
import 'package:social_downloader/youtube_page.dart';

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

class ContentField extends StatefulWidget {
  const ContentField({super.key,this.label,required this.isValid});

  final String? label;
  final bool Function(String) isValid;

  @override
  State<ContentField> createState() => _ContentFieldState();
}

class _ContentFieldState extends State<ContentField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  String? _error;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color primaryBlue = getAppColor(appColors["brand"]["primary"])!;
    Color labelBlue = getAppColor(appColors["brand"]["primary"])!;
    Color backgroundColor = getAppColor(appColors[appTheme]["input_fill"])!;
    Color errorRed = Color(0xFFE53935);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasError? errorRed : _isFocused ? primaryBlue : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: TextFormField(
            validator: (value) {
              if (value!.trim().isEmpty) {
                setState(() {
                  hasError = true;
                  _error = "the field is empty";
                });
                return _error;
              }
              else if(!widget.isValid(value)) {
                setState(() {
                  hasError = true;
                  _error = "Enter valid Link";
                });
                return _error;
              }
              setState(() {
                hasError = false;
              });
              return null;
            },
            focusNode: _focusNode,
            cursorColor: primaryBlue,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight(400),
              color: getAppColor(appColors[appTheme]["text_primary"])
            ),
            decoration:  InputDecoration(
              labelText: widget.label,
        
              floatingLabelBehavior: FloatingLabelBehavior.auto,
        
              labelStyle: TextStyle(
                color: hasError? errorRed : labelBlue,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              floatingLabelStyle: TextStyle(
                color: hasError? errorRed : labelBlue,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
        
              border: UnderlineInputBorder(borderSide: BorderSide.none),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide.none),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide.none),
              errorBorder: UnderlineInputBorder(borderSide: BorderSide.none),
              contentPadding: EdgeInsets.fromLTRB(16, 10, 16, 12),
              errorStyle: TextStyle(height: 0, fontSize: 0),
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: Alignment.topLeft,
          child: hasError? Padding( 
            padding: const EdgeInsets.only(top: 6, left: 16, right: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(Icons.error_outline, color: errorRed, size: 14),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _error!,
                    style: TextStyle(
                      color: errorRed,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          )
        : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class ContentButton extends StatelessWidget {
  const ContentButton({super.key,required this.onPressed});
  
  final void Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      height: 48,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14)
      ),
      color: getAppColor(appColors["brand"]["primary"]),
      onPressed: () {
        onPressed;
      },
      child: Text(
        "Send URL",
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight(700),
          color: getAppColor(appColors["dark"]["text_primary"]),
        ),
      )
    );
  }
}