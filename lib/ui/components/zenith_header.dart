import 'package:flutter/material.dart';
import '../theme/zenith_theme.dart';
import 'search_modal.dart';

class ZenithHeader extends StatelessWidget implements PreferredSizeWidget {
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final bool showBackButton;
  final String? title;
  final VoidCallback? onSearchPressed;

  const ZenithHeader({
    Key? key,
    this.scaffoldKey,
    this.showBackButton = false,
    this.title,
    this.onSearchPressed,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left: Menu Hamburger or Back Button
              if (showBackButton)
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 22, color: ZenithTheme.textPrimary),
                  splashRadius: 24,
                  onPressed: () => Navigator.of(context).maybePop(),
                  tooltip: 'Back',
                )
              else
                IconButton(
                  icon: const Icon(Icons.menu_rounded, size: 28, color: ZenithTheme.textPrimary),
                  splashRadius: 24,
                  onPressed: () {
                    if (scaffoldKey?.currentState != null) {
                      scaffoldKey!.currentState!.openDrawer();
                    } else {
                      Scaffold.maybeOf(context)?.openDrawer();
                    }
                  },
                  tooltip: 'Open Menu',
                ),

              // Center: ZENITH Wordmark
              Text(
                title ?? 'ZENITH',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.8,
                  color: ZenithTheme.textPrimary,
                ),
              ),

              // Right: Search Button
              IconButton(
                icon: const Icon(Icons.search_rounded, size: 28, color: ZenithTheme.textPrimary),
                splashRadius: 24,
                onPressed: onSearchPressed ??
                    () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) => const SearchModal(),
                      );
                    },
                tooltip: 'Search',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
