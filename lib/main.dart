import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:social_downloader/homepage.dart';
import 'package:flutter/services.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

const channel = MethodChannel('downloader_bridge');
Map<String,dynamic> appColors = {
  "brand": {
    "primary": "#3B82F6",
    "on_primary": "#FFFFFF"
  },
  "dark": {
    "background": "#111827",
    "surface_card": "#1E293B",
    "input_fill": "#1E293B",
    "border": "#2D3B53",
    "text_primary": "#F8FAFC",
    "text_secondary": "#94A3B8",
    "text_hint_disabled": "#64748B",
    "accent_tint": "#1A2D50",
    "disabled_button": "#243044",
    "thumbnail_placeholder": "#334155"
  },
  "light": {
    "background": "#F8FAFC",
    "surface_card": "#FFFFFF",
    "input_fill": "#EDF1F6",
    "border": "#E2E8F0",
    "text_primary": "#111827",
    "text_secondary": "#64748B",
    "text_hint_disabled": "#94A3B8",
    "accent_tint": "#E7F0FE",
    "disabled_button": "#E2E8F0",
    "thumbnail_placeholder": "#CBD5E1"
  },
  "platform_brand": {
    "youtube": "#FF0000",
    "tiktok_cyan": "#25F4EE",
    "tiktok_red": "#FE2C55",
    "instagram_gradient": [
      "#FEDA75",
      "#FA7E1E",
      "#D62976",
      "#962FBF",
      "#4F5BD5"
    ]
  }
};
String appTheme = "dark";
Color? getAppColor(String color) {
  return Color(int.parse("FF${color.substring(1)}",radix: 16));
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Social Downloader',
      theme: ThemeData(
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
        ),
        radioTheme: RadioThemeData(
          fillColor: WidgetStateProperty.resolveWith<Color?>(
            (states) {
              // Selected state
              if (states.contains(WidgetState.selected)) {
                return getAppColor(appColors["brand"]["primary"]);
              }

              // Optional: disabled state
              if (states.contains(WidgetState.disabled)) {
                return getAppColor(appColors[appTheme]["border"]);
              }

              // Not selected
              return getAppColor(appColors[appTheme]["text_hint_disabled"]);
            }
          ),
        ),
        cardTheme: CardThemeData(
          elevation: 0
        ),
        fontFamily: "NunitoSans",
        scaffoldBackgroundColor: getAppColor(appColors[appTheme]["background"]),
        canvasColor: getAppColor(appColors[appTheme]["background"]),
        appBarTheme: AppBarTheme(
          backgroundColor: getAppColor(appColors[appTheme]["background"]),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        )
      ),
      color: getAppColor(appColors[appTheme]["background"]),
      home: const HomePage (),
    );
  }
}

class PageAppBar extends StatelessWidget implements PreferredSizeWidget{
  PageAppBar({super.key,this.pageName,this.pageIcon,this.iconColor});

  final String? pageIcon;
  Color? iconColor = null;
  final String? pageName;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: SvgPicture.asset(
              "assets/icon/svg/arrow_left.svg",
              height: 24,
              width: 24,
              colorFilter: ColorFilter.mode(getAppColor(appColors[appTheme]["text_primary"])!, BlendMode.srcIn),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SvgPicture.asset(
              pageIcon!,
              height: 28,
              width: 28,
              colorFilter: iconColor != null? ColorFilter.mode(iconColor!, BlendMode.srcIn) : null,
            ),
          ),
          Text(
            pageName!,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight(700),
              color: getAppColor(appColors[appTheme]["text_primary"])
            ),
          )
        ],
      ),
    );
  }
}

class ProgressSpinner extends StatelessWidget {
  const ProgressSpinner({
    super.key,
    required this.label,
    required this.color,
    required this.secondcolor,
    required this.thirdcolor,
  });

  final String label;
  final Color color;
  final Color? secondcolor;
  final Color? thirdcolor;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      height: 400,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: LoadingAnimationWidget.discreteCircle(
              color: color, 
              secondRingColor: secondcolor!,
              thirdRingColor: thirdcolor!,
              size: 34,
            )
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: getAppColor(appColors[appTheme]["text_secondary"]),
            ),
          )
        ],
      ),
    );
  }
}