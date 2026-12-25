import 'package:flutter/material.dart';

/// The app's social media accounts, in the order they are shown.
enum SocialAccount {
  youtube(
    label: 'YouTube',
    handle: '@darulhaq-org',
    url: 'https://www.youtube.com/@darulhaq-org',
    icon: IconData(0xe900, fontFamily: _iconFont),
  ),
  instagram(
    label: 'Instagram',
    handle: '@dar_ul_haq',
    url: 'https://www.instagram.com/dar_ul_haq/',
    icon: IconData(0xe901, fontFamily: _iconFont),
  ),
  tiktok(
    label: 'TikTok',
    handle: '@dar.ul.haq',
    url: 'https://www.tiktok.com/@dar.ul.haq',
    icon: IconData(0xe902, fontFamily: _iconFont),
  );

  const SocialAccount({
    required this.label,
    required this.handle,
    required this.url,
    required this.icon,
  });

  /// Built by tool/icon/build_social_icons.py.
  static const _iconFont = 'SocialIcons';

  final String label;
  final String handle;
  final String url;
  final IconData icon;
}

/// Every account's logo and handle on one line, for the foot of a shared
/// picture. Scaled down when the line is too wide.
class SocialHandles extends StatelessWidget {
  const SocialHandles({required this.color, super.key});

  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      // Handles are Latin: the same order in every app language.
      textDirection: TextDirection.ltr,
      children: [
        for (final account in SocialAccount.values) ...[
          if (account != SocialAccount.values.first) const SizedBox(width: 14),
          Icon(account.icon, size: 11, color: color),
          const SizedBox(width: 4),
          Text(
            account.handle,
            textDirection: TextDirection.ltr,
            style: TextStyle(color: color, fontSize: 9.5, height: 1.3),
          ),
        ],
      ],
    ),
  );
}
