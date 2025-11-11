import 'package:flutter/material.dart';
import 'package:usercreation_app/presentation/view/widgets/snackbar_manager.dart';
import 'package:uuid/uuid.dart';
import '../../../core/data/countries_data.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/entity/address_entity.dart';

class EditAddressBottomSheet extends StatefulWidget {
  final String userId;
  final AddressEntity? address;
  final Function(AddressEntity) onSave;

  const EditAddressBottomSheet({
    super.key,
    required this.userId,
    this.address,
    required this.onSave,
  });

  @override
  State<EditAddressBottomSheet> createState() => _EditAddressBottomSheetState();
}

class _EditAddressBottomSheetState extends State<EditAddressBottomSheet> {
  late TextEditingController _addressController;
  String _selectedCountry = '';
  String _selectedDepartment = '';
  String _selectedCity = '';

  @override
  void initState() {
    super.initState();
    if (widget.address != null) {
      _selectedCountry = widget.address!.country;
      _selectedDepartment = widget.address!.department;
      _selectedCity = widget.address!.city;
      _addressController = TextEditingController(text: widget.address!.address);
    } else {
      _addressController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _save() {
    if (_selectedCountry.isEmpty ||
        _selectedDepartment.isEmpty ||
        _selectedCity.isEmpty ||
        _addressController.text.isEmpty) {
      return;
    }

    final address = AddressEntity(
      id: widget.address?.id ?? const Uuid().v4(),
      country: _selectedCountry,
      department: _selectedDepartment,
      city: _selectedCity,
      address: _addressController.text,
    );

    widget.onSave(address);
    Navigator.of(context).pop();
    
    SnackBarManager.info(context, AppLocalizations.of(context).translate('user_updated'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final countries = CountriesData.getCountries();
    final departments = _selectedCountry.isNotEmpty
        ? CountriesData.getDepartments(_selectedCountry)
        : <String>[];
    final cities = _selectedCountry.isNotEmpty && _selectedDepartment.isNotEmpty
        ? CountriesData.getCities(_selectedCountry, _selectedDepartment)
        : <String>[];

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.address != null
                      ? l10n.translate('edit_address')
                      : l10n.translate('add_address'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Country
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: l10n.translate('country'),
                    ),
                    value: _selectedCountry.isEmpty ? null : _selectedCountry,
                    items: countries.map((country) {
                      return DropdownMenuItem(
                        value: country,
                        child: Text(country),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCountry = value ?? '';
                        _selectedDepartment = '';
                        _selectedCity = '';
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Department
                  if (_selectedCountry.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: l10n.translate('department'),
                      ),
                      value: _selectedDepartment.isEmpty ? null : _selectedDepartment,
                      items: departments.map((dept) {
                        return DropdownMenuItem(
                          value: dept,
                          child: Text(dept),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedDepartment = value ?? '';
                          _selectedCity = '';
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // City
                  if (_selectedDepartment.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        labelText: l10n.translate('city'),
                      ),
                      value: _selectedCity.isEmpty ? null : _selectedCity,
                      items: cities.map((city) {
                        return DropdownMenuItem(
                          value: city,
                          child: Text(city),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCity = value ?? '';
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Address
                  TextField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      labelText: l10n.translate('address'),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),

          // Save button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(l10n.translate('save')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
