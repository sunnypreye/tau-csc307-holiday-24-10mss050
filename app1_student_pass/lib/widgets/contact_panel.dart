import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../design/palette.dart';
import '../design/pass_theme.dart';
import '../domain/student_profile.dart';
import 'pass_section.dart';

/// Contact details for the student.
///
/// Supplied values are shown in full emphasis with a copy button; anything not
/// supplied is rendered as a muted "Not provided" placeholder and has no copy
/// action.
class ContactPanel extends StatelessWidget {
  const ContactPanel({super.key, required this.profile});

  static const Key panelKey = Key('contactPanel');
  static const Key emailRowKey = Key('contactRow-email');
  static const Key phoneRowKey = Key('contactRow-phone');
  static const Key githubRowKey = Key('contactRow-github');
  static const Key copyEmailKey = Key('copyButton-email');
  static const Key copyPhoneKey = Key('copyButton-phone');
  static const Key copyGithubKey = Key('copyButton-github');

  final StudentProfile profile;

  Future<void> _copy(BuildContext context, String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PassSection(
      key: panelKey,
      icon: Icons.alternate_email_rounded,
      title: 'Contact',
      caption: 'Copy a supplied detail with one tap',
      child: Column(
        children: [
          _ContactRow(
            rowKey: emailRowKey,
            copyKey: copyEmailKey,
            icon: Icons.mail_outline_rounded,
            label: 'Email',
            value: profile.email,
            onCopy: profile.hasEmail
                ? () => _copy(context, 'Email', profile.email.trim())
                : null,
          ),
          const Divider(),
          _ContactRow(
            rowKey: phoneRowKey,
            copyKey: copyPhoneKey,
            icon: Icons.call_outlined,
            label: 'Phone',
            value: profile.phone,
            onCopy: profile.hasPhone
                ? () => _copy(context, 'Phone', profile.phone.trim())
                : null,
          ),
          const Divider(),
          _ContactRow(
            rowKey: githubRowKey,
            copyKey: copyGithubKey,
            icon: Icons.code_rounded,
            label: 'GitHub',
            value: profile.github,
            onCopy: profile.hasGithub
                ? () => _copy(context, 'GitHub', profile.github.trim())
                : null,
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({
    required this.rowKey,
    required this.copyKey,
    required this.icon,
    required this.label,
    required this.value,
    required this.onCopy,
  });

  final Key rowKey;
  final Key copyKey;
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context) {
    final palette = PassPalette.of(context);
    final provided = StudentProfile.isProvided(value);
    final shownValue = StudentProfile.displayValue(value);

    return Padding(
      key: rowKey,
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.surfaceTint,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: palette.outline),
            ),
            child: Icon(
              icon,
              size: 18,
              color: provided ? palette.emerald : palette.inkMuted,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontFamily: PassFonts.sans,
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.25,
                    color: palette.inkMuted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  shownValue,
                  softWrap: true,
                  style: TextStyle(
                    fontFamily: PassFonts.sans,
                    fontSize: 13.2,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                    color: provided ? palette.ink : palette.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          if (onCopy != null) ...[
            const SizedBox(width: 4),
            IconButton(
              key: copyKey,
              onPressed: onCopy,
              tooltip: 'Copy ${label.toLowerCase()}',
              icon: const Icon(Icons.copy_rounded, size: 17),
              color: palette.emerald,
              style: IconButton.styleFrom(
                minimumSize: const Size(36, 36),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: palette.emeraldTint,
              ),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Icon(
                Icons.remove_circle_outline_rounded,
                size: 17,
                color: palette.inkMuted.withValues(alpha: 0.7),
              ),
            ),
        ],
      ),
    );
  }
}
