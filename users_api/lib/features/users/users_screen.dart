import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'new_user_screen.dart';
import 'user.dart';
import 'user_detail_screen.dart';
import 'users_model.dart';
import 'widgets/empty_users_view.dart';
import 'widgets/generic_error_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/offline_view.dart';
import 'widgets/request_error_view.dart';
import 'widgets/server_error_view.dart';
import 'widgets/user_tile.dart';
import 'widgets/users_filter_bar.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final cityFilter = context.watch<SettingsModel>().city;
    final visibleUsers = cityFilter == null
        ? m.items
        : m.items.where((u) => u.address.city == cityFilter).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NewUserScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: _buildBody(context, m, visibleUsers, cityFilter),
    );
  }

  Widget _buildBody(
      BuildContext context,
      UsersModel m,
      List<User> visibleUsers,
      String? cityFilter,
      ) {
    if (m.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return switch (m.error) {
      null => Column(
        children: [
          if (m.fromCache) OfflineBanner(onRetry: m.load),
          if (cityFilter != null)
            UsersFilterBar(
              selectedCity: cityFilter,
              visibleCount: visibleUsers.length,
              onClear: () async =>
                  context.read<SettingsModel>().setCity(null),
            ),
          Expanded(
            child: visibleUsers.isEmpty
                ? EmptyUsersView(
              hasFilter: cityFilter != null,
              onResetFilter: () async =>
                  context.read<SettingsModel>().setCity(null),
            )
                : RefreshIndicator(
              onRefresh: m.load,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: visibleUsers.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (ctx, index) {
                  final user = visibleUsers[index];
                  return UserTile(
                    user: user,
                    onTap: () async {
                      await Navigator.of(ctx).push(
                        MaterialPageRoute<void>(
                          builder: (_) => UserDetailScreen(user: user),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
      NoConnectionException() => OfflineView(onRetry: m.load),
      NotFoundException() => RequestErrorView(
        message: 'The requested users resource was not found (404).',
        onRetry: m.load,
      ),
      UnauthorizedException() => RequestErrorView(
        message: 'You are not authorized to view this resource (401).',
        onRetry: m.load,
      ),
      ServerException(:final status) => ServerErrorView(
        status: status,
        onRetry: m.load,
      ),
      BadResponseException(:final detail) => GenericErrorView(
        detail: detail,
        onRetry: m.load,
      ),
    };
  }
}