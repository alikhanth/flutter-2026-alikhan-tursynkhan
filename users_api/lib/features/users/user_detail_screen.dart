import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../auth/auth_model.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({required this.user, super.key});

  final User user;

  Future<void> _openUri(BuildContext context, Uri uri) async {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app can open this')),
      );
    }
  }

  Uri? _websiteUri() {
    final site = user.website;
    if (site == null) return null;
    final raw = site.startsWith('http://') || site.startsWith('https://')
        ? site
        : 'https://$site';
    return Uri.parse(raw);
  }

  @override
  Widget build(BuildContext context) {
    final token = context.watch<AuthModel>().token;
    final websiteUri = _websiteUri();

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _DetailTile(
            icon: Icons.person_outline,
            title: 'Username',
            subtitle: '@${user.username} (ID: ${user.id})',
          ),
          _DetailTile(
            icon: Icons.email_outlined,
            title: 'Email',
            subtitle: user.email,
            onTap: () async =>
                _openUri(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          _DetailTile(
            icon: Icons.phone_outlined,
            title: 'Phone',
            subtitle: '${user.phone} (digits: ${user.phoneDigits})',
            onTap: () async =>
                _openUri(context, Uri(scheme: 'tel', path: user.phoneDigits)),
          ),
          _DetailTile(
            icon: Icons.language_outlined,
            title: 'Website',
            subtitle: user.website ?? 'Not provided',
            onTap: websiteUri == null
                ? null
                : () async => _openUri(context, websiteUri),
          ),
          const Divider(),
          _OrganizationSection(user: user),
          if (kDebugMode && token != null) ...[
            const Divider(),
            _CopyTokenButton(token: token),
          ],
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: onTap == null ? null : const Icon(Icons.open_in_new, size: 18),
      onTap: onTap,
    );
  }
}

class _OrganizationSection extends StatelessWidget {
  const _OrganizationSection({required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DetailTile(
          icon: Icons.location_on_outlined,
          title: 'Address',
          subtitle:
          '${user.address.street}, ${user.address.suite}\n'
              '${user.address.city}, ${user.address.zipcode}\n'
              'Geo: (${user.address.geo.lat}, ${user.address.geo.lng})',
        ),
        const Divider(),
        _DetailTile(
          icon: Icons.business_outlined,
          title: user.company.name,
          subtitle: user.company.catchPhrase,
        ),
      ],
    );
  }
}

class _CopyTokenButton extends StatelessWidget {
  const _CopyTokenButton({required this.token});

  final String token;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton.icon(
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: token));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Token copied to clipboard')),
          );
        },
        icon: const Icon(Icons.copy),
        label: const Text('Copy token to clipboard'),
      ),
    );
  }
}