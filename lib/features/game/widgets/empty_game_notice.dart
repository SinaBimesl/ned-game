import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/router/app_routes.dart';
import '../../../shared/widgets/app_button.dart';

/// Shown when a game screen is reached without a topic chosen, e.g. by a deep
/// link or a restored route. Keeps the screen from touching an empty word list.
class EmptyGameNotice extends StatelessWidget {
  const EmptyGameNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.travel_explore_rounded,
              size: 56,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              'Pick a topic to start playing',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: AppStrings.chooseCategory,
              icon: Icons.category_rounded,
              onPressed: () => context.goNamed(AppRoutes.category),
            ),
          ],
        ),
      ),
    );
  }
}
