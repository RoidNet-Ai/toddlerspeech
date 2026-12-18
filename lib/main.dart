import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ads/ads_init.dart';
import 'ads/banner_ad_bar.dart';
import 'ads/fullscreen_ads.dart';
import 'ads/native_ad_card.dart';
import 'app_config.dart';
import 'art.dart';
import 'flow.dart';
import 'iap_config.dart';
import 'l10n/app_localizations.dart';
import 'pro.dart';
import 'review_prompt.dart';
import 'services/reminder.dart';
import 'speech.dart';
import 'tts.dart';
import 'ui_shared.dart';
import 'upgrade/pro_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(AdsInit.start().then((_) => FullScreenAds.preloadAll()));
  unawaited(ProStore.instance.start());
  unawaited(Reminder.init());
  runApp(
    ProviderScope(
      overrides: [
        proLibraryCountProvider.overrideWith(
          (ref) => ref.watch(contentProvider).asData?.value.activities.length,
        ),
      ],
      child: const SpeechApp(),
    ),
  );
}

final contentProvider = FutureProvider<Content>(
  (ref) => Content.load(rootBundle),
);

final speechProvider = NotifierProvider<SpeechNotifier, SpeechState>(
  SpeechNotifier.new,
);

/// The child's profile and everything the parent has done, kept on device.
class SpeechNotifier extends Notifier<SpeechState> {
  static const storageKey = 'roidnet.speech.v1';

  @override
  SpeechState build() => const SpeechState();

  Future<void> restore() async {
    try {
      final raw = await SharedPreferencesAsync().getString(storageKey);
      if (raw == null || !ref.mounted) return;
      state = SpeechState.decode(raw);
    } catch (_) {
      // A corrupt record must not lock the parent out of the app.
    }
  }

  void _save(SpeechState next) {
    state = next;
    try {
      unawaited(
        SharedPreferencesAsync()
            .setString(storageKey, next.encode())
            .catchError((_) {}),
      );
    } catch (_) {
      // Storage unavailable (e.g. in tests): keep the in-memory state.
    }
  }

  void markDone(String id) => _save(state.withActivityDone(id, appClock()));

  void setChild({String? name, DateTime? birth, bool? bilingual}) => _save(
    state.copyWith(
      childName: name ?? state.childName,
      birth: birth ?? state.birth,
      bilingual: bilingual ?? state.bilingual,
    ),
  );

  void finishOnboarding() => _save(state.copyWith(onboarded: true));

  void toggleMilestone(String id, bool value) =>
      _save(state.withMilestone(id, value));

  /// Add a word, enforcing the free limit here (not only in the UI):
  /// [limit] is the free cap plus rewarded bonus, or null for Pro.
  bool addWord(String word, {required int? limit}) {
    final clean = word.trim();
    if (clean.isEmpty) return false;
    if (limit != null && state.words.length >= limit) return false;
    if (state.words.any((w) => w.word.toLowerCase() == clean.toLowerCase())) {
      return false;
    }
    _save(state.withWord(clean, appClock()));
    return true;
  }

  bool editWord(int index, String word) {
    final clean = word.trim();
    if (clean.isEmpty) return false;
    final duplicate = state.words.indexed.any(
      (e) => e.$1 != index && e.$2.word.toLowerCase() == clean.toLowerCase(),
    );
    if (duplicate) return false;
    _save(state.withWordEdited(index, clean));
    return true;
  }

  void removeWord(int index) {
    final next = [...state.words]..removeAt(index);
    _save(state.copyWith(words: next));
  }

  void dismissWordsHint() => _save(state.copyWith(wordsHintSeen: true));
}

/// Ask first, then show one rewarded ad. An earned ad permanently opens
/// 10 more locked activities, or 10 more word slots when [forWords].
/// Returns true only when the reward was earned.
Future<bool> watchRewarded(
  BuildContext context,
  WidgetRef ref, {
  bool forWords = false,
}) async {
  final l = context.l;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l.rewardedConfirmTitle),
      content: Text(
        forWords ? ctx.l.rewardedWordsConfirmBody : ctx.l.rewardedConfirmBody,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ctx.l.watchNow),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return false;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l.adLoading), duration: const Duration(seconds: 2)),
  );
  final outcome = await FullScreenAds.showRewarded();
  if (!context.mounted) return false;
  switch (outcome) {
    case RewardedOutcome.earned:
      final notifier = ref.read(rewardedUnlocksProvider.notifier);
      if (forWords) {
        await notifier.unlockWords();
      } else {
        await notifier.unlockActivities();
      }
      return true;
    case RewardedOutcome.dismissed:
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.rewardedDismissed)));
      return false;
    case RewardedOutcome.failed:
    case RewardedOutcome.unavailable:
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.adFailed)));
      return false;
  }
}

class SpeechApp extends ConsumerStatefulWidget {
  const SpeechApp({super.key});
  @override
  ConsumerState<SpeechApp> createState() => _AppState();
}

class _AppState extends ConsumerState<SpeechApp>
    with WidgetsBindingObserver {
  late final GoRouter router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Shell()),
      GoRoute(path: '/settings', builder: (_, _) => const Shell(tab: 4)),
      GoRoute(
        path: '/privacy',
        builder: (_, _) => const PolicyPage(terms: false),
      ),
      GoRoute(path: '/terms', builder: (_, _) => const PolicyPage(terms: true)),
      GoRoute(
        path: '/activity/:id',
        builder: (_, state) => ActivityPage(id: state.pathParameters['id']!),
      ),
      GoRoute(path: '/redflags', builder: (_, _) => const RedFlagsPage()),
      GoRoute(path: '/progress', builder: (_, _) => const ProgressPage()),
      GoRoute(path: '/qa', builder: (_, _) => const QaPage()),
    ],
  );

  @override
  void initState() {
    super.initState();
    // App-open ads on return from the background (warm start only; the
    // caps and the first-launch/onboarding guards live in FullScreenAds).
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(languageProvider.notifier).restore();
      ref.read(appearanceProvider.notifier).restore();
      ref.read(speechProvider.notifier).restore();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        FullScreenAds.onPaused();
      case AppLifecycleState.resumed:
        unawaited(
          FullScreenAds.onResumed(
            onboardingDone: ref.read(speechProvider).onboarded,
          ),
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    locale: Locale(ref.watch(languageProvider)),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildTheme(
      Brightness.light,
      arabic: ref.watch(languageProvider) == 'ar',
    ),
    darkTheme: buildTheme(
      Brightness.dark,
      arabic: ref.watch(languageProvider) == 'ar',
    ),
    themeMode: switch (ref.watch(appearanceProvider)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    },
    routerConfig: router,
  );
}

IconData goalIcon(String goal) => switch (goal) {
  'listening' => Icons.hearing_outlined,
  'understanding' => Icons.lightbulb_outline,
  'firstwords' => Icons.chat_bubble_outline,
  'sounds' => Icons.graphic_eq,
  'phrases' => Icons.format_quote,
  'conversation' => Icons.forum_outlined,
  'bilingual' => Icons.translate,
  _ => Icons.star_outline,
};

String goalLabel(BuildContext c, String goal) => switch (goal) {
  'listening' => c.l.goalListening,
  'understanding' => c.l.goalUnderstanding,
  'firstwords' => c.l.goalFirstwords,
  'sounds' => c.l.goalSounds,
  'phrases' => c.l.goalPhrases,
  'conversation' => c.l.goalConversation,
  'bilingual' => c.l.goalBilingual,
  _ => goal,
};

/// Milestone bands carry a month range (m0_3 .. m36_48) and need their own
/// label; the activity bands stop at three years.
String msBandLabel(BuildContext c, String band) {
  final range = band.replaceFirst('m', '').split('_');
  if (range.length != 2) return c.l.band3_4;
  final from = int.tryParse(range[0]);
  final to = int.tryParse(range[1]);
  if (from == null || to == null) return c.l.band3_4;
  return c.l.msMonthsBand(from, to);
}

String bandLabel(BuildContext c, String band) => switch (band) {
  'b0_6' => c.l.band0_6,
  'b6_12' => c.l.band6_12,
  'b12_18' => c.l.band12_18,
  'b18_24' => c.l.band18_24,
  'b2_3' => c.l.band2_3,
  _ => c.l.band3_4,
};

String ageLabel(BuildContext c, int months) {
  if (months < 24) return c.l.ageMonths(months);
  return c.l.ageYears(months ~/ 12, months % 12);
}

String categoryLabel(BuildContext c, String cat) => switch (cat) {
  'people' => c.l.catPeople,
  'food' => c.l.catFood,
  'animals' => c.l.catAnimals,
  'body' => c.l.catBody,
  'toys' => c.l.catToys,
  'home' => c.l.catHome,
  'actions' => c.l.catActions,
  'describing' => c.l.catDescribing,
  'outside' => c.l.catOutside,
  'numbers' => c.l.catNumbers,
  _ => c.l.catColors,
};

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key, this.tab = 0});
  final int tab;
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  late int _tab = widget.tab;

  @override
  void initState() {
    super.initState();
    // The paywall shows once, right after onboarding, when a purchasable
    // offer exists (PurchaseIntro.finish owns the once-only state and
    // stays silent with no store prices). Offers load asynchronously, so
    // try again when they arrive and when onboarding completes.
    ref.listenManual(proOffersProvider, (_, _) => _maybeIntro());
    ref.listenManual(speechProvider, (_, next) {
      if (next.onboarded) _maybeIntro();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeIntro());
  }

  void _maybeIntro() {
    if (!mounted || !ref.read(speechProvider).onboarded) return;
    unawaited(ref.read(purchaseIntroProvider).finish(context));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final state = ref.watch(speechProvider);
    final content = ref.watch(contentProvider);
    if (!state.onboarded) return const Onboarding();
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            // The bar names the app, not the developer: a parent who picks the
            // phone up should see the name they installed.
            Flexible(
              child: Text(
                l.appName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge!.copyWith(
                  fontWeight: FontWeight.w800,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
            const Spacer(),
            Text(
              ageLabel(context, state.months(appClock())),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => setState(() => _tab = 4),
          ),
        ],
      ),
      body: content.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.tryAgain)),
        data: (data) => IndexedStack(
          index: _tab,
          children: [
            TodayTab(content: data),
            ActivitiesTab(content: data),
            MilestonesTab(content: data),
            const WordsTab(),
            const SettingsTab(),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdBar(),
          NavigationBar(
            // Settings is opened from the app bar and has no destination of
            // its own, so the bar keeps a valid index while it is showing.
            selectedIndex: _tab < 4 ? _tab : 0,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.today_outlined),
                label: l.homeTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.extension_outlined),
                label: l.activitiesTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.checklist_outlined),
                label: l.milestonesTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.record_voice_over_outlined),
                label: l.wordsTab,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Onboarding extends ConsumerStatefulWidget {
  const Onboarding({super.key});
  @override
  ConsumerState<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<Onboarding> {
  final _name = TextEditingController();
  DateTime? _birth;
  bool _bilingual = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickBirth() async {
    final now = appClock();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birth ?? now.subtract(const Duration(days: 365)),
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _birth = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppConfig.pageWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConfig.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ArtPanel(subject: 'wave', size: 76),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l.welcomeTitle,
                    style: theme.textTheme.headlineMedium!.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.welcomeBody(
                      ref.watch(contentProvider).asData?.value.activities.length ?? 0,
                    ),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l.childNameLabel,
                      hintText: l.childNameHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _pickBirth,
                    icon: const Icon(Icons.cake_outlined),
                    label: Text(
                      _birth == null
                          ? l.birthLabel
                          : '${l.birthLabel}: ${_birth!.year}-${_birth!.month}-${_birth!.day}',
                    ),
                  ),
                  SwitchListTile(
                    value: _bilingual,
                    onChanged: (v) => setState(() => _bilingual = v),
                    title: Text(l.bilingualLabel),
                    subtitle: Text(l.bilingualHint),
                  ),
                  Text(l.firstYearNote, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () {
                      final notifier = ref.read(speechProvider.notifier);
                      notifier.setChild(
                        name: _name.text.trim(),
                        birth: _birth,
                        bilingual: _bilingual,
                      );
                      notifier.finishOnboarding();
                    },
                    child: Text(l.startButton),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(speechProvider.notifier).finishOnboarding(),
                    child: Text(l.skipForNow),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TodayTab extends ConsumerWidget {
  const TodayTab({super.key, required this.content});
  final Content content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final state = ref.watch(speechProvider);
    final now = appClock();
    // The daily plan is drawn only from activities this install may
    // open, so a locked activity never leaks in through the plan.
    final openIds = openActivityIds(
      content,
      pro: ref.watch(proActiveProvider),
      rewardedExtra: ref.watch(rewardedUnlocksProvider).activities,
    );
    final totalMilestones = content.milestones.length;
    final plan = smartTodayPlan(
      [
        for (final a in content.inBand(state.band(now)))
          if (openIds.contains(a.id)) a,
      ],
      day: dayNumber(now),
      doneIds: state.done,
      milestonesCheckedShare:
          totalMilestones == 0 ? 0 : state.checked.length / totalMilestones,
      wordsLogged: state.words.length,
      bilingual: state.bilingual,
      size: IAPConfig.dailyPlanSize,
    );
    final doneCount = plan.where((a) => state.doneToday(a.id, now)).length;
    final name = state.childName.isEmpty ? l.childNameLabel : state.childName;

    final next = plan.where((a) => !state.doneToday(a.id, now)).firstOrNull;
    final other = plan.where((a) => a.id != next?.id);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        Text(l.homeEyebrow(name), style: theme.textTheme.labelLarge),
        const SizedBox(height: 4),
        Text(l.homeTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 8),
        Text(l.homeIntro, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        if (next != null)
          _TodayFeature(
            activity: next,
            onTap: () => context.push('/activity/${next.id}'),
          )
        else
          SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                ActivityArt(name: plan.isEmpty ? 'sun' : 'star', size: 112),
                Text(
                  plan.isEmpty ? l.planEmpty : l.planDone,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        if (plan.isNotEmpty && next == null)
          const ValueMomentReviewTrigger(),
        if (plan.isNotEmpty) ...[
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l.todayPlanTitle, style: theme.textTheme.titleMedium),
              Text(
                l.planProgress(doneCount, plan.length),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final activity in other) ...[
            _ActivityTile(
              activity: activity,
              done: state.doneToday(activity.id, now),
              onTap: () => context.push('/activity/${activity.id}'),
            ),
            const SizedBox(height: 8),
          ],
        ],
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: Text(
              l.weeklyGoal(
                state.weekCounts(now).fold(0, (a, b) => a + b),
                5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push('/qa'),
          icon: const Icon(Icons.question_answer_outlined),
          label: Text(l.qaTitle),
        ),
        const SizedBox(height: 16),
        Card(
          color: theme.colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ActivityArt(name: 'bubble', size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.wordsTitle, style: theme.textTheme.titleMedium),
                      Text(l.wordsLogged(state.words.length)),
                      Text(l.wordsThisWeek(state.wordsThisWeek(now))),
                      Text(l.streakDays(state.streak)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        ArtTitle(
          title: l.dayTipTitle,
          subject: 'talk',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Text(l.dayTipBody),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.push('/progress'),
          icon: const Icon(Icons.insights_outlined),
          label: Text(l.progressTitle),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.push('/redflags'),
          icon: const Icon(Icons.medical_information_outlined),
          label: Text(l.redFlagsCta),
        ),
      ],
    );
  }
}

/// The next activity is laid out like the first page of a picture book.
class _TodayFeature extends StatelessWidget {
  const _TodayFeature({required this.activity, required this.onTap});
  final Activity activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l = context.l;
    final language = Localizations.localeOf(context).languageCode;
    final name = artForActivity(
      activity.title['en']!,
      activity.goal,
      id: activity.id,
    );
    return Material(
      color: colors.tertiaryContainer,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(AppConfig.pictureRadius),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Center(
                child: ActivityArt(
                  name: name,
                  size: AppConfig.todayPictureSize,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l.activityMinutes(activity.minutes),
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onTertiaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              activity.titleIn(language),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: colors.onTertiaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: onTap, child: Text(l.startActivity)),
          ],
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    super.key,
    required this.activity,
    required this.done,
    required this.onTap,
    this.locked = false,
  });
  final Activity activity;
  final bool done;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppConfig.pictureRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ArtBadge(activity: activity),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity.titleIn(locale),
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${goalLabel(context, activity.goal)} · '
                      '${context.l.activityMinutes(activity.minutes)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                locked
                    ? Icons.lock_outline
                    : done
                    ? Icons.check_circle
                    : Icons.chevron_right,
                color: done && !locked
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The activity's own picture in the list, so a parent scrolling the list sees
/// a bath next to a book next to a pair of shoes instead of one goal icon
/// repeated down the screen.
class _ArtBadge extends StatelessWidget {
  const _ArtBadge({required this.activity});
  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: AppConfig.activityPictureSize,
      height: AppConfig.activityPictureSize,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppConfig.pictureRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Center(
        child: ActivityArt(
          name: artForActivity(
            activity.title['en']!,
            activity.goal,
            id: activity.id,
          ),
          size: AppConfig.activityPictureSize - 8,
        ),
      ),
    );
  }
}

class ActivitiesTab extends ConsumerStatefulWidget {
  const ActivitiesTab({super.key, required this.content});
  final Content content;
  @override
  ConsumerState<ActivitiesTab> createState() => _ActivitiesTabState();
}

class _ActivitiesTabState extends ConsumerState<ActivitiesTab> {
  String _band = '';
  String _goal = '';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final state = ref.watch(speechProvider);
    final pro = ref.watch(proActiveProvider);
    final rewardedExtra = ref.watch(rewardedUnlocksProvider).activities;
    final openIds = openActivityIds(
      widget.content,
      pro: pro,
      rewardedExtra: rewardedExtra,
    );
    final total = widget.content.activities.length;
    final openCount = openIds.length;
    final lockedCount = total - openCount;
    final now = appClock();
    final childBand = state.band(now);
    final matching = [
      for (final a in widget.content.activities)
        if ((_band.isEmpty || a.band == _band) &&
            (_goal.isEmpty || a.goal == _goal) &&
            (_query.isEmpty ||
                a.titleIn(locale).toLowerCase().contains(_query.toLowerCase())))
          a,
    ];
    // The child's own band comes first. A parent whose child is fourteen months
    // should not open this list onto newborn activities; everything else keeps
    // the app's age order behind it.
    final items = <Activity>[
      for (final a in matching)
        if (a.band == childBand) a,
      for (final a in matching)
        if (a.band != childBand) a,
    ];
    // One native ad inside the list, after the first few activities.
    // It collapses to nothing when unfilled and Pro never sees it.
    final nativeAt = (!pro && items.length > 6) ? 6 : -1;
    const padding = EdgeInsets.fromLTRB(
      AppConfig.pagePadding,
      8,
      AppConfig.pagePadding,
      24,
    );
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ArtTitle(title: l.activitiesTitle, subject: 'blocks'),
        const SizedBox(height: 8),
        Text(
          l.activitiesIntro,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        // Open/locked counts, always visible: a parent sees exactly what
        // the free plan holds and what is still locked.
        Text(
          l.freeCountLine(openCount, total, lockedCount),
          style: theme.textTheme.titleMedium!.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        // Rewarded entry, visible before the free tier runs out.
        if (!pro && lockedCount > 0) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => watchRewarded(context, ref),
            icon: const Icon(Icons.play_circle_outline),
            label: Text(l.watchAd),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l.searchHint,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: 12),
        // Two pills instead of two rows of chips: one age, one goal. The
        // filters stay on one line, nothing is cut off at the edge, and the
        // pictures below get the space the chips used to take.
        Row(
          children: [
            Expanded(
              child: _FilterPill(
                value: _band,
                options: [
                  ('', l.allAges),
                  for (final band in bandOrder)
                    (band, bandLabel(context, band)),
                ],
                onPick: (v) => setState(() => _band = v),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _FilterPill(
                value: _goal,
                options: [
                  ('', l.allGoals),
                  for (final goal in const [
                    'listening',
                    'understanding',
                    'firstwords',
                    'sounds',
                    'phrases',
                    'conversation',
                    'bilingual',
                  ])
                    (goal, goalLabel(context, goal)),
                ],
                onPick: (v) => setState(() => _goal = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
    final footer = (pro || lockedCount == 0)
        ? null
        : Card(
            color: theme.colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.lockedTitle,
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.lockedBody(openCount, total, lockedCount),
                    style: TextStyle(
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.proLockedNote,
                    style: TextStyle(
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => openProOffer(context, ref),
                    child: Text(l.unlockPro),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => watchRewarded(context, ref),
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(l.watchAd),
                  ),
                ],
              ),
            ),
          );
    final itemSlots = items.isEmpty ? 1 : items.length + (nativeAt >= 0 ? 1 : 0);
    return ListView.builder(
      padding: padding,
      itemCount: 1 + itemSlots + (footer == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == 0) return header;
        if (items.isEmpty && index == 1) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: ArtTitle(
              title: l.noResults,
              subject: 'cards',
              style: theme.textTheme.titleMedium,
            ),
          );
        }
        var slot = index - 1;
        if (slot >= itemSlots) return footer!;
        if (nativeAt >= 0 && slot == nativeAt) {
          return const NativeAdCard();
        }
        if (nativeAt >= 0 && slot > nativeAt) slot -= 1;
        final activity = items[slot];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _ActivityTile(
            key: ValueKey(activity.id),
            activity: activity,
            done: state.doneToday(activity.id, now),
            locked: !openIds.contains(activity.id),
            onTap: () => context.push('/activity/${activity.id}'),
          ),
        );
      },
    );
  }
}

/// A filter as one pill on the row: its own label, with the choices behind it.
class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.value,
    required this.options,
    required this.onPick,
  });

  final String value;
  final List<(String, String)> options;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label =
        options.firstWhere((o) => o.$1 == value, orElse: () => options.first).$2;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
      ),
      child: PopupMenuButton<String>(
        tooltip: label,
        onSelected: onPick,
        position: PopupMenuPosition.under,
        itemBuilder: (context) => [
          for (final (key, text) in options)
            PopupMenuItem<String>(
              value: key,
              child: Row(
                children: [
                  Icon(
                    key == value ? Icons.check_circle : Icons.circle_outlined,
                    size: 18,
                    color: key == value ? colors.primary : colors.outlineVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(text)),
                ],
              ),
            ),
        ],
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium!.copyWith(
                  fontSize: 16,
                  color: colors.onSurface,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down, color: colors.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

/// One activity, one step at a time.
///
/// Screen 1 is what the activity is and why it matters, then one step per
/// screen, then the tip and the done button. The progress line stays visible so
/// a parent always knows how much is left.
class ActivityPage extends ConsumerStatefulWidget {
  const ActivityPage({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends ConsumerState<ActivityPage> {
  int _step = 0;

  /// Leave the activity: a natural break, so an interstitial may show
  /// (the frequency caps live in FullScreenAds; Pro never sees one).
  void _leave() {
    Navigator.of(context).maybePop();
    unawaited(FullScreenAds.maybeShowInterstitial());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).asData?.value;
    if (content == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final activity =
        content.activities.where((a) => a.id == widget.id).firstOrNull;
    if (activity == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l.tryAgain)));
    }
    final state = ref.watch(speechProvider);
    final now = appClock();
    final openIds = openActivityIds(
      content,
      pro: ref.watch(proActiveProvider),
      rewardedExtra: ref.watch(rewardedUnlocksProvider).activities,
    );
    final locked = !openIds.contains(widget.id);
    final total = content.activities.length;
    final openCount = openIds.length;
    final lockedCount = total - openCount;

    final artName = artForActivity(activity.title['en']!, activity.goal, id: activity.id);

    if (locked) {
      // A locked activity is not readable: title, goal and minutes plus
      // the lock card only. The why, the steps and the tip are not built
      // at all, so nothing of the paid content reaches the screen.
      return StepFlow(
        title: goalLabel(context, activity.goal),
        index: 0,
        total: 1,
        nextLabel: l.nextStep,
        isLast: true,
        fill: true,
        finishLabel: l.done,
        onBack: null,
        onExit: _leave,
        onNext: _leave,
        child: SingleChildScrollView(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: ArtPanel(subject: 'bookshelf', size: 76),
            ),
            const SizedBox(height: 16),
            Text(
              activity.titleIn(locale),
              style: theme.textTheme.headlineMedium!.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${goalLabel(context, activity.goal)} · '
              '${bandLabel(context, activity.band)} · '
              '${l.activityMinutes(activity.minutes)}',
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: theme.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.lock_outline,
                          color: theme.colorScheme.onTertiaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l.lockedTitle,
                            style: theme.textTheme.titleMedium!.copyWith(
                              color: theme.colorScheme.onTertiaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l.lockedBody(openCount, total, lockedCount),
                      style: TextStyle(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.freeCountLine(openCount, total, lockedCount),
                      style: TextStyle(
                        color: theme.colorScheme.onTertiaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    FilledButton(
                      onPressed: () => openProOffer(context, ref),
                      child: Text(l.unlockPro),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => watchRewarded(context, ref),
                      icon: const Icon(Icons.play_circle_outline),
                      label: Text(l.watchAd),
                    ),
                  ],
                ),
              ),
            ),
          ],
          ),
        ),
      );
    }

    final screens = <Widget>[
      // What the activity is: one column. The picture takes every pixel the
      // words below it do not need, so the upper part of the screen is a
      // picture instead of a hole, and the why card sits right above the
      // button.
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _PicturePanel(name: artName, artSide: .88)),
          const SizedBox(height: 14),
          Text(
            activity.titleIn(locale),
            style: theme.textTheme.headlineMedium!.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${bandLabel(context, activity.band)} · '
            '${l.activityMinutes(activity.minutes)}',
            style: theme.textTheme.bodyMedium!.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          _Section(title: l.activityWhy, body: activity.whyIn(locale)),
        ],
      ),
      // One instruction per screen, at reading size, and the picture fills
      // the space the sentence leaves rather than a band of nothing.
      for (final (i, step) in activity.stepsIn(locale).indexed)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.activitySteps,
              style: theme.textTheme.labelLarge!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: theme.colorScheme.primary,
                  child: Text(
                    '${i + 1}',
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: theme.colorScheme.onPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    step,
                    style: theme.textTheme.headlineSmall!.copyWith(
                      height: 1.3,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(child: _PicturePanel(name: artName, artSide: .88)),
          ],
        ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Section(title: l.activityTip, body: activity.tipIn(locale)),
          const SizedBox(height: 12),
          if (state.doneToday(widget.id, now))
            Text(
              l.doneToday,
              style: theme.textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          const SizedBox(height: 12),
          Expanded(child: _PicturePanel(name: artName, artSide: .86)),
        ],
      ),
    ];

    final i = _step.clamp(0, screens.length - 1);
    final last = i == screens.length - 1;
    final finished = !state.doneToday(widget.id, now);
    return StepFlow(
      title: goalLabel(context, activity.goal),
      index: i,
      total: screens.length,
      nextLabel: l.nextStep,
      isLast: last,
      fill: true,
      finishLabel: finished ? l.markDone : l.done,
      onBack: i == 0 ? null : () => setState(() => _step = i - 1),
      onExit: _leave,
      onNext: () {
        if (!last) {
          setState(() => _step = i + 1);
          return;
        }
        if (finished) {
          // Value moment for the rating prompt: finishing this activity
          // completes today's whole plan (plan as drawn before marking).
          final plan = smartTodayPlan(
            [
              for (final a in content.inBand(state.band(now)))
                if (openIds.contains(a.id)) a,
            ],
            day: dayNumber(now),
            doneIds: state.done,
            milestonesCheckedShare: content.milestones.isEmpty
                ? 0
                : state.checked.length / content.milestones.length,
            wordsLogged: state.words.length,
            bilingual: state.bilingual,
            size: IAPConfig.dailyPlanSize,
          );
          if (plan.isNotEmpty &&
              plan.every(
                (a) => a.id == widget.id || state.doneToday(a.id, now),
              )) {
            planCompletedThisSession = true;
          }
          ref.read(speechProvider.notifier).markDone(widget.id);
        }
        _leave();
      },
      child: screens[i],
    );
  }
}

/// A tinted field with the activity's own picture inside it.
///
/// The panel fills whatever height its parent gives it, so a screen with a
/// short sentence shows a big picture and a screen with a long one shows a
/// smaller picture, and neither leaves a band of nothing above or below.
class _PicturePanel extends StatelessWidget {
  const _PicturePanel({required this.name, required this.artSide});

  final String name;

  /// The drawing's size as a share of the panel's shorter side.
  final double artSide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final side = math.min(box.maxWidth, box.maxHeight);
        return SizedBox(
          width: box.maxWidth,
          height: box.maxHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: .09),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Center(
              child: ActivityArt(
                name: name,
                size: (side * artSide).clamp(0.0, 460.0),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});
  final String title, body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(body, style: theme.textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}

class MilestonesTab extends ConsumerWidget {
  const MilestonesTab({super.key, required this.content});
  final Content content;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final state = ref.watch(speechProvider);
    final locale = Localizations.localeOf(context).languageCode;
    final total = content.milestones.length;
    final done = state.checked.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        ArtTitle(title: l.milestonesTitle, subject: 'stairs'),
        const SizedBox(height: 8),
        Text(
          l.milestonesIntro,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        LinearProgressIndicator(
          value: total == 0 ? 0 : done / total,
          minHeight: 8,
        ),
        const SizedBox(height: 6),
        // Where the list comes from, in one plain line, above the items: a
        // parent can act on these, so the source is read before the list.
        Text(
          l.milestonesSource,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Text(l.milestonesProgress('$done', '$total')),
        const SizedBox(height: 16),
        for (final group in content.groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              msBandLabel(context, group.band),
              style: theme.textTheme.titleMedium!.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          Card(
            child: Column(
              children: [
                for (final item in group.items)
                  CheckboxListTile(
                    value: state.checked.contains(item.id),
                    onChanged: (v) => ref
                        .read(speechProvider.notifier)
                        .toggleMilestone(item.id, v ?? false),
                    title: Text(item.text(locale)),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push('/progress'),
          icon: const Icon(Icons.insights_outlined),
          label: Text(l.progressTitle),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => context.push('/redflags'),
          icon: const Icon(Icons.medical_information_outlined),
          label: Text(l.redFlagsCta),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

class RedFlagsPage extends ConsumerWidget {
  const RedFlagsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).asData?.value;
    return Scaffold(
      appBar: AppBar(),
      body: content == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppConfig.pagePadding),
              children: [
                ArtTitle(title: l.redFlagsTitle, subject: 'doctor-bag'),
                const SizedBox(height: 12),
                Text(l.redFlagsIntro, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 16),
                for (final flag in content.flags)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.info_outline,
                        color: theme.colorScheme.primary,
                      ),
                      title: Text(flag.text(locale)),
                      subtitle: flag.nextStep(locale).isEmpty
                          ? null
                          : Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(flag.nextStep(locale)),
                            ),
                      isThreeLine: flag.nextStep(locale).isNotEmpty,
                    ),
                  ),
                const SizedBox(height: 16),
                Card(
                  color: theme.colorScheme.tertiaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      l.redFlagsFooter,
                      style: TextStyle(
                        color: theme.colorScheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                if (content.sourceNote(locale).isNotEmpty) ...[
                  Text(
                    content.sourceNote(locale),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                ],
                Text(l.medicalNote, style: theme.textTheme.bodySmall),
              ],
            ),
    );
  }
}

class WordsTab extends ConsumerStatefulWidget {
  const WordsTab({super.key});
  @override
  ConsumerState<WordsTab> createState() => _WordsTabState();
}

class _WordsTabState extends ConsumerState<WordsTab> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The word cap for this install: null (unlimited) for Pro, otherwise
  /// the free 30 plus whatever rewarded ads have added.
  int? get _limit => ref.read(proActiveProvider)
      ? null
      : IAPConfig.freeWords + ref.read(rewardedUnlocksProvider).words;

  Future<void> _add(String word) async {
    final l = context.l;
    final clean = word.trim();
    if (clean.isEmpty) return;
    final state = ref.read(speechProvider);
    final limit = _limit;
    final duplicate = state.words.any(
      (w) => w.word.toLowerCase() == clean.toLowerCase(),
    );
    if (!duplicate && limit != null && state.words.length >= limit) {
      // The free limit is real: say so plainly and offer Pro or a
      // rewarded ad for 10 more slots.
      await _showLimit(limit);
      return;
    }
    final ok = ref
        .read(speechProvider.notifier)
        .addWord(clean, limit: limit);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? l.wordSaved : l.wordDuplicate)),
    );
    if (ok) _controller.clear();
  }

  Future<void> _showLimit(int limit) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l.wordLimitTitle),
        content: Text(ctx.l.wordLimitBody(limit)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ctx.l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, 'rewarded'),
            child: Text(ctx.l.watchAd),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, 'pro'),
            child: Text(ctx.l.unlockPro),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'pro') {
      await openProOffer(context, ref);
    } else if (choice == 'rewarded') {
      await watchRewarded(context, ref, forWords: true);
    }
    // The typed word stays in the field either way, so nothing is lost.
  }

  Future<void> _edit(int index, String current) async {
    final l = context.l;
    final controller = TextEditingController(text: current);
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l.editWordTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            hintText: ctx.l.wordHint,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => Navigator.pop(ctx, true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l.save),
          ),
        ],
      ),
    );
    final text = controller.text;
    controller.dispose();
    if (saved != true || !mounted) return;
    final ok = ref.read(speechProvider.notifier).editWord(index, text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? l.wordSaved : l.wordDuplicate)),
    );
  }

  Future<void> _delete(int index, String word) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l.deleteWordTitle),
        content: Text(ctx.l.deleteWordBody(word)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l.deleteWord),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(speechProvider.notifier).removeWord(index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final state = ref.watch(speechProvider);
    final locale = Localizations.localeOf(context).languageCode;
    final content = ref.watch(contentProvider).asData?.value;
    final pro = ref.watch(proActiveProvider);
    final limit =
        IAPConfig.freeWords + ref.watch(rewardedUnlocksProvider).words;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        ArtTitle(title: l.wordListTitle, subject: 'bubble'),
        const SizedBox(height: 6),
        Text(
          pro
              ? l.wordsLogged(state.words.length)
              : l.wordCount(state.words.length, limit),
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (!state.wordsHintSeen) ...[
          const SizedBox(height: 10),
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(child: Text(l.wordsHint)),
                  TextButton(
                    onPressed: () =>
                        ref.read(speechProvider.notifier).dismissWordsHint(),
                    child: Text(l.gotIt),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  hintText: l.wordHint,
                  border: const OutlineInputBorder(),
                ),
                onSubmitted: _add,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: () => _add(_controller.text),
              child: Text(l.addWordCta),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (state.words.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(l.wordEmpty),
          )
        else
          for (final (i, word) in state.words.indexed) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        word.word,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l.hearWord,
                      icon: const Icon(Icons.volume_up_outlined),
                      onPressed: () => WordSpeaker.speak(word.word, locale),
                    ),
                    TextButton(
                      onPressed: () => _edit(i, word.word),
                      child: Text(l.editWord),
                    ),
                    TextButton(
                      onPressed: () => _delete(i, word.word),
                      child: Text(l.deleteWord),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        if (!pro && state.words.length >= limit) ...[
          const SizedBox(height: 4),
          FilledButton(
            onPressed: () => openProOffer(context, ref),
            child: Text(l.unlockPro),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => watchRewarded(context, ref, forWords: true),
            icon: const Icon(Icons.play_circle_outline),
            label: Text(l.watchAd),
          ),
        ],
        const SizedBox(height: 24),
        if (content != null) ...[
          Text(l.suggestedTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final cat in {for (final w in content.words) w.cat}) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: Text(
                categoryLabel(context, cat),
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final word in content.words.where((w) => w.cat == cat))
                  ActionChip(
                    avatar: IconButton(
                      tooltip: l.hearWord,
                      icon: const Icon(Icons.volume_up_outlined, size: 18),
                      onPressed: () =>
                          WordSpeaker.speak(word.text(locale), locale),
                    ),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    label: Text(
                      word.text(locale),
                      style: TextStyle(color: theme.colorScheme.onSurface),
                    ),
                    onPressed: () => _add(word.text(locale)),
                  ),
              ],
            ),
          ],
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final state = ref.watch(speechProvider);
    final content = ref.watch(contentProvider).asData?.value;
    final now = appClock();
    final week = state.weekCounts(now);
    var peak = 1;
    for (final n in week) {
      if (n > peak) peak = n;
    }
    // Our own weekday initials. Flutter's Arabic narrow weekdays repeat a
    // letter across Thursday and Friday, so two bars read as the same day.
    final labels = <String>[
      l.wdSun, l.wdMon, l.wdTue, l.wdWed, l.wdThu, l.wdFri, l.wdSat,
    ];
    final total = content?.milestones.length ?? 0;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(AppConfig.pagePadding),
        children: [
          ArtTitle(title: l.progressTitle, subject: 'calendar'),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
              child: Row(
                children: [
                  _Stat(value: '${state.streak}', label: l.progressStreak(state.streak)),
                  _Stat(value: '${state.words.length}', label: l.progressWords(state.words.length)),
                  _Stat(
                    value: '${state.activitiesDone}',
                    label: l.progressActivities(state.activitiesDone),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l.weekReport, style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              week[i] == 0 ? '' : '${week[i]}',
                              style: theme.textTheme.labelSmall,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 8 + 64 * (week[i] / peak),
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: week[i] == 0
                                    ? theme.colorScheme.surfaceContainerHighest
                                    : theme.colorScheme.primary,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              labels[(now.add(Duration(days: i - 6)).weekday % 7)],
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (state.words.isEmpty) ...[
            const SizedBox(height: 8),
            Text(l.wordEmpty, style: theme.textTheme.bodyMedium),
          ],
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.milestonesProgress('${state.checked.length}', '$total'),
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : state.checked.length / total,
                    minHeight: 8,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.recentWords, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  if (state.words.isEmpty)
                    Text(l.wordEmpty, style: theme.textTheme.bodyMedium)
                  else
                    for (final w in state.words.reversed.take(6))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(child: Text(w.word)),
                            Text(
                              l.wordsDaysAgo(dayNumber(now) - w.day),
                              style: theme.textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
          if (content != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.milestonesTab, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    for (final group in content.groups)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    msBandLabel(context, group.band),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ),
                                Text(
                                  '${group.items.where((m) => state.checked.contains(m.id)).length}'
                                  '/${group.items.length}',
                                  style: theme.textTheme.labelSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            LinearProgressIndicator(
                              value: group.items.isEmpty
                                  ? 0
                                  : group.items
                                            .where(
                                              (m) => state.checked.contains(m.id),
                                            )
                                            .length /
                                        group.items.length,
                              minHeight: 6,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              final locale = Localizations.localeOf(context).languageCode;
              final recent = state.words.reversed.take(20).map((w) => w.word).join(', ');
              final report = locale == 'ar'
                  ? '${l.reportTitle}\nالعمر: ${state.months(now)} شهراً\nكلمات مسجلة: ${state.words.length}\nأحدث الكلمات: $recent\nمهارات محققة: ${state.checked.length} من $total\nأنشطة منجزة: ${state.activitiesDone}\nأيام متتالية: ${state.streak}'
                  : '${l.reportTitle}\nAge: ${state.months(now)} months\nWords logged: ${state.words.length}\nLatest words: $recent\nMilestones ticked: ${state.checked.length} of $total\nActivities done: ${state.activitiesDone}\nDay streak: ${state.streak}';
              SharePlus.instance.share(ShareParams(text: report));
            },
            icon: const Icon(Icons.share_outlined),
            label: Text(l.shareReport),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push('/redflags'),
            icon: const Icon(Icons.medical_information_outlined),
            label: Text(l.redFlagsCta),
          ),
        ],
      ),
    );
  }
}

/// Parent questions: short, warm answers written for home life, loaded
/// from assets/qa.json so content updates never need code changes.
class QaPage extends StatelessWidget {
  const QaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final locale = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(title: Text(l.qaTitle)),
      body: FutureBuilder<String>(
        future: rootBundle.loadString('assets/qa.json'),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = (jsonDecode(snapshot.data!) as List)
              .cast<Map<String, dynamic>>();
          return ListView(
            padding: const EdgeInsets.all(AppConfig.pagePadding),
            children: [
              Text(l.qaIntro, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 12),
              for (final item in items)
                Card(
                  child: ExpansionTile(
                    title: Text(
                      (item['q'] as Map)[locale] as String,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text((item['a'] as Map)[locale] as String),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class SettingsTab extends ConsumerStatefulWidget {
  const SettingsTab({super.key});
  @override
  ConsumerState<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<SettingsTab> {
  bool _reminder = false;
  late final Future<bool> _privacyOptions = AdsInit.privacyOptionsRequired();

  @override
  void initState() {
    super.initState();
    // Show the reminder's real scheduled state, not a fresh "off".
    Reminder.isScheduled().then((scheduled) {
      if (mounted) setState(() => _reminder = scheduled);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final state = ref.watch(speechProvider);
    final language = ref.watch(languageProvider);
    final appearance = ref.watch(appearanceProvider);
    final pro = ref.watch(proActiveProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        ArtTitle(title: l.settings, subject: 'name-tag'),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.child_care_outlined),
                title: Text(l.childProfile),
                subtitle: Text(
                  '${state.childName.isEmpty ? l.childNameLabel : state.childName} · '
                  '${ageLabel(context, state.months(appClock()))}',
                ),
                trailing: forwardChevron(context),
                onTap: _editChild,
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l.reminderTitle),
                subtitle: Text(
                  _reminder ? l.reminderOn('19:00') : l.reminderOff,
                ),
                trailing: Switch(
                  value: _reminder,
                  onChanged: _toggleReminder,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(l.language),
                trailing: Text(language == 'ar' ? l.arabic : l.english),
                onTap: () => ref
                    .read(languageProvider.notifier)
                    .select(language == 'ar' ? 'en' : 'ar'),
              ),
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(l.appearance),
                trailing: Text(switch (appearance) {
                  'light' => l.light,
                  'dark' => l.dark,
                  _ => l.system,
                }),
                onTap: () => ref
                    .read(appearanceProvider.notifier)
                    .select(switch (appearance) {
                      'system' => 'light',
                      'light' => 'dark',
                      _ => 'system',
                    }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(pro ? l.proActive : l.proTitle),
            subtitle: Text(l.proBody),
            trailing: forwardChevron(context),
            onTap: () => openProOffer(context, ref),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: Text(l.ourApps),
                onTap: () => SharePlus.instance.share(
                  ShareParams(text: '${l.ourApps}: ${AppConfig.ourApps}'),
                ),
              ),
              // Every press responds (Muhammad, 2026-12-18): official
              // review UI once per session with a 3-second timeout,
              // then the store page on failure or a repeat press.
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: Text(l.rateApp),
                onTap: openRateApp,
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l.privacy),
                onTap: () => context.push('/privacy'),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l.terms),
                onTap: () => context.push('/terms'),
              ),
              // Contact by market (Muhammad, 2026-12-18): Arabic UI leads
              // with WhatsApp; English UI leads with support email and
              // keeps WhatsApp secondary with an app-support message.
              if (language == 'ar') ...[
                ListTile(
                  leading: const Icon(Icons.chat_outlined),
                  title: Text(l.contact),
                  subtitle: Text(l.whatsappCta),
                  onTap: () => launchUrl(
                    AppConfig.getWhatsappUrl(language),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l.emailCta),
                  onTap: () => launchUrl(
                    Uri.parse('mailto:${AppConfig.contactEmail}'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ] else ...[
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l.contact),
                  subtitle: Text(l.emailCta),
                  onTap: () => launchUrl(
                    Uri.parse('mailto:${AppConfig.contactEmail}'),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.chat_outlined),
                  title: Text(l.whatsappCta),
                  onTap: () => launchUrl(
                    AppConfig.getWhatsappUrl(language),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
              // UMP privacy options: only where consent law requires the
              // entry (the SDK decides; elsewhere the row never appears).
              FutureBuilder<bool>(
                future: _privacyOptions,
                builder: (context, snapshot) {
                  if (snapshot.data != true) {
                    return const SizedBox.shrink();
                  }
                  return ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(l.privacyOptions),
                    subtitle: Text(l.privacyOptionsHint),
                    trailing: forwardChevron(context),
                    onTap: () => AdsInit.showPrivacyOptions(),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snapshot) => Text(
            '${l.version(snapshot.data?.version ?? '')} · '
            '${AppConfig.developerName}',
            style: theme.textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _toggleReminder(bool value) async {
    final l = context.l;
    final messenger = ScaffoldMessenger.of(context);
    if (!value) {
      await Reminder.cancel();
      if (mounted) setState(() => _reminder = false);
      return;
    }
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final allowed = await Reminder.requestPermission();
    if (!allowed) {
      messenger.showSnackBar(SnackBar(content: Text(l.reminderDenied)));
      return;
    }
    final scheduled = await Reminder.scheduleDaily(
      hour: 19,
      minute: 0,
      title: isArabic ? AppConfig.nameAr : AppConfig.nameEn,
      body: l.reminderBody,
    );
    if (!mounted) return;
    setState(() => _reminder = scheduled);
    if (!scheduled) {
      messenger.showSnackBar(SnackBar(content: Text(l.reminderDenied)));
    }
  }

  Future<void> _editChild() async {
    final l = context.l;
    final state = ref.read(speechProvider);
    final controller = TextEditingController(text: state.childName);
    var bilingual = state.bilingual;
    DateTime? birth = state.birth;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l.childProfile),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: InputDecoration(labelText: l.childName),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  final now = appClock();
                  final picked = await showDatePicker(
                    context: ctx,
                    initialDate:
                        birth ?? now.subtract(const Duration(days: 365)),
                    firstDate: DateTime(now.year - 5),
                    lastDate: now,
                  );
                  if (picked != null) setLocal(() => birth = picked);
                },
                child: Text(
                  birth == null
                      ? l.birthLabel
                      : '${l.birthLabel}: ${birth!.year}-${birth!.month}-${birth!.day}',
                ),
              ),
              SwitchListTile(
                value: bilingual,
                onChanged: (v) => setLocal(() => bilingual = v),
                title: Text(l.bilingualLabel),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l.save),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      ref.read(speechProvider.notifier).setChild(
        name: controller.text.trim(),
        birth: birth,
        bilingual: bilingual,
      );
    }
    controller.dispose();
  }
}
