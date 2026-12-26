import 'package:flutter/material.dart';
import 'package:social_downloader/homepage_light.dart';
import 'package:flutter/services.dart';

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
        cardTheme: CardThemeData(
          elevation: 0
        ),
        fontFamily: "NunitoSans",
        scaffoldBackgroundColor: getAppColor(appColors[appTheme]["background"]),
        appBarTheme: AppBarTheme(
          backgroundColor: getAppColor(appColors[appTheme]["background"]),
        )
      ),
      home: const HomePageLight(),
    );
  }
}