import 'package:material_ui/material_ui.dart';

/// One step per screen, with the progress line always at the top and the
/// buttons always at the bottom.
///
/// The activity page used to print the why, the three steps and the tip as one
/// long page. A parent reading it one-handed while holding a toddler needs one
/// instruction at a time, so every activity is now a short walk: what it is,
/// then one step per screen, then the tip.
class StepFlow extends StatelessWidget {
  const StepFlow({
    super.key,
    required this.title,
    required this.index,
    required this.total,
    required this.child,
    required this.onBack,
    required this.onNext,
    required this.nextLabel,
    this.isLast = false,
    this.finishLabel,
    this.fill = false,
    this.onExit,
  });

  final String title;
  final int index;
  final int total;
  final Widget child;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final String nextLabel;
  final bool isLast;
  final String? finishLabel;

  /// When true the screen's own column owns the height between the progress
  /// line and the buttons, so its picture can grow into the free space. The
  /// alternative, centring a short column in that space, is what left a hole
  /// above the picture and another under the why card.
  final bool fill;

  /// Called when the parent leaves through the app-bar back button
  /// (a natural break). Null keeps the default pop.
  final VoidCallback? onExit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = (index + 1).clamp(1, total);
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: onExit == null ? null : BackButton(onPressed: onExit),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  // Counter at the start of the reading direction, forced
                  // left-to-right so "2 / 5" never reads "5 / 2" in Arabic.
                  Text(
                    '$done / $total',
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.labelLarge!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: done / total,
                        minHeight: 6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // The content fills the space between the progress line and the
            // buttons. A filling screen stretches to that space; a step screen
            // scrolls when its text is long.
            Expanded(
              child: fill
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                      child: child,
                    )
                  : LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: (box.maxHeight - 32).clamp(
                              0,
                              double.infinity,
                            ),
                          ),
                          child: Center(child: child),
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onBack,
                      child: Text(
                        MaterialLocalizations.of(context).backButtonTooltip,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: onNext,
                      child: Text(
                        isLast ? (finishLabel ?? nextLabel) : nextLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
