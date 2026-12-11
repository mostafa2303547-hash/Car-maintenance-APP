import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// The card every grouped block sits on: the theme's Card (radius 16, 1px
/// border) with 16 padding, an optional title and an optional action at the
/// end of the title row (usually a TextButton such as "See all").
/// Separate rows inside [child] with a Divider, not with more cards.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, this.title, this.action, required this.child});

  final String? title;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpace.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  ?action,
                ],
              ),
              const SizedBox(height: AppSpace.s3),
            ],
            child,
          ],
        ),
      ),
    );
  }
}
