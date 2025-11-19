import 'package:flutter/material.dart';

class Responsive {
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;
  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;
  static double blockSizeHorizontal(BuildContext context) =>
      screenWidth(context) / 100;
  static double blockSizeVertical(BuildContext context) =>
      screenHeight(context) / 100;

  static bool isSmallPhone(BuildContext context) => screenWidth(context) < 360;
  static bool isMediumPhone(BuildContext context) =>
      screenWidth(context) >= 360 && screenWidth(context) < 400;
  static bool isLargePhone(BuildContext context) =>
      screenWidth(context) >= 400 && screenWidth(context) < 450;
  static bool isExtraLargePhone(BuildContext context) =>
      screenWidth(context) >= 450;

  static double getScaledSize(BuildContext context, double baseSize) {
    final width = screenWidth(context);
    if (width < 360) {
      return baseSize * 0.85;
    } else if (width < 400) {
      return baseSize * 0.92;
    } else if (width < 450) {
      return baseSize;
    } else {
      return baseSize * 1.05;
    }
  }

  static double getScaledPadding(BuildContext context, double basePadding) {
    final width = screenWidth(context);
    if (width < 360) {
      return basePadding * 0.8;
    } else if (width < 400) {
      return basePadding * 0.9;
    } else {
      return basePadding;
    }
  }

  static double getScaledFontSize(BuildContext context, double baseFontSize) {
    final width = screenWidth(context);
    if (width < 360) {
      return baseFontSize * 0.9;
    } else if (width < 400) {
      return baseFontSize * 0.95;
    } else {
      return baseFontSize;
    }
  }

  static EdgeInsets getScaledEdgeInsets(
    BuildContext context,
    EdgeInsets baseInsets,
  ) {
    return EdgeInsets.only(
      top: getScaledPadding(context, baseInsets.top),
      bottom: getScaledPadding(context, baseInsets.bottom),
      left: getScaledPadding(context, baseInsets.left),
      right: getScaledPadding(context, baseInsets.right),
    );
  }
}
