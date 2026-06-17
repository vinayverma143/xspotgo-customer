import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:heroicons_flutter/heroicons_flutter.dart';
import 'package:hyper_local/config/theme.dart';
import 'package:hyper_local/l10n/app_localizations.dart';
import 'package:remixicon/remixicon.dart';

class CustomDashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final int cartItemCount;
  final VoidCallback onCartTap;

  const CustomDashboardBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.cartItemCount,
    required this.onCartTap,
  });

  static const int cartNavIndex = 2;

  static const Color _barColor = Colors.white;
  static const Color _inactiveColor = Color(0xFF9E9E9E);
  static const Color _gradientStart = Color(0xFFF59619);
  static const Color _gradientEnd = Color(0xFFFFB347);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final barHeight = 62.h;
    final fabSize = 58.w;
    final fabLift = 22.h;

    return SizedBox(
      height: barHeight + bottomPadding + fabLift,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: _Design2BottomNavPainter(
                fillColor: _barColor,
                shadowColor: Colors.black.withValues(alpha: 0.06),
              ),
              child: SizedBox(
                height: barHeight + bottomPadding,
                child: Padding(
                  padding: EdgeInsets.only(bottom: bottomPadding),
                  child: Row(
                    children: [
                      _NavSlot(
                        label: l10n?.home ?? 'Home',
                        isSelected: currentIndex == 0,
                        selectedIcon: RemixIcons.home_fill,
                        unselectedIcon: RemixIcons.home_line,
                        onTap: () => onTabSelected(0),
                      ),
                      _NavSlot(
                        label: l10n?.categories ?? 'Categories',
                        isSelected: currentIndex == 1,
                        selectedIcon: HeroiconsSolid.squares2x2,
                        unselectedIcon: HeroiconsOutline.squares2x2,
                        onTap: () => onTabSelected(1),
                      ),
                      SizedBox(width: fabSize + 10.w),
                      _NavSlot(
                        label: l10n?.myOrders ?? 'Orders',
                        isSelected: currentIndex == 3,
                        selectedIcon: HeroiconsSolid.clipboardDocumentList,
                        unselectedIcon: HeroiconsOutline.clipboardDocumentList,
                        onTap: () => onTabSelected(3),
                      ),
                      _NavSlot(
                        label: l10n?.account ?? 'Account',
                        isSelected: currentIndex == 4,
                        selectedIcon: HeroiconsSolid.userCircle,
                        unselectedIcon: HeroiconsOutline.userCircle,
                        onTap: () => onTabSelected(4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            child: _Design2CartButton(
              itemCount: cartItemCount,
              onTap: onCartTap,
              size: fabSize,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavSlot extends StatelessWidget {
  final String label;
  final bool isSelected;
  final IconData selectedIcon;
  final IconData unselectedIcon;
  final VoidCallback onTap;

  const _NavSlot({
    required this.label,
    required this.isSelected,
    required this.selectedIcon,
    required this.unselectedIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = AppTheme.primaryColor;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? selectedIcon : unselectedIcon,
                    size: 23.sp,
                    color: isSelected
                        ? activeColor
                        : CustomDashboardBottomNav._inactiveColor,
                  ),
                  SizedBox(height: 3.h),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected
                          ? activeColor
                          : CustomDashboardBottomNav._inactiveColor,
                    ),
                  ),
                ],
              ),
              Positioned(
                bottom: 0,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  height: 3.h,
                  width: isSelected ? 28.w : 0,
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Design2CartButton extends StatelessWidget {
  final int itemCount;
  final VoidCallback onTap;
  final double size;

  const _Design2CartButton({
    required this.itemCount,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size + 20.w,
          height: size + 12.h,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Soft orange glow behind the button
              Container(
                width: size + 8.w,
                height: size + 8.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: CustomDashboardBottomNav._gradientStart
                          .withValues(alpha: 0.35),
                      blurRadius: 18,
                      spreadRadius: 4,
                    ),
                  ],
                ),
              ),
              Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      CustomDashboardBottomNav._gradientStart,
                      CustomDashboardBottomNav._gradientEnd,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CustomDashboardBottomNav._gradientStart
                          .withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Icon(
                  HeroiconsOutline.shoppingCart,
                  color: Colors.white,
                  size: 26.sp,
                ),
              ),
              if (itemCount > 0)
                Positioned(
                  top: 4.h,
                  right: 14.w,
                  child: Container(
                    constraints: BoxConstraints(
                      minWidth: 18.w,
                      minHeight: 18.w,
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE53935),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      itemCount > 99 ? '99+' : '$itemCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Design2BottomNavPainter extends CustomPainter {
  final Color fillColor;
  final Color shadowColor;

  _Design2BottomNavPainter({
    required this.fillColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const topRadius = 24.0;
    const notchRadius = 36.0;
    const notchDepth = 28.0;
    final centerX = size.width / 2;

    final path = Path()
      ..moveTo(0, topRadius)
      ..quadraticBezierTo(0, 0, topRadius, 0)
      ..lineTo(centerX - notchRadius - 14, 0)
      ..cubicTo(
        centerX - notchRadius + 4,
        0,
        centerX - notchRadius * 0.55,
        notchDepth,
        centerX,
        notchDepth,
      )
      ..cubicTo(
        centerX + notchRadius * 0.55,
        notchDepth,
        centerX + notchRadius - 4,
        0,
        centerX + notchRadius + 14,
        0,
      )
      ..lineTo(size.width - topRadius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, topRadius)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawShadow(path, shadowColor, 12, false);
    canvas.drawPath(path, Paint()..color = fillColor);
  }

  @override
  bool shouldRepaint(covariant _Design2BottomNavPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.shadowColor != shadowColor;
  }
}
