import 'package:flutter/material.dart';

import '../models/visit.dart';
import 'app_theme.dart';

extension VisitOutcomeStyle on VisitOutcome {
  Color get color => switch (this) {
    VisitOutcome.interested => AppColors.blue,
    VisitOutcome.followUp => AppColors.amber,
    VisitOutcome.orderPlaced => AppColors.green,
    VisitOutcome.notInterested => AppColors.slate,
    VisitOutcome.shopClosed => AppColors.rust,
  };

  Color get softColor => switch (this) {
    VisitOutcome.interested => AppColors.blueBg,
    VisitOutcome.followUp => AppColors.amberBg,
    VisitOutcome.orderPlaced => AppColors.greenBg,
    VisitOutcome.notInterested => AppColors.slateBg,
    VisitOutcome.shopClosed => AppColors.rustBg,
  };

  IconData get icon => switch (this) {
    VisitOutcome.interested => Icons.thumb_up_rounded,
    VisitOutcome.followUp => Icons.event_repeat_rounded,
    VisitOutcome.orderPlaced => Icons.inventory_2_rounded,
    VisitOutcome.notInterested => Icons.thumb_down_rounded,
    VisitOutcome.shopClosed => Icons.storefront_rounded,
  };
}
