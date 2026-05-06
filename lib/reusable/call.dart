import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void showHelpSupportDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 10),
        contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 24),

        /// 🔹 Header
        title: Row(
          children: const [
            CircleAvatar(
              radius: 18,
              backgroundColor: Color(0xFFFFF3CD),
              child: Icon(
                Icons.support_agent_rounded,
                color: Color(0xFFF59E0B),
                size: 22,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Help & Support',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        /// 🔹 Body
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose a way to reach us',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),

            /// 📞 Call
            _buildContactOption(
              context: context,
              icon: Icons.call_rounded,
              title: 'Call Support',
              subtitle: '+91 97880 30743',
              color: Colors.green,
              onTap: () => _launchPhone(context, '+919788030743'),
            ),

            const SizedBox(height: 14),

            /// 💬 WhatsApp
            _buildContactOption(
              context: context,
              icon: Icons.chat_rounded,
              title: 'WhatsApp Support',
              subtitle: 'Fast response',
              color: const Color(0xFF25D366),
              onTap: () => _launchWhatsApp(context, '+919788030743'),
            ),
          ],
        ),

        /// 🔹 Footer
        actionsPadding: const EdgeInsets.only(right: 12, bottom: 8),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CLOSE'),
          ),
        ],
      );
    },
  );
}

/// 📞 Launch Phone Dialer
Future<void> _launchPhone(BuildContext context, String phoneNumber) async {
  final uri = Uri(scheme: 'tel', path: phoneNumber);

  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
      if (context.mounted) Navigator.pop(context);
    } else {
      // Fallback: Copy to clipboard
      if (context.mounted) {
        await Clipboard.setData(ClipboardData(text: phoneNumber));
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Phone number copied: $phoneNumber'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  } catch (e) {
    // Error: Copy to clipboard
    if (context.mounted) {
      await Clipboard.setData(ClipboardData(text: phoneNumber));
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Phone number copied: $phoneNumber'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

/// 💬 Launch WhatsApp
Future<void> _launchWhatsApp(BuildContext context, String phoneNumber) async {
  // Remove '+' and format for WhatsApp
  final number = phoneNumber.replaceAll('+', '').replaceAll(' ', '');
  final uri = Uri.parse('https://wa.me/$number');

  try {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (context.mounted) Navigator.pop(context);
    } else {
      // Fallback: Copy to clipboard
      if (context.mounted) {
        await Clipboard.setData(ClipboardData(text: phoneNumber));
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('WhatsApp not available. Number copied: $phoneNumber'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  } catch (e) {
    // Error: Copy to clipboard
    if (context.mounted) {
      await Clipboard.setData(ClipboardData(text: phoneNumber));
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('WhatsApp not available. Number copied: $phoneNumber'),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

/// 🔹 Reusable Contact Tile
Widget _buildContactOption({
  required BuildContext context,
  required IconData icon,
  required String title,
  required String subtitle,
  required Color color,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 16,
            color: Colors.grey.shade400,
          ),
        ],
      ),
    ),
  );
}