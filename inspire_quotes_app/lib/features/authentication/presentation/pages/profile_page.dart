import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:inspire_quotes_app/features/authentication/presentation/bloc/auth_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (!state.isSignedIn || state.user == null) {
            return Center(
              child: ElevatedButton.icon(
                onPressed: () => context.read<AuthBloc>().add(AuthSignInRequested()),
                icon: const Icon(Icons.login),
                label: const Text('Sign in with Google'),
              ),
            );
          }
          final user = state.user!;
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: user.photoURL != null ? NetworkImage(user.photoURL!) : null,
                  child: user.photoURL == null ? const Icon(Icons.person, size: 40) : null,
                ),
                const SizedBox(height: 12),
                Text(user.displayName ?? 'User', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(user.email ?? '', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () => context.read<AuthBloc>().add(AuthSignOutRequested()),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}



