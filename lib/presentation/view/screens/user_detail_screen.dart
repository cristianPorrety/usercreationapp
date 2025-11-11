import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:usercreation_app/core/l10n/app_localizations.dart';
import 'package:usercreation_app/domain/entity/address_entity.dart';
import 'package:usercreation_app/domain/entity/user_entity.dart';
import 'package:usercreation_app/presentation/cubit/user_detail/user_detail_cubit.dart';
import 'package:usercreation_app/presentation/cubit/user_detail/user_detail_state.dart';
import 'package:usercreation_app/presentation/view/widgets/edit_address_bottom_sheet.dart';
import 'package:usercreation_app/presentation/view/widgets/show_imagesources_bottomsheet.dart';
import 'package:usercreation_app/presentation/view/widgets/snackbar_manager.dart';

import '../../cubit/home/home_cubit.dart';

//TODO:
// 2. add error messages when photo could not be uploaded on fb strg
// 3. add widget test and unit test
// 4. add readme


class UserDetailScreen extends StatefulWidget {
  final UserEntity user;

  const UserDetailScreen({super.key, required this.user});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isEditingUserInfo = false;
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  DateTime? _selectedDateOfBirth;
  String? _newPhotoPath;
  late final AppLocalizations l10n;


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final initialUser = context.read<UserDetailCubit>().state.user;
    _firstNameController = TextEditingController(text: initialUser.firstName);
    _lastNameController = TextEditingController(text: initialUser.lastName);
    _selectedDateOfBirth = initialUser.dateOfBirth;
  }
  
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    l10n = AppLocalizations.of(context);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }



  void _showDatePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) {
        DateTime selectedDate = _selectedDateOfBirth ?? DateTime.now();
        return Container(
          height: 300,
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: Text(l10n.translate('cancel')),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    child: Text(l10n.translate('save')),
                    onPressed: () {
                      setState(() {
                        _selectedDateOfBirth = selectedDate;
                      });
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: selectedDate,
                  maximumDate: DateTime.now(),
                  minimumYear: 1900,
                  onDateTimeChanged: (DateTime newDate) {
                    selectedDate = newDate;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveUserInfo() async {

    final userDetailCubit = context.read<UserDetailCubit>();
    final currentUser = userDetailCubit.state.user;
    final pendingPhotoPath = _newPhotoPath;

    final updatedUser = currentUser.copyWith(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      dateOfBirth: _selectedDateOfBirth,
      photoUrl: pendingPhotoPath ?? currentUser.photoUrl,
    );

    await userDetailCubit.updateUser(
      updatedUser,
      newPhotoPath: pendingPhotoPath,
    );
    
    setState(() {
      _isEditingUserInfo = false;
      _newPhotoPath = null;
    });

  }

  void _addNewAddress() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditAddressBottomSheet(
        userId: context.read<UserDetailCubit>().state.user.id!,
        onSave: (address) {
          final cubit = context.read<UserDetailCubit>();
          final currentUser = cubit.state.user;
          final updatedUser = currentUser.copyWith(
            addresses: [...currentUser.addresses, address],
          );
          cubit.updateUser(updatedUser);
        },
      ),
    );
  }

  void _editAddress(AddressEntity address) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bContext) => EditAddressBottomSheet(
        userId: context.read<UserDetailCubit>().state.user.id!,
        address: address,
        onSave: (updatedAddress) {
          final cubit = context.read<UserDetailCubit>();
          final currentUser = cubit.state.user;
          final updatedAddresses = currentUser.addresses.map((a) {
            return a.id == updatedAddress.id ? updatedAddress : a;
          }).toList();

          final updatedUser = currentUser.copyWith(addresses: updatedAddresses);
          cubit.updateUser(updatedUser);
        },
      ),
    );
  }

  Widget _buildUserInfoTab(UserDetailState state) {
    final user = state.user;
    final photoUrl = _newPhotoPath ?? user.photoUrl;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Edit button
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: Icon(_isEditingUserInfo ? Icons.close : Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditingUserInfo = !_isEditingUserInfo;
                  if (!_isEditingUserInfo) {
                    // Reset values
                    _firstNameController.text = user.firstName;
                    _lastNameController.text = user.lastName;
                    _selectedDateOfBirth = user.dateOfBirth;
                    _newPhotoPath = null;
                  }
                });
              },
            ),
          ),
          
          // Profile Photo with Camera Icon
          GestureDetector(
            onTap: _isEditingUserInfo ? _showImageSourceActionSheet : null,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[500],
                    border: Border.all(
                      color: Theme.of(context).dividerColor,
                      width: 1.5,
                    ),
                    image: photoUrl != null
                        ? DecorationImage(
                            image: photoUrl.startsWith('http')
                                ? NetworkImage(photoUrl)
                                : FileImage(File(photoUrl)) as ImageProvider,
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: photoUrl == null
                      ? Center(
                          child: Text(
                            '${user.firstName[0]}${user.lastName[0]}'.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                        )
                      : null,
                ),
                if (_isEditingUserInfo)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDarkMode ? Colors.grey[800]! : Colors.white,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // First Name
          TextField(
            controller: _firstNameController,
            enabled: _isEditingUserInfo,
            decoration: InputDecoration(
              labelText: l10n.translate('first_name'),
            ),
          ),
          const SizedBox(height: 16),

          // Last Name
          TextField(
            controller: _lastNameController,
            enabled: _isEditingUserInfo,
            decoration: InputDecoration(
              labelText: l10n.translate('last_name'),
            ),
          ),
          const SizedBox(height: 16),

          // Date of Birth
          InkWell(
            onTap: _isEditingUserInfo ? () => _showDatePicker() : null,
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.translate('date_of_birth'),
              ),
              child: Text(
                _selectedDateOfBirth != null
                    ? '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}'
                    : '',
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImageSourceActionSheet() async {
    showImageSourceActionSheet(context, (XFile? pickedFile) {
      if(pickedFile == null) {
        SnackBarManager.error(context, l10n.translate('no_image_selected'));
        return;
      }
      setState(() {
        _newPhotoPath = pickedFile.path;
      });
    });
  }

  Widget _buildResidenceInfoTab(UserDetailState state) {
    final user = state.user;
    return Column(
      children: [
        // Add Address Button
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _addNewAddress,
              icon: const Icon(Icons.add),
              label: Text(l10n.translate('add_address')),
            ),
          ),
        ),
        
        // Delete hint text
        Padding(
          padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 8.0),
          child: Text(
            l10n.translate('swipe_to_delete_hint'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).hintColor,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        
        // Address List
        Expanded(
          child: user.addresses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.location_off,
                        size: 48,
                        color: Theme.of(context).hintColor,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.translate('no_addresses'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  itemCount: user.addresses.length,
                  itemBuilder: (context, index) {
                    final address = user.addresses[index];
                    return Dismissible(
                      key: Key(address.id!),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.only(bottom: 12),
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
                            title: Text(l10n.translate('delete_address')),
                            content: Text(l10n.translate('confirm_delete_address')),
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
                        ) ?? false;
                      },
                      onDismissed: (direction) {
                        final addressToRemove = address;
                        final cubit = context.read<UserDetailCubit>();
                        final currentAddresses = List<AddressEntity>.from(user.addresses);
                        if (index < currentAddresses.length) {
                          currentAddresses.removeAt(index);
                          final updatedUser = user.copyWith(addresses: currentAddresses);
                          cubit.updateLocalUser(updatedUser);
                        }

                        // Show undo snackbar
                        SnackBarManager.interactive(
                            context,
                            message: l10n.translate('address_deleted'),
                            actionText: l10n.translate('undo'),
                            onAction: () {
                              final latestUser = context.read<UserDetailCubit>().state.user;
                              final restoredAddresses = List<AddressEntity>.from(latestUser.addresses);
                              restoredAddresses.insert(index, addressToRemove);
                              context
                                  .read<UserDetailCubit>()
                                  .updateLocalUser(latestUser.copyWith(addresses: restoredAddresses));
                        });
                      },
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          title: Text(
                            address.address,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          subtitle: Text(
                            '${address.city}, ${address.department}, ${address.country}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _editAddress(address),
                            tooltip: l10n.translate('edit_address'),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserDetailCubit, UserDetailState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          previous.saveSuccess != current.saveSuccess,
      listener: (context, state) {
        if (state.errorMessage != null) {
          SnackBarManager.error(context, l10n.translate(state.errorMessage!));
          context.read<UserDetailCubit>().resetStatus();
        } else if (state.saveSuccess) {
          _firstNameController.text = state.user.firstName;
          _lastNameController.text = state.user.lastName;
          _selectedDateOfBirth = state.user.dateOfBirth;
          SnackBarManager.info(context, l10n.translate('user_updated'));
          context.read<UserDetailCubit>().resetStatus();
          context.read<HomeCubit>().loadUsers();
        }
      },
      builder: (context, state) {
        final user = state.user;
        return Scaffold(
          appBar: AppBar(
            title: Text('${user.firstName} ${user.lastName}'),
            bottom: TabBar(
              controller: _tabController,
              onTap: (index) {
                setState(() {
                  if (index == 1) {
                    _isEditingUserInfo = false;
                  }
                });
              },
              tabs: [
                Tab(text: l10n.translate('user_info')),
                Tab(text: l10n.translate('residence_info')),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _buildUserInfoTab(state),
              _buildResidenceInfoTab(state),
            ],
          ),
          floatingActionButton: _isEditingUserInfo
              ? Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state.isSaving ? null : _saveUserInfo,
                      child: state.isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.translate('save')),
                    ),
                  ),
                )
              : null,
          floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }
}
