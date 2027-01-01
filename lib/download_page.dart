import 'package:percent_indicator/percent_indicator.dart';
import 'package:flutter_svg/svg.dart';
import 'package:social_downloader/generated/l10n.dart';
import "package:social_downloader/main.dart";
import 'package:flutter/material.dart';

class Content {
  //attributes 
  String? url = "";
  String? contentChannel = "Channel";
  String? title = "video title";
  String? duration = "00:00";
  int views = 0;
  int likes = 0;
  String? thumbnail = "";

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
    "2160_size" : 0,
    "1440_size" : 0,
    "1080_size" : 0,
    "720_size" : 0,
    "480_size" : 0,
    "360_size" : 0,
    "240_size" : 0,
    "144_size" : 0,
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
    thumbnail = "";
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
      "2160_size" : 0.0,
      "1440_size" : 0.0,
      "1080_size" : 0.0,
      "720_size" : 0.0,
      "480_size" : 0.0,
      "360_size" : 0.0,
      "240_size" : 0.0,
      "144_size" : 0.0,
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
    thumbnail = "";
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
      "2160_size" : 0.0,
      "1440_size" : 0.0,
      "1080_size" : 0.0,
      "720_size" : 0.0,
      "480_size" : 0.0,
      "360_size" : 0.0,
      "240_size" : 0.0,
      "144_size" : 0.0,
    };
    downloadState = {
      "downloaded" : false,
      "state": "idle",
      "message": "No download in progress.",
    };
  }

  Future<void> downloadProgress(Function(double,double,double) onReceive) async {
    while (true) {
      final res = await channel.invokeMethod<Map>('getProgress');
      double progress = res!["progress"].toDouble();
      double total = res["total"].toDouble();
      double downloaded = res["downloaded"].toDouble();
      var state = res["status"];
      onReceive(total,downloaded,progress);
      if (state["state"] == 'completed' || state["state"] == 'error') break;
      Future.delayed(Duration(milliseconds: 500));
    }
  }

  void setContentInfo(Map? contentInfo) {
    contentChannel = (contentInfo!["channel"] == null)? "Channel" : contentInfo["channel"];
    title = (contentInfo["title"] == null)? "video title" : contentInfo["title"];
    duration = (contentInfo["duration_string"] == null)? "00:00" : contentInfo["duration_string"];
    views = (contentInfo["views"] == null)? 0 : contentInfo["views"];
    likes = (contentInfo["likes"] == null)? 0 : contentInfo["likes"];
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
  const ContentField({super.key,this.label,required this.isValid,required this.content});

  final String? label;
  final bool Function(String) isValid;
  final Content content;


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
    final colors = getCurrentColors(context);
    Color primaryBlue = getAppColor(appColors["brand"]["primary"])!;
    Color labelBlue = getAppColor(appColors["brand"]["primary"])!;
    Color backgroundColor = getAppColor(colors["input_fill"])!;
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
            keyboardType: TextInputType.url,
            validator: (value) {
              if (value!.trim().isEmpty) {
                setState(() {
                  hasError = true;
                  _error = S.of(context).EmptyField;
                });
                return _error;
              }
              else if(!widget.isValid(value)) {
                setState(() {
                  hasError = true;
                  _error = S.of(context).EmptyField;
                });
                return _error;
              }
              setState(() {
                hasError = false;
              });
              return null;
            },
            onSaved: (value) {
              widget.content.url = value;
            },
            focusNode: _focusNode,
            cursorColor: primaryBlue,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight(400),
              color: getAppColor(colors["text_primary"])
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
  const ContentButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Container(
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: getAppColor(appColors["brand"]["primary"]),
      ),
      child: Text(
        S.of(context).SendURL,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight(700),
          color: getAppColor(appColors["dark"]["text_primary"]),
        ),
      )
    );
  }
}

class YoutubeVideoCard extends StatelessWidget {
  const YoutubeVideoCard({super.key,required this.content});

  final Content content;

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: getAppColor(colors["border"])!,
          width: 1,
        )
      ),
      color: getAppColor(colors["surface_card"]),
      child: SizedBox(
        height: 104,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
               
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  height: 64,
                  width: 112,
                  decoration: BoxDecoration(
                    color: getAppColor(colors["thumbnail_placeholder"]),
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: (content.thumbnail == null || content.thumbnail!.isEmpty)?
                  SizedBox()
                  : ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      content.thumbnail!,
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                ),
              ) ,
              Expanded(
                child: Padding(
                  padding: isArabic()? EdgeInsets.fromLTRB(6, 0, 0, 0) : EdgeInsets.fromLTRB(0, 0, 6, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        content.title!,
                        softWrap: true,
                        maxLines: 2,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight(700),
                          color: getAppColor(colors["text_primary"]),
                        ),
                      ),
                      Text(
                        softWrap: true,
                        content.contentChannel!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight(600),
                          color: getAppColor(colors["text_secondary"]),
                        ),
                      ),
                      Text(
                        [ 
                          (content.duration!.length > 2)? content.duration : "00:${content.duration}",
                          (content.views < 1000)? "${content.views} ${S.of(context).Views}" 
                            : (content.views < 1000000)? "${(content.views/1000).toStringAsFixed(1)}K ${S.of(context).Views}" 
                            : (content.views < 1000000000)? "${(content.views/1000000).toStringAsFixed(1)}M ${S.of(context).Views}"
                            : "${(content.views/1000000000).toStringAsFixed(1)}B ${S.of(context).Views}",
                          (content.likes < 1000)? "${content.likes} ${S.of(context).Likes}" 
                            : (content.likes < 1000000)? "${(content.likes/1000).toStringAsFixed(1)}K ${S.of(context).Likes}" 
                            : (content.likes < 1000000000)? "${(content.likes/1000000).toStringAsFixed(1)}M ${S.of(context).Likes}"
                            : "${(content.likes/1000000000).toStringAsFixed(1)}B ${S.of(context).Likes}",
                        ].join(' • '),
                        softWrap: true,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight(400),
                          color: getAppColor(colors["text_secondary"]),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class ShortVideoCard extends StatelessWidget {
  const ShortVideoCard({super.key,required this.content});

  final Content content;

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: getAppColor(colors["border"])!,
          width: 1,
        )
      ),
      color: getAppColor(colors["surface_card"]),
      child: SizedBox(
        height: 144,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8,vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
               
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Container(
                  height: 112,
                  width: 80,
                  decoration: BoxDecoration(
                    color: getAppColor(colors["thumbnail_placeholder"]),
                    borderRadius: BorderRadius.circular(10)
                  ),
                  child: (content.thumbnail == null || content.thumbnail!.isEmpty)?
                  SizedBox()
                  : ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      content.thumbnail!,
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                ),
              ) ,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      content.title!,
                      softWrap: true,
                      maxLines: 2,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight(700),
                        color: getAppColor(colors["text_primary"]),
                      ),
                    ),
                    Text(
                      softWrap: true,
                      content.contentChannel!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight(600),
                        color: getAppColor(colors["text_secondary"]),
                      ),
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: isArabic()? EdgeInsets.fromLTRB(6, 0, 0, 0) : EdgeInsets.fromLTRB(0, 0, 6, 0),
                          child: SvgPicture.asset(
                            "assets/icon/svg/clock.svg",
                            height: 15,
                            width: 15,
                            colorFilter: ColorFilter.mode(getAppColor(colors["text_secondary"])!, BlendMode.srcIn),
                          ),
                        ),
                        Text(
                          (content.duration!.length > 2)? content.duration! : "00:${content.duration}",
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight(400),
                            color: getAppColor(colors["text_secondary"]),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: isArabic()? EdgeInsets.fromLTRB(6, 0, 0, 0) : EdgeInsets.fromLTRB(0, 0, 6, 0),
                          child: SvgPicture.asset(
                            "assets/icon/svg/eye.svg",
                            height: 15,
                            width: 15,
                            colorFilter: ColorFilter.mode(getAppColor(colors["text_secondary"])!, BlendMode.srcIn),
                          ),
                        ),
                        Text(
                          (content.views < 1000)? "${content.views} ${S.of(context).Views}" 
                          : (content.views < 1000000)? "${(content.views/1000).toStringAsFixed(1)}K ${S.of(context).Views}" 
                          : (content.views < 1000000000)? "${(content.views/1000000).toStringAsFixed(1)}M ${S.of(context).Views}"
                          : "${(content.views/1000000000).toStringAsFixed(1)}B ${S.of(context).Views}",
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight(400),
                            color: getAppColor(colors["text_secondary"]),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Padding(
                          padding: isArabic()? EdgeInsets.fromLTRB(6, 0, 0, 0) : EdgeInsets.fromLTRB(0, 0, 6, 0),
                          child: SvgPicture.asset(
                            "assets/icon/svg/heart.svg",
                            height: 15,
                            width: 15,
                            colorFilter: ColorFilter.mode(getAppColor(colors["text_secondary"])!, BlendMode.srcIn),
                          ),
                        ),
                        Text(
                          (content.likes < 1000)? "${content.likes} ${S.of(context).Likes}" 
                          : (content.likes < 1000000)? "${(content.likes/1000).toStringAsFixed(1)}K ${S.of(context).Likes}" 
                          : (content.likes < 1000000000)? "${(content.likes/1000000).toStringAsFixed(1)}M ${S.of(context).Likes}"
                          : "${(content.likes/1000000000).toStringAsFixed(1)}B ${S.of(context).Likes}",
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight(400),
                            color: getAppColor(colors["text_secondary"]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key,required this.platform});

  final String platform;

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Container(
      alignment: Alignment.center,
      height: 400,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          (appTheme == "light")?
          SvgPicture.asset("assets/images/illustrations/empty_state_light.svg")
          : SvgPicture.asset("assets/images/illustrations/empty_state_dark.svg"),
          Text(
            S.of( context).EmptyStateLabelPrimary(platform),
            style: TextStyle(
              fontSize: isArabic()? 19 : 15,
              fontWeight: FontWeight.w600,
              color: getAppColor(colors["text_primary"]),
            ),
          ),
          Text(
            S.of(context).EmptyStateLabelSecondary,
            style: TextStyle(
              fontSize: isArabic()? 19 : 15,
              fontWeight: FontWeight.w400,
              color: getAppColor(colors["text_secondary"]),
            ),
          ),
        ],
      ),
    );
  }
}

class ResolutionsRadio extends StatelessWidget {
  const ResolutionsRadio({
    super.key,
    required this.label,
    required this.available,
    required this.selected,
    required this.value,
    required this.groupValue,
    required this.size,
    required this.onChanged,
  });

  final String label;
  final dynamic size;
  final bool available;
  final bool selected;
  final int value;
  final int groupValue;
  final void Function(int?)? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Container(
      // duration: const Duration(milliseconds: 200),
      height: 34,
      decoration: BoxDecoration(
        color: selected? getAppColor(colors["accent_tint"]) : Colors.transparent,
        border: Border.all(
          color: Colors.transparent,
          width: 0,
        ),
        borderRadius: BorderRadius.circular(10)
      ),
      child: InkWell(
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        splashColor: getAppColor(colors["border"]),
        hoverColor: getAppColor(colors["border"]),
        highlightColor: getAppColor(colors["border"]),
        onTap: () {
          if (available) {
            onChanged!(value);
          } 
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Radio(
                  innerRadius: WidgetStatePropertyAll(4.5),
                  value: value,
                  enabled: available,
                  groupValue: groupValue,
                  onChanged: (value) =>available? onChanged!(value): null,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 0),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600 ,
                      color: available? getAppColor(colors["text_primary"]) : getAppColor(colors["text_hint_disabled"])
                    ),
                  ),
                )
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                available? "${size.toString()} MB" : S.of(context).NotAvailable,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400 ,
                  color: getAppColor(colors["text_secondary"]),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class DownloadVideoButton extends StatelessWidget {
  const DownloadVideoButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Container(
      alignment: Alignment.center,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: getAppColor(appColors["brand"]["primary"]),
      ),
      child: Text(
        S.of(context).DownloadVideo,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight(700),
          color: getAppColor(appColors["dark"]["text_primary"]),
        ),
      )
    );
  }
}

class DownloadAudioButton extends StatelessWidget {
  const DownloadAudioButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Container(
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: getAppColor(colors["border"])!,
          width: 1,
        ),
        color: getAppColor(colors["accent_tint"]),
      ),
      child: Text(
        S.of(context).DownloadAudio,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight(700),
          color: getAppColor(colors["text_primary"]),
        ),
      )
    );
  }
}

class DownloadProgressBar extends StatelessWidget {
  const DownloadProgressBar({
    super.key,
    required this.progress,
    required this.total,
    required this.downloaded,
  });

  final double progress;
  final double total;
  final double downloaded;

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: getAppColor(colors["surface_card"]),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: getAppColor(colors["border"])!,
            width: 1,
          )
        ),
        child: Container(
          height: 72,
          padding: EdgeInsets.symmetric(vertical: 16,horizontal: 12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              LinearPercentIndicator(
                percent: progress,
                progressColor: getAppColor(appColors["brand"]["primary"])!,
                backgroundColor: getAppColor(colors["background"]),
                barRadius: Radius.circular(10.0),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${(total/1000000).toStringAsFixed(1)} MB/ ${(downloaded/1000000).toStringAsFixed(1)} MB",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: getAppColor(colors["text_secondary"])
                      ),
                    ),
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: getAppColor(colors["text_secondary"])
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        )
      ),
    );
  }
}