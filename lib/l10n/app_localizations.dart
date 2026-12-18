import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Toddler Speech'**
  String get appName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'App privacy'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms and disclaimer'**
  String get terms;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Made by RoidNet'**
  String get developer;

  /// No description provided for @fullTerms.
  ///
  /// In en, this message translates to:
  /// **'Open RoidNet terms in a browser'**
  String get fullTerms;

  /// No description provided for @portfolioPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Open the general RoidNet policy in a browser'**
  String get portfolioPrivacy;

  /// No description provided for @cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get cannotOpen;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get delete;

  /// No description provided for @ourApps.
  ///
  /// In en, this message translates to:
  /// **'Our other apps'**
  String get ourApps;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get contact;

  /// No description provided for @whatsappCta.
  ///
  /// In en, this message translates to:
  /// **'Message us on WhatsApp'**
  String get whatsappCta;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String version(String v);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Help your child find their words'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'A speech and language coach for parents. Milestones by age, {count, plural, =1{1 play-based activity} other{{count} play-based activities}} that need nothing special, and a tracker for every new word.'**
  String welcomeBody(num count);

  /// No description provided for @childNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your child\'s name'**
  String get childNameLabel;

  /// No description provided for @childNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Adam'**
  String get childNameHint;

  /// No description provided for @birthLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthLabel;

  /// No description provided for @birthHint.
  ///
  /// In en, this message translates to:
  /// **'Used to pick the right age band'**
  String get birthHint;

  /// No description provided for @bilingualLabel.
  ///
  /// In en, this message translates to:
  /// **'Two languages at home'**
  String get bilingualLabel;

  /// No description provided for @bilingualHint.
  ///
  /// In en, this message translates to:
  /// **'Adds bilingual activities and advice'**
  String get bilingualHint;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startButton;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get skipForNow;

  /// No description provided for @homeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Today with {name}'**
  String homeEyebrow(String name);

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Play together'**
  String get homeTitle;

  /// No description provided for @homeIntro.
  ///
  /// In en, this message translates to:
  /// **'Pick a short activity.'**
  String get homeIntro;

  /// No description provided for @planEmpty.
  ///
  /// In en, this message translates to:
  /// **'No activities for this age band yet.'**
  String get planEmpty;

  /// No description provided for @planDone.
  ///
  /// In en, this message translates to:
  /// **'All three done today. Come back tomorrow.'**
  String get planDone;

  /// No description provided for @activityMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 min} other{{n} min}}'**
  String activityMinutes(num n);

  /// No description provided for @goalListening.
  ///
  /// In en, this message translates to:
  /// **'Listening'**
  String get goalListening;

  /// No description provided for @goalUnderstanding.
  ///
  /// In en, this message translates to:
  /// **'Understanding'**
  String get goalUnderstanding;

  /// No description provided for @goalFirstwords.
  ///
  /// In en, this message translates to:
  /// **'First words'**
  String get goalFirstwords;

  /// No description provided for @goalSounds.
  ///
  /// In en, this message translates to:
  /// **'Speech sounds'**
  String get goalSounds;

  /// No description provided for @goalPhrases.
  ///
  /// In en, this message translates to:
  /// **'Sentences'**
  String get goalPhrases;

  /// No description provided for @goalConversation.
  ///
  /// In en, this message translates to:
  /// **'Conversation'**
  String get goalConversation;

  /// No description provided for @goalBilingual.
  ///
  /// In en, this message translates to:
  /// **'Two languages'**
  String get goalBilingual;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get markDone;

  /// No description provided for @doneToday.
  ///
  /// In en, this message translates to:
  /// **'Done today'**
  String get doneToday;

  /// No description provided for @wordsLogged.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 word logged} other{{n} words logged}}'**
  String wordsLogged(num n);

  /// No description provided for @wordOfDay.
  ///
  /// In en, this message translates to:
  /// **'Word of the day'**
  String get wordOfDay;

  /// No description provided for @addWord.
  ///
  /// In en, this message translates to:
  /// **'Add a word'**
  String get addWord;

  /// No description provided for @wordHint.
  ///
  /// In en, this message translates to:
  /// **'What did your child say?'**
  String get wordHint;

  /// No description provided for @wordListTitle.
  ///
  /// In en, this message translates to:
  /// **'Your child\'s words'**
  String get wordListTitle;

  /// No description provided for @wordEmpty.
  ///
  /// In en, this message translates to:
  /// **'No words yet. Add the first one when it comes.'**
  String get wordEmpty;

  /// No description provided for @wordCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 of {limit} words free} other{{n} of {limit} words free}}'**
  String wordCount(num n, num limit);

  /// No description provided for @suggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Words children learn first'**
  String get suggestedTitle;

  /// No description provided for @addSuggested.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addSuggested;

  /// No description provided for @catPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get catPeople;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food and drink'**
  String get catFood;

  /// No description provided for @catAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get catAnimals;

  /// No description provided for @catBody.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get catBody;

  /// No description provided for @catToys.
  ///
  /// In en, this message translates to:
  /// **'Toys'**
  String get catToys;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catHome;

  /// No description provided for @catActions.
  ///
  /// In en, this message translates to:
  /// **'Action words'**
  String get catActions;

  /// No description provided for @catDescribing.
  ///
  /// In en, this message translates to:
  /// **'Describing'**
  String get catDescribing;

  /// No description provided for @catOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside'**
  String get catOutside;

  /// No description provided for @catNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get catNumbers;

  /// No description provided for @catColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get catColors;

  /// No description provided for @milestonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestonesTitle;

  /// No description provided for @milestonesIntro.
  ///
  /// In en, this message translates to:
  /// **'Check what your child does already. Every child is different, and a late skill is not a diagnosis.'**
  String get milestonesIntro;

  /// No description provided for @milestonesProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} milestones checked'**
  String milestonesProgress(String done, String total);

  /// No description provided for @redFlagsCta.
  ///
  /// In en, this message translates to:
  /// **'When to ask a professional'**
  String get redFlagsCta;

  /// No description provided for @redFlagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk to a professional if'**
  String get redFlagsTitle;

  /// No description provided for @redFlagsIntro.
  ///
  /// In en, this message translates to:
  /// **'These signs are worth a check with a speech and language therapist or your child\'s doctor. Asking early is never wrong.'**
  String get redFlagsIntro;

  /// No description provided for @redFlagsFooter.
  ///
  /// In en, this message translates to:
  /// **'This app is a guide for parents, not a medical tool. Only a qualified professional can assess a child.'**
  String get redFlagsFooter;

  /// No description provided for @activitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activitiesTitle;

  /// No description provided for @activitiesIntro.
  ///
  /// In en, this message translates to:
  /// **'Everyday play, built around what you already do. Filter by age or by what you want to grow.'**
  String get activitiesIntro;

  /// No description provided for @filterAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get filterAge;

  /// No description provided for @filterGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal'**
  String get filterGoal;

  /// No description provided for @allAges.
  ///
  /// In en, this message translates to:
  /// **'All ages'**
  String get allAges;

  /// No description provided for @allGoals.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get allGoals;

  /// No description provided for @activityWhy.
  ///
  /// In en, this message translates to:
  /// **'Why it works'**
  String get activityWhy;

  /// No description provided for @activitySteps.
  ///
  /// In en, this message translates to:
  /// **'How to do it'**
  String get activitySteps;

  /// No description provided for @activityTip.
  ///
  /// In en, this message translates to:
  /// **'One tip'**
  String get activityTip;

  /// No description provided for @activityDoneLabel.
  ///
  /// In en, this message translates to:
  /// **'You marked this done on {date}'**
  String activityDoneLabel(String date);

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'More activities are locked'**
  String get lockedTitle;

  /// No description provided for @lockedBody.
  ///
  /// In en, this message translates to:
  /// **'{open} of {total} activities are open. {locked} are locked.'**
  String lockedBody(num open, num total, num locked);

  /// No description provided for @unlockPro.
  ///
  /// In en, this message translates to:
  /// **'Open Pro'**
  String get unlockPro;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad: open 10 more activities'**
  String get watchAd;

  /// No description provided for @adLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading the ad'**
  String get adLoading;

  /// No description provided for @adFailed.
  ///
  /// In en, this message translates to:
  /// **'The ad is not ready. Try again in a minute.'**
  String get adFailed;

  /// No description provided for @rewardedDismissed.
  ///
  /// In en, this message translates to:
  /// **'The ad was closed before it finished.'**
  String get rewardedDismissed;

  /// No description provided for @rewardedConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad?'**
  String get rewardedConfirmTitle;

  /// No description provided for @rewardedConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'10 more locked activities open on this device, and they stay open.'**
  String get rewardedConfirmBody;

  /// No description provided for @watchNow.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get watchNow;

  /// No description provided for @proLockedNote.
  ///
  /// In en, this message translates to:
  /// **'Free plan: part of every age band, all milestones and 30 words. Watch a short ad to open 10 more activities.'**
  String get proLockedNote;

  /// No description provided for @band0_6.
  ///
  /// In en, this message translates to:
  /// **'0 to 6 months'**
  String get band0_6;

  /// No description provided for @band6_12.
  ///
  /// In en, this message translates to:
  /// **'6 to 12 months'**
  String get band6_12;

  /// No description provided for @band12_18.
  ///
  /// In en, this message translates to:
  /// **'12 to 18 months'**
  String get band12_18;

  /// No description provided for @band18_24.
  ///
  /// In en, this message translates to:
  /// **'18 to 24 months'**
  String get band18_24;

  /// No description provided for @band2_3.
  ///
  /// In en, this message translates to:
  /// **'2 to 3 years'**
  String get band2_3;

  /// No description provided for @band3_4.
  ///
  /// In en, this message translates to:
  /// **'3 to 4 years'**
  String get band3_4;

  /// No description provided for @msMonthsBand.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to, plural, =1{1 month} other{{to} months}}'**
  String msMonthsBand(int from, num to);

  /// No description provided for @progressStreak.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{day in a row} other{days in a row}}'**
  String progressStreak(num n);

  /// No description provided for @progressWords.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{word logged} other{words logged}}'**
  String progressWords(num n);

  /// No description provided for @progressActivities.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{activity done} other{activities done}}'**
  String progressActivities(num n);

  /// No description provided for @recentWords.
  ///
  /// In en, this message translates to:
  /// **'Recent words'**
  String get recentWords;

  /// No description provided for @childProfile.
  ///
  /// In en, this message translates to:
  /// **'Child profile'**
  String get childProfile;

  /// No description provided for @childName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get childName;

  /// No description provided for @childAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get childAge;

  /// No description provided for @editChild.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editChild;

  /// No description provided for @ageMonths.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 month} other{{n} months}}'**
  String ageMonths(num n);

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{y, plural, =1{1 year} other{{y} years}} {m, plural, =1{1 month} other{{m} months}}'**
  String ageYears(num y, num m);

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get reminderTitle;

  /// No description provided for @reminderBody.
  ///
  /// In en, this message translates to:
  /// **'One short nudge to do one activity with your child.'**
  String get reminderBody;

  /// No description provided for @reminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder on at {time}'**
  String reminderOn(String time);

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Reminder off'**
  String get reminderOff;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for this app in the system settings.'**
  String get reminderDenied;

  /// No description provided for @proTitle.
  ///
  /// In en, this message translates to:
  /// **'Pro'**
  String get proTitle;

  /// No description provided for @proBody.
  ///
  /// In en, this message translates to:
  /// **'The full activity library and unlimited words.'**
  String get proBody;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restore;

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored.'**
  String get restoreDone;

  /// No description provided for @restoreNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing to restore on this account.'**
  String get restoreNone;

  /// No description provided for @purchaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store is not reachable right now.'**
  String get purchaseUnavailable;

  /// No description provided for @planWeekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get planWeekly;

  /// No description provided for @planMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get planMonthly;

  /// No description provided for @planYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get planYearly;

  /// No description provided for @planYearlyDiscount.
  ///
  /// In en, this message translates to:
  /// **'Yearly, special price'**
  String get planYearlyDiscount;

  /// No description provided for @planLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime'**
  String get planLifetime;

  /// No description provided for @planLifetimeDiscount.
  ///
  /// In en, this message translates to:
  /// **'Lifetime, special price'**
  String get planLifetimeDiscount;

  /// No description provided for @planPerWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get planPerWeek;

  /// No description provided for @planPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get planPerMonth;

  /// No description provided for @planPerYear.
  ///
  /// In en, this message translates to:
  /// **'per year'**
  String get planPerYear;

  /// No description provided for @planOnce.
  ///
  /// In en, this message translates to:
  /// **'one time'**
  String get planOnce;

  /// No description provided for @benefitLibrary.
  ///
  /// In en, this message translates to:
  /// **'All {count} activities, every age band'**
  String benefitLibrary(int count);

  /// No description provided for @benefitWords.
  ///
  /// In en, this message translates to:
  /// **'Unlimited words'**
  String get benefitWords;

  /// No description provided for @benefitAds.
  ///
  /// In en, this message translates to:
  /// **'Remove all ads'**
  String get benefitAds;

  /// No description provided for @benefitDevices.
  ///
  /// In en, this message translates to:
  /// **'Restore on your other devices'**
  String get benefitDevices;

  /// No description provided for @termsNote.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically until cancelled. Manage or cancel in your store account.'**
  String get termsNote;

  /// No description provided for @homeTab.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeTab;

  /// No description provided for @activitiesTab.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activitiesTab;

  /// No description provided for @milestonesTab.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get milestonesTab;

  /// No description provided for @wordsTab.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get wordsTab;

  /// No description provided for @dayTipTitle.
  ///
  /// In en, this message translates to:
  /// **'Talk tip'**
  String get dayTipTitle;

  /// No description provided for @dayTipBody.
  ///
  /// In en, this message translates to:
  /// **'Narrate what you are doing in short sentences. Your child needs to hear the words while the action happens.'**
  String get dayTipBody;

  /// No description provided for @addWordCta.
  ///
  /// In en, this message translates to:
  /// **'Log it'**
  String get addWordCta;

  /// No description provided for @wordSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get wordSaved;

  /// No description provided for @wordDuplicate.
  ///
  /// In en, this message translates to:
  /// **'That word is already in the list.'**
  String get wordDuplicate;

  /// No description provided for @emptyWord.
  ///
  /// In en, this message translates to:
  /// **'Write the word first.'**
  String get emptyWord;

  /// No description provided for @weekReport.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get weekReport;

  /// No description provided for @wordsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 new word this week} other{{n} new words this week}}'**
  String wordsThisWeek(num n);

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day in a row} other{{n} days in a row}}'**
  String streakDays(num n);

  /// No description provided for @activityOfDay.
  ///
  /// In en, this message translates to:
  /// **'Suggested now'**
  String get activityOfDay;

  /// No description provided for @redFlagsHeader.
  ///
  /// In en, this message translates to:
  /// **'Worth a check'**
  String get redFlagsHeader;

  /// No description provided for @medicalNote.
  ///
  /// In en, this message translates to:
  /// **'Not medical advice'**
  String get medicalNote;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches this filter.'**
  String get noResults;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search activities'**
  String get searchHint;

  /// No description provided for @settingsTab.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// No description provided for @proActive.
  ///
  /// In en, this message translates to:
  /// **'Pro is active'**
  String get proActive;

  /// No description provided for @wordsAll.
  ///
  /// In en, this message translates to:
  /// **'All words'**
  String get wordsAll;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @activitiesDone.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 activity done} other{{n} activities done}}'**
  String activitiesDone(num n);

  /// No description provided for @firstYearNote.
  ///
  /// In en, this message translates to:
  /// **'Birth date is used only to choose age bands and stays on this device.'**
  String get firstYearNote;

  /// No description provided for @rateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate this app'**
  String get rateApp;

  /// No description provided for @adLabel.
  ///
  /// In en, this message translates to:
  /// **'Ad'**
  String get adLabel;

  /// No description provided for @continueFree.
  ///
  /// In en, this message translates to:
  /// **'Continue with the free plan'**
  String get continueFree;

  /// No description provided for @discountTitle.
  ///
  /// In en, this message translates to:
  /// **'One more thing'**
  String get discountTitle;

  /// No description provided for @discountBody.
  ///
  /// In en, this message translates to:
  /// **'This is a special lower price. A subscription still renews at the regular price unless you cancel. Lifetime is one payment and never renews.'**
  String get discountBody;

  /// No description provided for @planAutoRenew.
  ///
  /// In en, this message translates to:
  /// **'Renews automatically'**
  String get planAutoRenew;

  /// No description provided for @planOneTime.
  ///
  /// In en, this message translates to:
  /// **'One payment'**
  String get planOneTime;

  /// No description provided for @proBilling.
  ///
  /// In en, this message translates to:
  /// **'Payment goes through your store account. Cancel any time in the store settings.'**
  String get proBilling;

  /// No description provided for @proBuy.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get proBuy;

  /// No description provided for @proError.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Try again in a moment.'**
  String get proError;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @rewardedFailed.
  ///
  /// In en, this message translates to:
  /// **'The ad did not finish. Nothing was unlocked.'**
  String get rewardedFailed;

  /// No description provided for @privacyBody.
  ///
  /// In en, this message translates to:
  /// **'This app keeps everything on your phone. The child\'s name, birth date, the activities you check, the milestones you check and the words you log are stored in the app\'s own storage on this device. We do not have an account system and we never receive that data.\n\nThe app shows ads through Google AdMob. The ads are not personalised: the app does not track you, does not ask for tracking permission, and AdMob receives only what it needs to show and measure a non-personalised ad, under Google\'s own privacy policy. Purchasing Pro removes every ad. The app does not ask for your location, your contacts, your camera or your microphone.\n\nIf you write to us, we see the message you send and nothing else. Deleting the app deletes everything it stored on the device.'**
  String get privacyBody;

  /// No description provided for @termsBody.
  ///
  /// In en, this message translates to:
  /// **'This app is a guide for parents and carers. It is not a medical device and it does not diagnose anything. Milestones are general guidance: children develop at different speeds, and only a qualified professional can assess a child.\n\nThe activities are suggestions for everyday play. You stay responsible for supervising your child, for the safety of the objects you use and for choosing activities that suit your child.\n\nPro is sold through Google Play or the App Store. Subscriptions renew automatically until cancelled, and you can cancel in your store account. Prices are shown by the store before you pay. Nothing in this app is a promise of a particular result.'**
  String get termsBody;

  /// No description provided for @watchAdUnlock.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to open 10 more activities'**
  String get watchAdUnlock;

  /// No description provided for @startActivity.
  ///
  /// In en, this message translates to:
  /// **'Start activity'**
  String get startActivity;

  /// No description provided for @nextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get nextStep;

  /// No description provided for @todayPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get todayPlanTitle;

  /// No description provided for @planProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String planProgress(Object done, Object total);

  /// No description provided for @wordsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your child\'s words'**
  String get wordsTitle;

  /// No description provided for @wordsDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{today} =1{yesterday} other{{n} days ago}}'**
  String wordsDaysAgo(num n);

  /// single-letter weekday initial
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get wdSun;

  /// single-letter weekday initial
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get wdMon;

  /// single-letter weekday initial
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get wdTue;

  /// single-letter weekday initial
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get wdWed;

  /// single-letter weekday initial
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get wdThu;

  /// single-letter weekday initial
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get wdFri;

  /// single-letter weekday initial
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get wdSat;

  /// No description provided for @milestonesSource.
  ///
  /// In en, this message translates to:
  /// **'Paraphrased from the CDC\'s \"Learn the Signs. Act Early.\" checklists, 2022 revision.'**
  String get milestonesSource;

  /// No description provided for @upgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgradeTitle;

  /// No description provided for @freeCountLine.
  ///
  /// In en, this message translates to:
  /// **'{open} of {total} open · {locked} locked'**
  String freeCountLine(num open, num total, num locked);

  /// No description provided for @rewardedWordsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can log 10 more words on this device, and they stay available.'**
  String get rewardedWordsConfirmBody;

  /// No description provided for @wordLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'The word list is full'**
  String get wordLimitTitle;

  /// No description provided for @wordLimitBody.
  ///
  /// In en, this message translates to:
  /// **'The free plan holds {limit} words. Go Pro for unlimited words, or watch a short ad to add 10 more.'**
  String wordLimitBody(num limit);

  /// No description provided for @editWord.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editWord;

  /// No description provided for @deleteWord.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteWord;

  /// No description provided for @editWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit word'**
  String get editWordTitle;

  /// No description provided for @deleteWordTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this word?'**
  String get deleteWordTitle;

  /// No description provided for @deleteWordBody.
  ///
  /// In en, this message translates to:
  /// **'\"{word}\" will be removed from the list.'**
  String deleteWordBody(String word);

  /// No description provided for @wordsHint.
  ///
  /// In en, this message translates to:
  /// **'You can fix or remove any word with the Edit and Delete buttons under it.'**
  String get wordsHint;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @privacyOptions.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get privacyOptions;

  /// No description provided for @privacyOptionsHint.
  ///
  /// In en, this message translates to:
  /// **'Change your ad consent choices'**
  String get privacyOptionsHint;

  /// No description provided for @emailCta.
  ///
  /// In en, this message translates to:
  /// **'Email support'**
  String get emailCta;

  /// No description provided for @weeklyGoal.
  ///
  /// In en, this message translates to:
  /// **'This week: {done} of {goal} new words'**
  String weeklyGoal(int done, int goal);

  /// No description provided for @qaTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents ask'**
  String get qaTitle;

  /// No description provided for @qaIntro.
  ///
  /// In en, this message translates to:
  /// **'Short answers to the questions parents ask most.'**
  String get qaIntro;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Monthly report'**
  String get reportTitle;

  /// No description provided for @shareReport.
  ///
  /// In en, this message translates to:
  /// **'Share report for family or doctor'**
  String get shareReport;

  /// No description provided for @hearWord.
  ///
  /// In en, this message translates to:
  /// **'Hear the word'**
  String get hearWord;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
