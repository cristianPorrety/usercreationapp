import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:usercreation_app/presentation/cubit/home/home_cubit.dart';
import '../../../core/data/countries_data.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entity/address_entity.dart';
import '../../../domain/entity/user_entity.dart';
import '../../cubit/create_user/create_user_cubit.dart';
import '../../cubit/create_user/create_user_state.dart';
import '../../cubit/user_form/user_form_cubit.dart';
import '../../cubit/user_form/user_form_state.dart';
import '../widgets/show_imagesources_bottomsheet.dart';
import '../widgets/snackbar_manager.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  late final AnimationController _controller;
  late final Animation<double> _twoStep; // 0.0 -> 0.5 -> 1.0
  late final AppLocalizations l10n;


  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800), // total animation time
      debugLabel: 'twoStepProgress',
    );

    // A single controller drives a 2-stage value using TweenSequence:
    // first half: 0.0 → 0.5 (easeOut), second half: 0.5 → 1.0 (easeIn)
    _twoStep = Tween(begin: 0.0, end: 0.5).chain(CurveTween(curve: Curves.easeOut)).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    l10n = AppLocalizations.of(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    showImageSourceActionSheet(context, (XFile? pickedFile) {
      if(pickedFile == null) {
        SnackBarManager.error(context, l10n.translate('no_image_selected'));
        return;
      }
      setState(() {
        context.read<UserFormCubit>().updateProfilePhoto(pickedFile.path);
      });
    });

  }

  void _showDatePicker(BuildContext context, UserFormState state) {
    showCupertinoModalPopup(
      context: context,
      builder: (BuildContext context) {
        DateTime selectedDate = state.dateOfBirth ?? DateTime.now();
        return Container(
          height: 300,
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: Text(AppLocalizations.of(context).translate('cancel')),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    child: Text(AppLocalizations.of(context).translate('save')),
                    onPressed: () {
                      context
                          .read<UserFormCubit>()
                          .updateDateOfBirth(selectedDate);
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

  void _nextPage(BuildContext context, UserFormState state) {

    if (_currentPage == 0) {
      if (!state.isPage1Valid) {
        String errorMessage = '';
        if (state.firstName.isEmpty) {
          errorMessage = '${l10n.translate('first_name')} ${l10n.translate('is_required')}';
        } else if (state.lastName.isEmpty) {
          errorMessage = '${l10n.translate('last_name')} ${l10n.translate('is_required')}';
        } else if (state.dateOfBirth == null) {
          errorMessage = '${l10n.translate('date_of_birth')} ${l10n.translate('is_required')}';
        }

        SnackBarManager.error(context, errorMessage);
        return;
      }

      _controller.forward(from: _controller.value);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _saveUser(BuildContext context, UserFormState state) {

    if (!state.isPage2Valid) {
      String errorMessage = '';
      if (state.country.isEmpty) {
        errorMessage = '${l10n.translate('country')} ${l10n.translate('is_required')}';
      } else if (state.department.isEmpty) {
        errorMessage = '${l10n.translate('department')} ${l10n.translate('is_required')}';
      } else if (state.city.isEmpty) {
        errorMessage = '${l10n.translate('city')} ${l10n.translate('is_required')}';
      } else if (state.address.isEmpty) {
        errorMessage = '${l10n.translate('address')} ${l10n.translate('is_required')}';
      }

      SnackBarManager.error(context, errorMessage);
      return;
    }

    final address = AddressEntity(
      country: state.country,
      department: state.department,
      city: state.city,
      address: state.address,
    );

    final user = UserEntity(
      firstName: state.firstName,
      lastName: state.lastName,
      dateOfBirth: state.dateOfBirth!,
      photoUrl: state.photoPath,
      addresses: [address],
    );

    final createUserCubit = context.read<CreateUserCubit>();
    if (createUserCubit.state is CreateUserSubmitting) {
      return;
    }

    createUserCubit.submit(user);

  }

  @override
  Widget build(BuildContext context) {

    return BlocListener<CreateUserCubit, CreateUserState>(
      listener: (context, state) {
        if (state is CreateUserFailure) {
          SnackBarManager.error(context, l10n.translate(state.message));
        } else if (state is CreateUserSuccess) {
          context.read<UserFormCubit>().resetForm();
          context.read<CreateUserCubit>().reset();
          context.read<HomeCubit>().loadUsers();
          context.pop();
          SnackBarManager.info(context, AppLocalizations.of(context).translate('user_added'));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.translate('create_user')),
        ),
        body: BlocBuilder<UserFormCubit, UserFormState>(
          builder: (context, state) {
            return Column(
              children: [
                // Page indicator
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: AnimatedBuilder(
                            animation: _twoStep,
                            builder: (_, __) {
                              return LinearProgressIndicator(
                                value: _twoStep.value,
                                backgroundColor: Colors.grey[300],
                              );
                          }
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text('${_currentPage + 1}/2'),
                    ],
                  ),
                ),

                // PageView
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (page) {
                      setState(() {
                        _currentPage = page;
                      });
                    },
                    children: [
                      _buildPage1(context, state),
                      _buildPage2(context, state),
                    ],
                  ),
                ),

                // Navigation buttons
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      if (_currentPage > 0)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              _controller.reverse(from: _controller.value);
                              _pageController.previousPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                              );
                            },
                            child: Text(l10n.translate('previous')),
                          ),
                        ),
                      if (_currentPage > 0) const SizedBox(width: 16),
                      Expanded(
                        child: BlocBuilder<CreateUserCubit, CreateUserState>(
                          builder: (context, createState) {
                            final isSubmitting = createState is CreateUserSubmitting;

                            return ElevatedButton(
                              onPressed: isSubmitting
                                  ? null
                                  : () {
                                      if (_currentPage == 0) {
                                        _nextPage(context, state);
                                      } else {
                                        _saveUser(context, state);
                                      }
                                    },
                              child: isSubmitting
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Text(
                                      _currentPage == 0
                                          ? l10n.translate('next')
                                          : l10n.translate('save'),
                                    ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPage1(BuildContext context, UserFormState state) {

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.translate('user_info'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),

          // Profile Photo
          Center(
            child: GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[300],
                  image: state.photoPath != null
                      ? DecorationImage(
                    image: FileImage(File(state.photoPath!)),
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
                child: state.photoPath == null
                    ? const Icon(Icons.add_a_photo, size: 40)
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _pickImage,
              child: Text(l10n.translate('select_photo')),
            ),
          ),
          const SizedBox(height: 24),

          // First Name
          BlocBuilder<UserFormCubit, UserFormState>(
            buildWhen: (previous, current) => previous.firstName != current.firstName,
            builder: (context, state) {
              return TextFormField(
                initialValue: state.firstName,
                decoration: InputDecoration(
                  labelText: l10n.translate('first_name'),
                ),
                onChanged: (value) {
                  context.read<UserFormCubit>().updateFirstName(value);
                },
              );
            }
          ),
          const SizedBox(height: 16),

          // Last Name
          BlocBuilder<UserFormCubit, UserFormState>(
            buildWhen: (previous, current) => previous.lastName != current.lastName,
            builder: (context, state) {
              return TextFormField(
                initialValue: state.lastName,
                decoration: InputDecoration(
                  labelText: l10n.translate('last_name'),
                ),
                onChanged: (value) {
                  context.read<UserFormCubit>().updateLastName(value);
                },
              );
            }
          ),
          const SizedBox(height: 16),

          // Date of Birth
          InkWell(
            onTap: () => _showDatePicker(context, state),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.translate('date_of_birth'),
              ),
              child: BlocBuilder<UserFormCubit, UserFormState>(
                buildWhen: (previous, current) => previous.dateOfBirth != current.dateOfBirth,
                builder:(context, state) {
                  return Text(
                    state.dateOfBirth != null
                        ? '${state.dateOfBirth!.day}/${state.dateOfBirth!.month}/${state.dateOfBirth!.year}'
                        : l10n.translate('select_date'),
                  );
                }
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage2(BuildContext context, UserFormState state) {
    final countries = CountriesData.getCountries();
    final departments = state.country.isNotEmpty
        ? CountriesData.getDepartments(state.country)
        : <String>[];
    final cities = state.country.isNotEmpty && state.department.isNotEmpty
        ? CountriesData.getCities(state.country, state.department)
        : <String>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.translate('residence_info'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 24),

          // Country
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              labelText: l10n.translate('country'),
            ),
            value: state.country.isEmpty ? null : state.country,
            items: countries.map((country) {
              return DropdownMenuItem(
                value: country,
                child: Text(country),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                context.read<UserFormCubit>().updateCountry(value);
              }
            },
          ),
          const SizedBox(height: 16),

          // Department (only show if country is selected)
          if (state.country.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: l10n.translate('department'),
              ),
              value: state.department.isEmpty ? null : state.department,
              items: departments.map((dept) {
                return DropdownMenuItem(
                  value: dept,
                  child: Text(dept),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<UserFormCubit>().updateDepartment(value);
                }
              },
            ),
            const SizedBox(height: 16),
          ],

          // City (only show if department is selected)
          if (state.department.isNotEmpty) ...[
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: l10n.translate('city'),
              ),
              value: state.city.isEmpty ? null : state.city,
              items: cities.map((city) {
                return DropdownMenuItem(
                  value: city,
                  child: Text(city),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<UserFormCubit>().updateCity(value);
                }
              },
            ),
            const SizedBox(height: 16),
          ],

          // Address (always visible)
          TextField(
            decoration: InputDecoration(
              labelText: l10n.translate('address'),
            ),
            maxLines: 3,
            onChanged: (value) {
              context.read<UserFormCubit>().updateAddress(value);
            },
          ),
        ],
      ),
    );
  }
}
