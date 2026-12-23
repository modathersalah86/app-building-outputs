import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/memorial_item.dart';
import '../state/memorial_controller.dart';

void toggleFavoriteWithFeedback(
  BuildContext context,
  MemorialController controller,
  MemorialItem item,
) {
  final bool wasFavorite = controller.isFavorite(item.id);
  controller.toggleFavorite(item.id);
  HapticFeedback.selectionClick();

  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 2),
      content: Text(
        wasFavorite
            ? 'أُزيلت «${item.title}» من المفضلة'
            : 'أُضيفت «${item.title}» إلى المفضلة',
      ),
    ),
  );
}
