import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'package:social_downloader/main.dart';
import 'gemini_service.dart';

/// Shared layout for the four AI pages.
class VideoPage extends StatefulWidget {
  const VideoPage({
    super.key,
    required this.title,
    required this.buttonText,
    required this.icon,
    required this.prompt,
    this.needsQuestion = false,
    this.textDirection = TextDirection.ltr,
  });

  final String title;
  final String buttonText;
  final String icon;
  final String prompt;
  final bool needsQuestion;
  final TextDirection textDirection;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  final _url = TextEditingController();
  final _question = TextEditingController();
  String _result = '';
  String? _error;
  bool _loading = false;
  final FocusNode _focusNode = FocusNode();
  final FocusNode _qfocusNode = FocusNode();
  bool _isFocused = false;
  bool _isqFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
    _qfocusNode.addListener(() {
      setState(() {
        _isqFocused = _qfocusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _url.dispose();
    _question.dispose();
    _focusNode.dispose();
    _qfocusNode.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final question = _question.text.trim();

    String? problem;
    if (GeminiService.videoId(_url.text) == null) {
      problem = S.of(context).AIProblem1;
    } else if (widget.needsQuestion && question.isEmpty) {
      problem = S.of(context).AIProblem2;
    }
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
      _result = '';
    });

    try {
      final prompt = widget.needsQuestion
          ? '${widget.prompt}\n\nQuestion: $question'
          : widget.prompt;
      final text = await GeminiService.ask(_url.text, prompt);
      if (mounted) setState(() => _result = text);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Turns "## " into headings and "- " into bullets.
  Widget _line(String line) {
    var text = line.replaceAll('**', '').trim();
    var style = TextStyle(fontSize: 17, height: 1.5,color: getAppColor(appColors[appTheme]["text_primary"]));
    if (text.startsWith('#')) {
      text = text.replaceFirst(RegExp(r'^#+\s*'), '');
      style = TextStyle(fontSize: 21, fontWeight: FontWeight.bold,color: getAppColor(appColors[appTheme]["text_primary"]));
    } else if (text.startsWith('- ') || text.startsWith('* ')) {
      text = '•  ${text.substring(2)}';
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Text(text, style: style),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Scaffold(
      appBar: PageAppBar(
        pageIcon: widget.icon,
        pageName: widget.title,
        iconColor: getAppColor(appColors["brand"]["primary"]),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 20),
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: getAppColor(colors["input_fill"])!,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _isFocused ? getAppColor(appColors["brand"]["primary"])! : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: isArabic()? EdgeInsets.only(right: 16) : EdgeInsets.only(left: 16),
                  child: SvgPicture.asset(
                    "assets/icon/svg/link.svg",
                    height: 20,
                    width: 20,
                    colorFilter: ColorFilter.mode(getAppColor(colors["text_secondary"])!, BlendMode.srcIn),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _url,
                    keyboardType: TextInputType.url,
                    focusNode: _focusNode,
                    cursorColor: getAppColor(appColors["brand"]["primary"])!,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight(400),
                      color: getAppColor(colors["text_primary"])
                    ),
                    decoration:  InputDecoration(
                      labelText: S.of(context).LabelURL(S.of(context).YouTube),  
                      floatingLabelBehavior: FloatingLabelBehavior.auto,
                          
                      labelStyle: TextStyle(
                        color: getAppColor(appColors["brand"]["primary"])!,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      floatingLabelStyle: TextStyle(
                        color: getAppColor(appColors["brand"]["primary"])!,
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
              ],
            ),
          ),
          if (widget.needsQuestion) ...[
            const SizedBox(height: 10),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                color: getAppColor(colors["input_fill"])!,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _isqFocused ? getAppColor(appColors["brand"]["primary"])! : Colors.transparent,
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: isArabic()? EdgeInsets.only(right: 16) : EdgeInsets.only(left: 16),
                    child: SvgPicture.asset(
                      "assets/icon/svg/help.svg",
                      height: 20,
                      width: 20,
                      colorFilter: ColorFilter.mode(getAppColor(colors["text_secondary"])!, BlendMode.srcIn),
                    ),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _question,
                      keyboardType: TextInputType.url,
                      focusNode: _qfocusNode,
                      cursorColor: getAppColor(appColors["brand"]["primary"])!,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight(400),
                        color: getAppColor(colors["text_primary"])
                      ),
                      decoration:  InputDecoration(
                        labelText: S.of(context).question,
                        floatingLabelBehavior: FloatingLabelBehavior.auto,
                            
                        labelStyle: TextStyle(
                          color: getAppColor(appColors["brand"]["primary"])!,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                        floatingLabelStyle: TextStyle(
                          color: getAppColor(appColors["brand"]["primary"])!,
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
                ],
              ),
            ),
          ],
          const SizedBox(height: 15),
          InkWell(
            onTap: _loading ? null : _submit,
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: getAppColor(appColors["brand"]["primary"]),
              ),
              child: Text(
                widget.buttonText,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight(700),
                  color: getAppColor(appColors["dark"]["text_primary"]),
                ),
              )
            ),
          ),
          SizedBox(height: 20),
          if (_loading) Center(
            child: ProgressSpinner(
              label: S.of(context).Generating,
              color: getAppColor(appColors["brand"]["primary"])!, 
              secondcolor: appTheme == "light"? getAppColor(appColors["dark"]["background"]) : getAppColor(appColors["light"]["background"]),
              thirdcolor: getAppColor(colors["accent_tint"]),
            )
          ),
          if (_error != null)
            Text(_error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          if (_result.isNotEmpty)
            Card(
              color: getAppColor(colors["surface_card"]),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: getAppColor(colors["border"])!,
                  width: 1,
                )
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        color: getAppColor(colors["surface_card"]),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: getAppColor(colors["border"])!,
                            width: 1,
                          )
                        ),
                        child: InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: _result));
                            ScaffoldMessenger.of(context).showSnackBar(
                                 SnackBar(content: Text(S.of(context).Copied)));
                          },
                          child: Container(
                            height: 44,
                            width: 100,
                            padding: EdgeInsets.all(12),
                            child: Row(
                              spacing: 8,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  "assets/icon/svg/copy.svg",
                                  height: 16,
                                  width: 16,
                                  colorFilter: ColorFilter.mode(getAppColor(appColors["dark"]["text_primary"])!, BlendMode.srcIn),
                                ),
                                Text(
                                  S.of(context).Copy,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight(600),
                                    color: getAppColor(appColors["dark"]["text_primary"]),
                                  ),
                                )
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Directionality(
                        textDirection: RegExp(r'^[^A-Za-z]*[\u0600-\u06FF]').hasMatch(_result)
                            ? TextDirection.rtl
                            : widget.textDirection,
                        child: SelectionArea(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: _result.split('\n').map(_line).toList(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}