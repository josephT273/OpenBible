import 'package:flutter/material.dart';

/// Categories of external links supported for contributor profiles.
enum LinkType {
  portfolio,
  behance,
  telegram,
  tiktok,
  linktree,
  donation,
  phone,
  email,
  github,
  website,
  other,
}

/// Represents an interactive link associated with a contributor.
class ProfileLink {
  final String label;
  final String url;
  final LinkType type;
  final IconData? customIcon;

  const ProfileLink({
    required this.label,
    required this.url,
    this.type = LinkType.other,
    this.customIcon,
  });

  /// Associated Material icon for the link type.
  IconData get icon {
    if (customIcon != null) return customIcon!;
    switch (type) {
      case LinkType.portfolio:
      case LinkType.website:
        return Icons.language_rounded;
      case LinkType.behance:
        return Icons.palette_outlined;
      case LinkType.telegram:
        return Icons.send_rounded;
      case LinkType.tiktok:
        return Icons.music_note_rounded;
      case LinkType.linktree:
        return Icons.account_tree_outlined;
      case LinkType.donation:
        return Icons.coffee_rounded;
      case LinkType.phone:
        return Icons.phone_outlined;
      case LinkType.email:
        return Icons.mail_outline_rounded;
      case LinkType.github:
        return Icons.code_rounded;
      case LinkType.other:
        return Icons.open_in_new_rounded;
    }
  }
}

/// Model holding contributor information, social links, contact info,
/// and future gallery images/metadata.
class ContributorProfile {
  final String id;
  final String name;
  final String roleBadge;
  final List<String> subtitles;
  final String roleDescription;
  final String avatarUrl;
  final String? phone;
  final List<ProfileLink> links;

  /// Additional images that can be populated later.
  final List<String> galleryImages;

  /// Extensible key-value metadata for future additions.
  final Map<String, String> additionalInfo;

  const ContributorProfile({
    required this.id,
    required this.name,
    required this.roleBadge,
    required this.subtitles,
    required this.roleDescription,
    required this.avatarUrl,
    this.phone,
    this.links = const [],
    this.galleryImages = const [],
    this.additionalInfo = const {},
  });
}

/// Pre-populated data for OpenBible creators and contributors.
class ContributorData {
  ContributorData._();

  static const ContributorProfile developer = ContributorProfile(
    id: 'developer',
    name: 'Joseph Tadesse',
    roleBadge: 'Lead Developer',
    subtitles: [
      'Software Engineering Student at Wolkite University',
      'Christian and Programmer',
    ],
    roleDescription:
        'Software engineering student and passionate developer dedicated to creating high-performance, open-source spiritual tools and intuitive Bible study experiences.',
    avatarUrl: 'https://josepht273.vercel.app/avatar.png',
    phone: '+251-96-276-8497',
    links: [
      ProfileLink(
        label: 'Portfolio',
        url: 'https://josepht273.vercel.app/',
        type: LinkType.portfolio,
      ),
      ProfileLink(
        label: 'Linktree',
        url: 'https://linktr.ee/josepht273',
        type: LinkType.linktree,
      ),
      ProfileLink(
        label: 'Telegram',
        url: 'https://t.me/josepht273',
        type: LinkType.telegram,
      ),
      ProfileLink(
        label: 'Gursha',
        url: 'https://www.gurshaplus.com/josepht273',
        type: LinkType.donation,
      ),
      ProfileLink(
        label: 'TikTok',
        url: 'https://www.tiktok.com/@josepht.273',
        type: LinkType.tiktok,
      ),
    ],
  );

  static const ContributorProfile logoDesigner = ContributorProfile(
    id: 'logo_designer',
    name: 'Mintesinot Belete',
    roleBadge: 'Logo Designer',
    subtitles: [
      'Christian and Graphic Designer',
    ],
    roleDescription:
        'Visual designer crafting faith-centered brand aesthetics, logo marks, and creative digital media. Creator of OpenBible’s official logo and visual identity.',
    avatarUrl:
        'https://pps.services.adobe.com/api/profile/EE01555063512AFE0A495E79@AdobeID/image/fb087859-cef1-436e-b904-30cf8e5d6df3/115',
    phone: '+251-96-113-8675',
    links: [
      ProfileLink(
        label: 'Behance',
        url: 'https://www.behance.net/mintesibelete',
        type: LinkType.behance,
      ),
      ProfileLink(
        label: 'Telegram',
        url: 'https://t.me/mitedesigns',
        type: LinkType.telegram,
      ),
      ProfileLink(
        label: 'TikTok',
        url: 'https://www.tiktok.com/@mitecreative.designs',
        type: LinkType.tiktok,
      ),
    ],
  );

  static const List<ContributorProfile> allContributors = [
    developer,
    logoDesigner,
  ];
}
