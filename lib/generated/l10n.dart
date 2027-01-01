// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Supported Platforms`
  String get SupportedPlatforms {
    return Intl.message(
      'Supported Platforms',
      name: 'SupportedPlatforms',
      desc: '',
      args: [],
    );
  }

  /// `AI Tools`
  String get AITools {
    return Intl.message('AI Tools', name: 'AITools', desc: '', args: []);
  }

  /// `Speech to Text`
  String get SpeechtoText {
    return Intl.message(
      'Speech to Text',
      name: 'SpeechtoText',
      desc: '',
      args: [],
    );
  }

  /// `Translate`
  String get Translate {
    return Intl.message('Translate', name: 'Translate', desc: '', args: []);
  }

  /// `Summary`
  String get Summary {
    return Intl.message('Summary', name: 'Summary', desc: '', args: []);
  }

  /// `Ask`
  String get Ask {
    return Intl.message('Ask', name: 'Ask', desc: '', args: []);
  }

  /// `YouTube`
  String get YouTube {
    return Intl.message('YouTube', name: 'YouTube', desc: '', args: []);
  }

  /// `TikTok`
  String get TikTok {
    return Intl.message('TikTok', name: 'TikTok', desc: '', args: []);
  }

  /// `Instagram`
  String get Instagram {
    return Intl.message('Instagram', name: 'Instagram', desc: '', args: []);
  }

  /// `Send URL`
  String get SendURL {
    return Intl.message('Send URL', name: 'SendURL', desc: '', args: []);
  }

  /// `{Label} URL`
  String LabelURL(Object Label) {
    return Intl.message(
      '$Label URL',
      name: 'LabelURL',
      desc: '',
      args: [Label],
    );
  }

  /// `Paste an {platform} link above`
  String EmptyStateLabelPrimary(Object platform) {
    return Intl.message(
      'Paste an $platform link above',
      name: 'EmptyStateLabelPrimary',
      desc: '',
      args: [platform],
    );
  }

  /// `to get started`
  String get EmptyStateLabelSecondary {
    return Intl.message(
      'to get started',
      name: 'EmptyStateLabelSecondary',
      desc: '',
      args: [],
    );
  }

  /// `Select Resolution`
  String get SelectResolution {
    return Intl.message(
      'Select Resolution',
      name: 'SelectResolution',
      desc: '',
      args: [],
    );
  }

  /// `Views`
  String get Views {
    return Intl.message('Views', name: 'Views', desc: '', args: []);
  }

  /// `Likes`
  String get Likes {
    return Intl.message('Likes', name: 'Likes', desc: '', args: []);
  }

  /// `Not Available`
  String get NotAvailable {
    return Intl.message(
      'Not Available',
      name: 'NotAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Download Video`
  String get DownloadVideo {
    return Intl.message(
      'Download Video',
      name: 'DownloadVideo',
      desc: '',
      args: [],
    );
  }

  /// `Download Audio`
  String get DownloadAudio {
    return Intl.message(
      'Download Audio',
      name: 'DownloadAudio',
      desc: '',
      args: [],
    );
  }

  /// `Getting content information...`
  String get GettingInfo {
    return Intl.message(
      'Getting content information...',
      name: 'GettingInfo',
      desc: '',
      args: [],
    );
  }

  /// `The video downloaded successfully`
  String get VideoDownloaded {
    return Intl.message(
      'The video downloaded successfully',
      name: 'VideoDownloaded',
      desc: '',
      args: [],
    );
  }

  /// `The audio downloaded successfully`
  String get AudioDownloaded {
    return Intl.message(
      'The audio downloaded successfully',
      name: 'AudioDownloaded',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get Settings {
    return Intl.message('Settings', name: 'Settings', desc: '', args: []);
  }

  /// `Light`
  String get Light {
    return Intl.message('Light', name: 'Light', desc: '', args: []);
  }

  /// `Dark`
  String get Dark {
    return Intl.message('Dark', name: 'Dark', desc: '', args: []);
  }

  /// `System`
  String get System {
    return Intl.message('System', name: 'System', desc: '', args: []);
  }

  /// `Theme`
  String get Theme {
    return Intl.message('Theme', name: 'Theme', desc: '', args: []);
  }

  /// `Language`
  String get Language {
    return Intl.message('Language', name: 'Language', desc: '', args: []);
  }

  /// `Get text`
  String get Gettext {
    return Intl.message('Get text', name: 'Gettext', desc: '', args: []);
  }

  /// `Summarize`
  String get Summarize {
    return Intl.message('Summarize', name: 'Summarize', desc: '', args: []);
  }

  /// `Translate to Arabic`
  String get TranslateArabic {
    return Intl.message(
      'Translate to Arabic',
      name: 'TranslateArabic',
      desc: '',
      args: [],
    );
  }

  /// `Your question`
  String get question {
    return Intl.message('Your question', name: 'question', desc: '', args: []);
  }

  /// `Enter a valid YouTube video URL.`
  String get AIProblem1 {
    return Intl.message(
      'Enter a valid YouTube video URL.',
      name: 'AIProblem1',
      desc: '',
      args: [],
    );
  }

  /// `Write your question about the video.`
  String get AIProblem2 {
    return Intl.message(
      'Write your question about the video.',
      name: 'AIProblem2',
      desc: '',
      args: [],
    );
  }

  /// `Generating`
  String get Generating {
    return Intl.message('Generating', name: 'Generating', desc: '', args: []);
  }

  /// `Copy`
  String get Copy {
    return Intl.message('Copy', name: 'Copy', desc: '', args: []);
  }

  /// `Copied`
  String get Copied {
    return Intl.message('Copied', name: 'Copied', desc: '', args: []);
  }

  /// `the field is empty`
  String get EmptyField {
    return Intl.message(
      'the field is empty',
      name: 'EmptyField',
      desc: '',
      args: [],
    );
  }

  /// `Enter valid Link`
  String get InvalidLink {
    return Intl.message(
      'Enter valid Link',
      name: 'InvalidLink',
      desc: '',
      args: [],
    );
  }

  /// `Version`
  String get Version {
    return Intl.message('Version', name: 'Version', desc: '', args: []);
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
