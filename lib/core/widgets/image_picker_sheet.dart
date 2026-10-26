import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants/app_assets.dart';
import '../constants/app_colors.dart';
import '../utils/p_text.dart';
import '../utils/sdp.dart';
import '../utils/toast_helper.dart';

enum ImagePickerSource { camera, gallery }

class ImagePickerSheet {
  ImagePickerSheet._();

  static List<ImagePickerSource> availableSources({bool cameraOnly = false}) =>
      cameraOnly
      ? const [ImagePickerSource.camera]
      : const [ImagePickerSource.camera, ImagePickerSource.gallery];

  static Future<File?> pick(
    BuildContext context, {
    bool cameraOnly = false,
  }) async {
    final sources = availableSources(cameraOnly: cameraOnly);
    final option = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(16.sdpRadius),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 12.sdpSpace),
              Container(
                width: 40.sdpSize,
                height: 4.sdpSize,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2.sdpRadius),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16.sdpSpace,
                  16.sdpSpace,
                  16.sdpSpace,
                  8.sdpSpace,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PText.title(
                    'Choose Image',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Divider(color: AppColors.border, height: 1),
              ListTile(
                leading: Container(
                  width: 40.sdpSize,
                  height: 40.sdpSize,
                  child: Center(
                    child: SvgPicture.asset(AppAssets.uploadCamera),
                  ),
                ),
                title: PText.subTitle('Camera', fontWeight: FontWeight.w500),
                subtitle: PText.small(
                  'Take a photo',
                  fontColor: AppColors.textGrey,
                ),
                onTap: () => Navigator.pop(context, 'camera'),
              ),
              if (sources.contains(ImagePickerSource.gallery)) ...[
                Divider(
                  color: AppColors.border,
                  height: 1,
                  indent: 68.sdpSpace,
                ),
                ListTile(
                  leading: Container(
                    width: 40.sdpSize,
                    height: 40.sdpSize,
                    child: Center(
                      child: SvgPicture.asset(AppAssets.uploadGallery),
                    ),
                  ),
                  title: PText.subTitle('Gallery', fontWeight: FontWeight.w500),
                  subtitle: PText.small(
                    'Choose from gallery',
                    fontColor: AppColors.textGrey,
                  ),
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),
              ],
              SizedBox(height: 12.sdpSpace),
            ],
          ),
        ),
      ),
    );

    if (option == null) return null;

    final picker = ImagePicker();
    XFile? picked;

    switch (option) {
      case 'camera':
        final status = await Permission.camera.request();
        if (status.isDenied || status.isPermanentlyDenied) {
          if (context.mounted) {
            ToastHelper.show(
              context,
              'Camera permission denied',
              isError: true,
            );
            if (status.isPermanentlyDenied) openAppSettings();
          }
          return null;
        }
        picked = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
          maxWidth: 1024,
          maxHeight: 1024,
        );
        break;
      case 'gallery':
        // photos permission (iOS) / storage (android <33) - permission_handler handles
        final status = await Permission.photos.request();
        // fallback for android
        final storageStatus = await Permission.storage.request();
        if ((status.isDenied && storageStatus.isDenied) ||
            status.isPermanentlyDenied) {
          // still allow picker - image_picker will handle system picker
        }
        picked = await picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
          maxWidth: 1024,
          maxHeight: 1024,
        );
        break;
    }

    if (picked == null) return null;
    return File(picked.path);
  }

  static Future<File?> pickVideo(
    BuildContext context, {
    bool cameraOnly = false,
  }) async {
    final sources = availableSources(cameraOnly: cameraOnly);
    final option = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(16.sdpRadius),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 12.sdpSpace),
              Container(
                width: 40.sdpSize,
                height: 4.sdpSize,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2.sdpRadius),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  16.sdpSpace,
                  16.sdpSpace,
                  16.sdpSpace,
                  8.sdpSpace,
                ),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: PText.title(
                    'Choose Video',
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Divider(color: AppColors.border, height: 1),
              ListTile(
                leading: Container(
                  width: 40.sdpSize,
                  height: 40.sdpSize,
                  child: Center(
                    child: SvgPicture.asset(AppAssets.uploadCamera),
                  ),
                ),
                title: PText.subTitle('Camera', fontWeight: FontWeight.w500),
                subtitle: PText.small(
                  'Record video',
                  fontColor: AppColors.textGrey,
                ),
                onTap: () => Navigator.pop(context, 'camera'),
              ),
              if (sources.contains(ImagePickerSource.gallery)) ...[
                Divider(
                  color: AppColors.border,
                  height: 1,
                  indent: 68.sdpSpace,
                ),
                ListTile(
                  leading: Container(
                    width: 40.sdpSize,
                    height: 40.sdpSize,
                    child: Center(
                      child: SvgPicture.asset(AppAssets.uploadGallery),
                    ),
                  ),
                  title: PText.subTitle('Gallery', fontWeight: FontWeight.w500),
                  subtitle: PText.small(
                    'Choose from gallery',
                    fontColor: AppColors.textGrey,
                  ),
                  onTap: () => Navigator.pop(context, 'gallery'),
                ),
              ],
              SizedBox(height: 12.sdpSpace),
            ],
          ),
        ),
      ),
    );
    if (option == null) return null;
    final picker = ImagePicker();
    XFile? picked;
    if (option == 'camera') {
      final status = await Permission.camera.request();
      if (status.isDenied || status.isPermanentlyDenied) {
        if (context.mounted) {
          ToastHelper.show(context, 'Camera permission denied', isError: true);
          if (status.isPermanentlyDenied) openAppSettings();
        }
        return null;
      }
      picked = await picker.pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 30),
      );
    } else {
      picked = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 60),
      );
    }
    if (picked == null) return null;
    return File(picked.path);
  }
}
