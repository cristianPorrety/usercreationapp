import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:usercreation_app/presentation/view/widgets/snackbar_manager.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entity/user_entity.dart';
import '../../../domain/uses_cases/update_user.dart';
import '../../../domain/uses_cases/upload_profile_photo.dart';
import '../../cubit/home/home_cubit.dart';
import '../../cubit/user_detail/user_detail_cubit.dart';
import '../screens/user_detail_screen.dart';

class UserListItem extends StatelessWidget {
  final UserEntity user;

  const UserListItem({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Dismissible(
      key: Key(user.id!),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete,
          color: Colors.white,
          size: 32,
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.translate('delete')),
            content: Text('${l10n.translate('delete')} ${user.firstName} ${user.lastName}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.translate('cancel')),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(
                  l10n.translate('delete'),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        context.read<HomeCubit>().deleteUser(user.id!);
        SnackBarManager.info(context, l10n.translate('user_deleted'));
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          contentPadding: const EdgeInsets.all(12),
          leading: CircleAvatar(
            radius: 30,
            backgroundImage: user.photoUrl != null && user.photoUrl!.startsWith('http')
                ? NetworkImage(user.photoUrl!)
                : user.photoUrl != null
                    ? FileImage(File(user.photoUrl!)) as ImageProvider
                    : null,
            child: user.photoUrl == null
                ? Text(
                    '${user.firstName[0]}${user.lastName[0]}'.toUpperCase(),
                    style: const TextStyle(fontSize: 20),
                  )
                : null,
          ),
          title: Text('${user.firstName} ${user.lastName}'),
          subtitle: Text(
            '${user.dateOfBirth.day}/${user.dateOfBirth.month}/${user.dateOfBirth.year}',
          ),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: () {
            context.read<UserDetailCubit>().setUser(user);

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserDetailScreen(user: user),
                ),
              );
          },
        ),
      ),
    );
  }
}
