import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/l10n/app_localizations.dart';

typedef XFileCallback = void Function(XFile? file);

Future<void> showImageSourceActionSheet(BuildContext context, XFileCallback onImageSelected) async {
  final l10n = AppLocalizations.of(context);
  final result = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: Text(l10n.translate('choose_from_gallery')),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: Text(l10n.translate('take_photo')),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
        ],
      ),
    ),
  );

  if (result != null) {
    final pickedFile = await ImagePicker().pickImage(
      source: result,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      onImageSelected(pickedFile);
    }
  }
}