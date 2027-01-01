import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:social_downloader/homepage.dart';
import 'package:flutter/services.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'generated/l10n.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

bool isArabic() {
  return Intl.getCurrentLocale() == "ar";
}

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

Map<String, dynamic> getCurrentColors(BuildContext context) {
  final mode = Theme.of(context).brightness == Brightness.dark
      ? "dark"
      : "light";

  return appColors[mode];
}

String get appTheme => appSettings.theme;
bool? isDark;
bool? islight;

Color? getAppColor(String color) {
  return Color(int.parse("FF${color.substring(1)}",radix: 16));
}

ThemeData buildAppTheme(bool isDark) {
  final mode = isDark ? "dark" : "light";
  final colors = appColors[mode];

  return ThemeData(
    brightness: isDark ? Brightness.dark : Brightness.light,
    fontFamily: "NunitoSans",

    scaffoldBackgroundColor:
        getAppColor(colors["background"]),

    canvasColor:
        getAppColor(colors["background"]),

    cardTheme: CardThemeData(
      elevation: 0,
      color: getAppColor(colors["surface_card"]),
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: getAppColor(colors["background"]),
      foregroundColor: getAppColor(colors["text_primary"]),
      elevation: 0,
    ),

    textTheme: ThemeData(
      brightness: isDark ? Brightness.dark : Brightness.light,
    ).textTheme.apply(
      bodyColor: getAppColor(colors["text_primary"]),
      displayColor: getAppColor(colors["text_primary"]),
    ),

    iconTheme: IconThemeData(
      color: getAppColor(colors["text_primary"]),
    ),

    dividerTheme: DividerThemeData(
      color: getAppColor(colors["border"]),
    ),

    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>(
        (states) {
          if (states.contains(WidgetState.selected)) {
            return getAppColor(appColors["brand"]["primary"]);
          }

          if (states.contains(WidgetState.disabled)) {
            return getAppColor(colors["border"]);
          }

          return getAppColor(colors["text_hint_disabled"]);
        },
      ),
    ),

    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),

    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
final appSettings = AppSettings();
void main() async {
  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
  if (sharedPreferences.getInt("languageIndex") == null) {
    sharedPreferences.setInt("languageIndex",0);
  }
  if (sharedPreferences.getInt("themeIndex") == null) {
    sharedPreferences.setInt("themeIndex",1);
  }
  appSettings.themeIndex = sharedPreferences.getInt("themeIndex")!;
  appSettings.languageIndex = sharedPreferences.getInt("languageIndex")!;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, child) { 
        final colors = getCurrentColors(context);
        return MaterialApp(
          locale: appSettings.locale,
          themeMode: appSettings.themeMode,
          localizationsDelegates: [
            S.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: S.delegate.supportedLocales,
          title: 'Social Downloader',
          theme: buildAppTheme(false),
          darkTheme: buildAppTheme(true),
          home: const HomePage (),
        );
      }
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
    final colors = getCurrentColors(context);
    return AppBar(
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
            },
            child: isArabic()? Transform.flip(
              flipX: true,
              child: SvgPicture.asset(
                "assets/icon/svg/arrow_left.svg",
                height: 24,
                width: 24,
                colorFilter: ColorFilter.mode(getAppColor(colors["text_primary"])!, BlendMode.srcIn),
              ),
            ) 
            : SvgPicture.asset(
              "assets/icon/svg/arrow_left.svg",
              height: 24,
              width: 24,
              colorFilter: ColorFilter.mode(getAppColor(colors["text_primary"])!, BlendMode.srcIn),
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
              fontSize: isArabic()? 24 : 20,
              fontWeight: FontWeight(700),
              color: getAppColor(colors["text_primary"])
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
    final colors = getCurrentColors(context);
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
              fontSize: isArabic()? 19 : 15,
              fontWeight: FontWeight.w700,
              color: getAppColor(colors["text_secondary"]),
            ),
          )
        ],
      ),
    );
  }
}

class AppSettings extends ChangeNotifier {

  int languageIndex = 0;

  final List<Locale> languages = [
    const Locale('en'),
    const Locale('ar'),
  ];

  Locale get locale => languages[languageIndex];

  int themeIndex = 0;

  final List<ThemeMode> themes = [
    ThemeMode.light,
    ThemeMode.system,
    ThemeMode.dark,
  ];

  ThemeMode get themeMode => themes[themeIndex];

  String get theme {
    switch (themeMode) {
      case ThemeMode.light:
        return "light";
      case ThemeMode.dark:
        return "dark";
      case ThemeMode.system:
        return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark
            ? "dark"
            : "light";
    }
  }

  void changeLanguage(int index) {
    if (index < 0 || index >= languages.length) return;

    if (languageIndex == index) return;

    languageIndex = index;
    notifyListeners();
  }

  void changeTheme(int index) {
    if (index < 0 || index >= themes.length) return;

    if (themeIndex == index) return;

    themeIndex = index;
    notifyListeners();
  }
}