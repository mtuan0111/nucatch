import 'package:flutter/widgets.dart';

/// Phone/tablet breakpoint for the redesign (`design/nucatch-component-spec.md`
/// §1: "phone < 600dp, tablet ≥ 600dp"). Layout-only (rule R5/R10) — `Nu*`
/// widgets use this to size/space themselves, never to change style.
bool nuIsTablet(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= 600;
