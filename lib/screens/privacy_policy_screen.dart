import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Privacy Policy',
          style: TextStyle(fontFamily: 'Courgette', fontSize: 24),
        ),
        backgroundColor: const Color(0xFF081F1C),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2EC4B6).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: const Color(0xFF2EC4B6).withValues(alpha: 0.4),
              ),
            ),
            child: const Text(
              'Pocket Zoo is a 100% offline, ad-free educational wildlife field guide. '
              'We do not access, collect, transmit, sell, or share any personal or sensitive user data.',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          _section(
            'App & Developer Entity',
            'App Name: Pocket Zoo\n'
            'Package Name: com.appruloft.pocket_zoo\n'
            'Developer / Entity: Sandeep Dutta (AppRuLoft)\n'
            'Last Updated: December 28, 2026',
          ),
          _section(
            'Data Access, Collection, Use & Sharing',
            '• Personal & sensitive user data collected: None.\n'
            '• Device identifiers, IP addresses, or analytics: None.\n'
            '• Permissions: Zero runtime permissions and no INTERNET permission.\n'
            '• Third-party sharing or ads: None. All 300 species profiles (including 50 weekly Monday reveal species), 120 quiz questions, 9 habitats, and 84 glossary terms are bundled offline.\n'
            '• Voice Pronunciation: Uses Android’s built-in on-device Text-to-Speech engine locally—no audio is recorded or transmitted.',
          ),
          _section(
            'Local On-Device Storage & Security',
            'Only your Field Journal bookmarks, discovered species progress, weekly Monday reveal progress, quiz stats, and reading/voice preferences are stored locally inside '
            'Android’s sandboxed SharedPreferences. This data never leaves your device.',
          ),
          _section(
            'Data Retention & Deletion Policy',
            'We retain zero data on external servers. To permanently delete all local app data, '
            'open Android Settings → Apps → Pocket Zoo → Storage & cache → Clear storage, or uninstall the app.',
          ),
          _section(
            'Children’s Privacy (COPPA & GDPR)',
            'Pocket Zoo is appropriate for all age groups and collects no information from children or adults.',
          ),
          _section(
            'Public Privacy Policy URL & Contact',
            'Web URL: https://sandeepmaxpayne.github.io/Pocket-Zoo/\n'
            'Contact Email: dutta15developer@gmail.com\n'
            'Location: India',
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String body) => Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2E2A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFFF4B942),
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.88),
                fontSize: 14.5,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
}
