import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/primary_button.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/profile_top_card.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _dobController;
  late TextEditingController _genderController;
  late TextEditingController _bloodGroupController;
  late TextEditingController _aadhaarController;
  late TextEditingController _mobileController;
  late TextEditingController _altMobileController;
  late TextEditingController _emergencyController;
  late TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state.profile;
    _nameController = TextEditingController(text: profile?.name ?? '');
    _dobController = TextEditingController(text: profile?.dob ?? '');
    _genderController = TextEditingController(text: profile?.gender ?? '');
    _bloodGroupController = TextEditingController(
      text: profile?.bloodGroup ?? '',
    );
    _aadhaarController = TextEditingController(text: profile?.aadhaar ?? '');
    _mobileController = TextEditingController(
      text: profile?.mobileNumber ?? '',
    );
    _altMobileController = TextEditingController(
      text: profile?.alternateMobile == '-'
          ? ''
          : profile?.alternateMobile ?? '',
    );
    _emergencyController = TextEditingController(
      text: profile?.emergencyContact ?? '',
    );
    _addressController = TextEditingController(text: profile?.location ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _genderController.dispose();
    _bloodGroupController.dispose();
    _aadhaarController.dispose();
    _mobileController.dispose();
    _altMobileController.dispose();
    _emergencyController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;

    final updateData = <String, dynamic>{
      'name': _nameController.text.trim(),
      'firstName': _nameController.text.trim(),
      'dob': _dobController.text.trim(),
      'dateOfBirth': _dobController.text.trim(),
      'gender': _genderController.text.trim(),
      'bloodGroup': _bloodGroupController.text.trim(),
      'aadhaarNumber': _aadhaarController.text.trim(),
      'alternateMobile': _altMobileController.text.trim(),
      'emergencyContact': _emergencyController.text.trim(),
      'address': _addressController.text.trim(),
      'mobileNumber': _mobileController.text.trim(),
      'mobile': _mobileController.text.trim(),
    };

    final profileState = context.read<ProfileBloc>().state;
    if (profileState.photoUrl != null) {
      updateData['profileImageUrl'] = profileState.photoUrl;
      updateData['photoUrl'] = profileState.photoUrl;
    }
    if (profileState.photoFileId != null) {
      updateData['profileFileId'] = profileState.photoFileId;
    }

    context.read<ProfileBloc>().add(SaveProfile(updateData));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state.saved) {
          ToastHelper.show(context, 'Profile updated successfully');
          Navigator.pop(context);
        } else if (state.error != null) {
          ToastHelper.show(context, state.error!, isError: true);
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: const CommonAppBar(title: 'Edit Profile'),
          body: SafeArea(
            top: false,
            bottom: Platform.isIOS ? false : true,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: EdgeInsets.all(16.sdpSpace),
                children: [
                  if (state.profile != null) ...[
                    ProfileTopCard(
                      profile: state.profile!,
                      photoBytes: state.photoBytes,
                      showActive: false,
                      showUpload: true,
                      isEditMode: true,
                    ),
                    SizedBox(height: 16.sdpSpace),
                  ],
                  _field('Full Name', _nameController, isRequired: true),
                  SizedBox(height: 12.sdpSpace),
                  _field(
                    'Mobile Number (Cannot be changed)',
                    _mobileController,
                    enabled: false,
                  ),
                  SizedBox(height: 12.sdpSpace),
                  _field('Date of Birth', _dobController),
                  SizedBox(height: 12.sdpSpace),
                  _field('Gender', _genderController),
                  SizedBox(height: 12.sdpSpace),
                  _field('Blood Group', _bloodGroupController),
                  SizedBox(height: 12.sdpSpace),
                  _field('Aadhaar Number', _aadhaarController),
                  SizedBox(height: 12.sdpSpace),
                  _field('Alternate Mobile', _altMobileController),
                  SizedBox(height: 12.sdpSpace),
                  _field('Emergency Contact', _emergencyController),
                  SizedBox(height: 12.sdpSpace),
                  _field('Address / Location', _addressController),
                  SizedBox(height: 24.sdpSpace),
                  PrimaryButton(
                    label: state.loading ? 'Saving...' : 'Save Changes',
                    onPressed: state.loading ? null : _onSave,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool isRequired = false,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PText.small(
          label,
          fontColor: enabled
              ? AppColors.textGrey
              : AppColors.textGrey.withOpacity(0.6),
          fontWeight: FontWeight.w600,
        ),
        SizedBox(height: 6.sdpSpace),
        TextFormField(
          controller: controller,
          enabled: enabled,
          validator: isRequired
              ? (val) => val == null || val.trim().isEmpty
                    ? 'This field is required'
                    : null
              : null,
          decoration: InputDecoration(
            filled: true,
            fillColor: enabled
                ? Colors.white
                : AppColors.borderLight.withOpacity(0.5),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16.sdpSpace,
              vertical: 12.sdpSpace,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.sdpRadius),
              borderSide: BorderSide(color: AppColors.borderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.sdpRadius),
              borderSide: BorderSide(color: AppColors.borderLight),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.sdpRadius),
              borderSide: BorderSide(
                color: AppColors.borderLight.withOpacity(0.5),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
