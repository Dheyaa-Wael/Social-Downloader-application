import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:social_downloader/generated/l10n.dart';
import 'package:social_downloader/main.dart';
import 'package:toggle_switch/toggle_switch.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {

  @override
  Widget build(BuildContext context) {
    final colors = getCurrentColors(context);
    return Scaffold(
      appBar: PageAppBar(
        pageIcon: "assets/icon/svg/settings.svg",
        pageName: S.of(context).Settings,
        iconColor: getAppColor(appColors["brand"]["primary"]),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0,32,0,8),
              child: Text(
                S.of(context).Theme,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight(700),
                  color: getAppColor(colors["text_secondary"])
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: ToggleSwitch(
                minHeight: 50,
                minWidth: MediaQuery.widthOf(context),
                cornerRadius: 12.0,
                activeBgColors: [[getAppColor(appColors["brand"]["primary"])!],[getAppColor(appColors["brand"]["primary"])!],[getAppColor(appColors["brand"]["primary"])!]],
                activeFgColor: getAppColor(colors["text_primary"]),
                inactiveBgColor: getAppColor(colors["surface_card"]),
                inactiveFgColor: getAppColor(colors["text_secondary"]),
                initialLabelIndex: appSettings.themeIndex,
                totalSwitches: 3,
                labels: [S.of(context).Light,S.of(context).System,S.of(context).Dark],
                radiusStyle: true,
                onToggle: (index) async {
                  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
                  sharedPreferences.setInt("themeIndex",index!);
                  appSettings.changeTheme(index);
                }
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0,16,0,8),
              child: Text(
                S.of(context).Language,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight(700),
                  color: getAppColor(colors["text_secondary"])
                ),
              ),
            ),
            Directionality(
              textDirection: TextDirection.ltr,
              child: ToggleSwitch(
                minHeight: 50,
                minWidth: MediaQuery.widthOf(context),
                cornerRadius: 12.0,
                activeBgColors: [[getAppColor(appColors["brand"]["primary"])!],[getAppColor(appColors["brand"]["primary"])!],[getAppColor(appColors["brand"]["primary"])!]],
                activeFgColor: getAppColor(colors["text_primary"]),
                inactiveBgColor: getAppColor(colors["surface_card"]),
                inactiveFgColor: getAppColor(colors["text_secondary"]),
                initialLabelIndex: appSettings.languageIndex,
                totalSwitches: 2,
                labels: ['English','العربية'],
                radiusStyle: true,
                onToggle: (index) async {
                  SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
                  sharedPreferences.setInt("languageIndex",index!);
                  appSettings.changeLanguage(index);
                  setState(() {});
                  print(index);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0,16,0,8),
              child: Center(
                child: Text(
                  "${S.of(context).Version}: 1.1.2",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight(700),
                    color: getAppColor(colors["text_secondary"])
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  } 
}