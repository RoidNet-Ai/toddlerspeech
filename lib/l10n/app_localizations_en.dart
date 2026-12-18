// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Toddler Speech';

  @override
  String get settings => 'Settings';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get system => 'System';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get privacy => 'App privacy';

  @override
  String get terms => 'Terms and disclaimer';

  @override
  String get developer => 'Made by RoidNet';

  @override
  String get fullTerms => 'Open RoidNet terms in a browser';

  @override
  String get portfolioPrivacy => 'Open the general RoidNet policy in a browser';

  @override
  String get cannotOpen => 'Could not open the link.';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get tryAgain => 'Try again';

  @override
  String get delete => 'Remove';

  @override
  String get ourApps => 'Our other apps';

  @override
  String get contact => 'Contact us';

  @override
  String get whatsappCta => 'Message us on WhatsApp';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get welcomeTitle => 'Help your child find their words';

  @override
  String welcomeBody(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count play-based activities',
      one: '1 play-based activity',
    );
    return 'A speech and language coach for parents. Milestones by age, $_temp0 that need nothing special, and a tracker for every new word.';
  }

  @override
  String get childNameLabel => 'Your child\'s name';

  @override
  String get childNameHint => 'For example: Adam';

  @override
  String get birthLabel => 'Date of birth';

  @override
  String get birthHint => 'Used to pick the right age band';

  @override
  String get bilingualLabel => 'Two languages at home';

  @override
  String get bilingualHint => 'Adds bilingual activities and advice';

  @override
  String get startButton => 'Start';

  @override
  String get skipForNow => 'Not now';

  @override
  String homeEyebrow(String name) {
    return 'Today with $name';
  }

  @override
  String get homeTitle => 'Play together';

  @override
  String get homeIntro => 'Pick a short activity.';

  @override
  String get planEmpty => 'No activities for this age band yet.';

  @override
  String get planDone => 'All three done today. Come back tomorrow.';

  @override
  String activityMinutes(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String get goalListening => 'Listening';

  @override
  String get goalUnderstanding => 'Understanding';

  @override
  String get goalFirstwords => 'First words';

  @override
  String get goalSounds => 'Speech sounds';

  @override
  String get goalPhrases => 'Sentences';

  @override
  String get goalConversation => 'Conversation';

  @override
  String get goalBilingual => 'Two languages';

  @override
  String get markDone => 'Mark as done';

  @override
  String get doneToday => 'Done today';

  @override
  String wordsLogged(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n words logged',
      one: '1 word logged',
    );
    return '$_temp0';
  }

  @override
  String get wordOfDay => 'Word of the day';

  @override
  String get addWord => 'Add a word';

  @override
  String get wordHint => 'What did your child say?';

  @override
  String get wordListTitle => 'Your child\'s words';

  @override
  String get wordEmpty => 'No words yet. Add the first one when it comes.';

  @override
  String wordCount(num n, num limit) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n of $limit words free',
      one: '1 of $limit words free',
    );
    return '$_temp0';
  }

  @override
  String get suggestedTitle => 'Words children learn first';

  @override
  String get addSuggested => 'Add';

  @override
  String get catPeople => 'People';

  @override
  String get catFood => 'Food and drink';

  @override
  String get catAnimals => 'Animals';

  @override
  String get catBody => 'Body';

  @override
  String get catToys => 'Toys';

  @override
  String get catHome => 'Home';

  @override
  String get catActions => 'Action words';

  @override
  String get catDescribing => 'Describing';

  @override
  String get catOutside => 'Outside';

  @override
  String get catNumbers => 'Numbers';

  @override
  String get catColors => 'Colors';

  @override
  String get milestonesTitle => 'Milestones';

  @override
  String get milestonesIntro =>
      'Check what your child does already. Every child is different, and a late skill is not a diagnosis.';

  @override
  String milestonesProgress(String done, String total) {
    return '$done of $total milestones checked';
  }

  @override
  String get redFlagsCta => 'When to ask a professional';

  @override
  String get redFlagsTitle => 'Talk to a professional if';

  @override
  String get redFlagsIntro =>
      'These signs are worth a check with a speech and language therapist or your child\'s doctor. Asking early is never wrong.';

  @override
  String get redFlagsFooter =>
      'This app is a guide for parents, not a medical tool. Only a qualified professional can assess a child.';

  @override
  String get activitiesTitle => 'Activities';

  @override
  String get activitiesIntro =>
      'Everyday play, built around what you already do. Filter by age or by what you want to grow.';

  @override
  String get filterAge => 'Age';

  @override
  String get filterGoal => 'Goal';

  @override
  String get allAges => 'All ages';

  @override
  String get allGoals => 'Everything';

  @override
  String get activityWhy => 'Why it works';

  @override
  String get activitySteps => 'How to do it';

  @override
  String get activityTip => 'One tip';

  @override
  String activityDoneLabel(String date) {
    return 'You marked this done on $date';
  }

  @override
  String get lockedTitle => 'More activities are locked';

  @override
  String lockedBody(num open, num total, num locked) {
    return '$open of $total activities are open. $locked are locked.';
  }

  @override
  String get unlockPro => 'Open Pro';

  @override
  String get watchAd => 'Watch an ad: open 10 more activities';

  @override
  String get adLoading => 'Loading the ad';

  @override
  String get adFailed => 'The ad is not ready. Try again in a minute.';

  @override
  String get rewardedDismissed => 'The ad was closed before it finished.';

  @override
  String get rewardedConfirmTitle => 'Watch a short ad?';

  @override
  String get rewardedConfirmBody =>
      '10 more locked activities open on this device, and they stay open.';

  @override
  String get watchNow => 'Watch';

  @override
  String get proLockedNote =>
      'Free plan: part of every age band, all milestones and 30 words. Watch a short ad to open 10 more activities.';

  @override
  String get band0_6 => '0 to 6 months';

  @override
  String get band6_12 => '6 to 12 months';

  @override
  String get band12_18 => '12 to 18 months';

  @override
  String get band18_24 => '18 to 24 months';

  @override
  String get band2_3 => '2 to 3 years';

  @override
  String get band3_4 => '3 to 4 years';

  @override
  String msMonthsBand(int from, num to) {
    String _temp0 = intl.Intl.pluralLogic(
      to,
      locale: localeName,
      other: '$to months',
      one: '1 month',
    );
    return '$from to $_temp0';
  }

  @override
  String progressStreak(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String progressWords(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'words logged',
      one: 'word logged',
    );
    return '$_temp0';
  }

  @override
  String progressActivities(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'activities done',
      one: 'activity done',
    );
    return '$_temp0';
  }

  @override
  String get recentWords => 'Recent words';

  @override
  String get childProfile => 'Child profile';

  @override
  String get childName => 'Name';

  @override
  String get childAge => 'Age';

  @override
  String get editChild => 'Edit';

  @override
  String ageMonths(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String ageYears(num y, num m) {
    String _temp0 = intl.Intl.pluralLogic(
      y,
      locale: localeName,
      other: '$y years',
      one: '1 year',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m months',
      one: '1 month',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get reminderTitle => 'Daily reminder';

  @override
  String get reminderBody =>
      'One short nudge to do one activity with your child.';

  @override
  String reminderOn(String time) {
    return 'Reminder on at $time';
  }

  @override
  String get reminderOff => 'Reminder off';

  @override
  String get reminderDenied =>
      'Notifications are turned off for this app in the system settings.';

  @override
  String get proTitle => 'Pro';

  @override
  String get proBody => 'The full activity library and unlimited words.';

  @override
  String get restore => 'Restore purchases';

  @override
  String get restoreDone => 'Purchases restored.';

  @override
  String get restoreNone => 'Nothing to restore on this account.';

  @override
  String get purchaseUnavailable => 'The store is not reachable right now.';

  @override
  String get planWeekly => 'Weekly';

  @override
  String get planMonthly => 'Monthly';

  @override
  String get planYearly => 'Yearly';

  @override
  String get planYearlyDiscount => 'Yearly, special price';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String get planLifetimeDiscount => 'Lifetime, special price';

  @override
  String get planPerWeek => 'per week';

  @override
  String get planPerMonth => 'per month';

  @override
  String get planPerYear => 'per year';

  @override
  String get planOnce => 'one time';

  @override
  String benefitLibrary(int count) {
    return 'All $count activities, every age band';
  }

  @override
  String get benefitWords => 'Unlimited words';

  @override
  String get benefitAds => 'Remove all ads';

  @override
  String get benefitDevices => 'Restore on your other devices';

  @override
  String get termsNote =>
      'Subscriptions renew automatically until cancelled. Manage or cancel in your store account.';

  @override
  String get homeTab => 'Today';

  @override
  String get activitiesTab => 'Activities';

  @override
  String get milestonesTab => 'Milestones';

  @override
  String get wordsTab => 'Words';

  @override
  String get dayTipTitle => 'Talk tip';

  @override
  String get dayTipBody =>
      'Narrate what you are doing in short sentences. Your child needs to hear the words while the action happens.';

  @override
  String get addWordCta => 'Log it';

  @override
  String get wordSaved => 'Saved.';

  @override
  String get wordDuplicate => 'That word is already in the list.';

  @override
  String get emptyWord => 'Write the word first.';

  @override
  String get weekReport => 'This week';

  @override
  String wordsThisWeek(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n new words this week',
      one: '1 new word this week',
    );
    return '$_temp0';
  }

  @override
  String streakDays(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get activityOfDay => 'Suggested now';

  @override
  String get redFlagsHeader => 'Worth a check';

  @override
  String get medicalNote => 'Not medical advice';

  @override
  String get noResults => 'Nothing matches this filter.';

  @override
  String get searchHint => 'Search activities';

  @override
  String get settingsTab => 'Settings';

  @override
  String get proActive => 'Pro is active';

  @override
  String get wordsAll => 'All words';

  @override
  String get progressTitle => 'Progress';

  @override
  String activitiesDone(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n activities done',
      one: '1 activity done',
    );
    return '$_temp0';
  }

  @override
  String get firstYearNote =>
      'Birth date is used only to choose age bands and stays on this device.';

  @override
  String get rateApp => 'Rate this app';

  @override
  String get adLabel => 'Ad';

  @override
  String get continueFree => 'Continue with the free plan';

  @override
  String get discountTitle => 'One more thing';

  @override
  String get discountBody =>
      'This is a special lower price. A subscription still renews at the regular price unless you cancel. Lifetime is one payment and never renews.';

  @override
  String get planAutoRenew => 'Renews automatically';

  @override
  String get planOneTime => 'One payment';

  @override
  String get proBilling =>
      'Payment goes through your store account. Cancel any time in the store settings.';

  @override
  String get proBuy => 'Continue';

  @override
  String get proError =>
      'The purchase did not go through. Try again in a moment.';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get rewardedFailed => 'The ad did not finish. Nothing was unlocked.';

  @override
  String get privacyBody =>
      'This app keeps everything on your phone. The child\'s name, birth date, the activities you check, the milestones you check and the words you log are stored in the app\'s own storage on this device. We do not have an account system and we never receive that data.\n\nThe app shows ads through Google AdMob. The ads are not personalised: the app does not track you, does not ask for tracking permission, and AdMob receives only what it needs to show and measure a non-personalised ad, under Google\'s own privacy policy. Purchasing Pro removes every ad. The app does not ask for your location, your contacts, your camera or your microphone.\n\nIf you write to us, we see the message you send and nothing else. Deleting the app deletes everything it stored on the device.';

  @override
  String get termsBody =>
      'This app is a guide for parents and carers. It is not a medical device and it does not diagnose anything. Milestones are general guidance: children develop at different speeds, and only a qualified professional can assess a child.\n\nThe activities are suggestions for everyday play. You stay responsible for supervising your child, for the safety of the objects you use and for choosing activities that suit your child.\n\nPro is sold through Google Play or the App Store. Subscriptions renew automatically until cancelled, and you can cancel in your store account. Prices are shown by the store before you pay. Nothing in this app is a promise of a particular result.';

  @override
  String get watchAdUnlock => 'Watch an ad to open 10 more activities';

  @override
  String get startActivity => 'Start activity';

  @override
  String get nextStep => 'Next step';

  @override
  String get todayPlanTitle => 'Today\'s plan';

  @override
  String planProgress(Object done, Object total) {
    return '$done of $total done';
  }

  @override
  String get wordsTitle => 'Your child\'s words';

  @override
  String wordsDaysAgo(num n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: 'yesterday',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String get wdSun => 'Sun';

  @override
  String get wdMon => 'Mon';

  @override
  String get wdTue => 'Tue';

  @override
  String get wdWed => 'Wed';

  @override
  String get wdThu => 'Thu';

  @override
  String get wdFri => 'Fri';

  @override
  String get wdSat => 'Sat';

  @override
  String get milestonesSource =>
      'Paraphrased from the CDC\'s \"Learn the Signs. Act Early.\" checklists, 2022 revision.';

  @override
  String get upgradeTitle => 'Upgrade';

  @override
  String freeCountLine(num open, num total, num locked) {
    return '$open of $total open · $locked locked';
  }

  @override
  String get rewardedWordsConfirmBody =>
      'You can log 10 more words on this device, and they stay available.';

  @override
  String get wordLimitTitle => 'The word list is full';

  @override
  String wordLimitBody(num limit) {
    return 'The free plan holds $limit words. Go Pro for unlimited words, or watch a short ad to add 10 more.';
  }

  @override
  String get editWord => 'Edit';

  @override
  String get deleteWord => 'Delete';

  @override
  String get editWordTitle => 'Edit word';

  @override
  String get deleteWordTitle => 'Delete this word?';

  @override
  String deleteWordBody(String word) {
    return '\"$word\" will be removed from the list.';
  }

  @override
  String get wordsHint =>
      'You can fix or remove any word with the Edit and Delete buttons under it.';

  @override
  String get gotIt => 'Got it';

  @override
  String get privacyOptions => 'Ad privacy choices';

  @override
  String get privacyOptionsHint => 'Change your ad consent choices';

  @override
  String get emailCta => 'Email support';

  @override
  String weeklyGoal(int done, int goal) {
    return 'This week: $done of $goal new words';
  }

  @override
  String get qaTitle => 'Parents ask';

  @override
  String get qaIntro => 'Short answers to the questions parents ask most.';

  @override
  String get reportTitle => 'Monthly report';

  @override
  String get shareReport => 'Share report for family or doctor';

  @override
  String get hearWord => 'Hear the word';
}
