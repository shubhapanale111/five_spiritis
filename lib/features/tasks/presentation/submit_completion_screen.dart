import 'package:dashed_border/dashed_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_routes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/toast_helper.dart';
import '../../../core/widgets/common_app_bar.dart';
import '../../../core/widgets/common_text_field.dart';
import '../../../core/widgets/image_picker_sheet.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../data/repositories/task_repository.dart';
import '../data/mock_tasks.dart';
import '../models/task_models.dart';
import '../widgets/task_widgets.dart';
import 'tasks_dialogs.dart';

/// Media picking is simulated with mock thumbnails — no real API.
class SubmitCompletionScreen extends StatefulWidget {
  final String taskId;
  final String? taskTitle;
  final String? taskDate;

  const SubmitCompletionScreen({
    super.key,
    required this.taskId,
    this.taskTitle,
    this.taskDate,
  });

  @override
  State<SubmitCompletionScreen> createState() => _SubmitCompletionScreenState();
}

class _SubmitCompletionScreenState extends State<SubmitCompletionScreen> {
  final _remarkController = TextEditingController();
  final List<TaskMedia> _picked = [];
  bool _submitting = false;
  bool _submittedSuccessfully = false;

  /// Real task title from the selected task, falling back to mock/default.
  String get _resolvedTitle {
    final passed = widget.taskTitle?.trim();
    if (passed != null && passed.isNotEmpty) return passed;
    return MockTasks.instance.byId(widget.taskId)?.title ??
        AppStrings.taskStockAudit;
  }

  /// Real task date from the selected task, falling back to mock/default.
  String get _resolvedDate {
    final passed = widget.taskDate?.trim();
    if (passed != null && passed.isNotEmpty) return passed;
    return MockTasks.instance.byId(widget.taskId)?.dateLabel ??
        AppStrings.taskStockAuditDate;
  }

  @override
  void dispose() {
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _addMedia({required bool isVideo}) async {
    final file = isVideo
        ? await ImagePickerSheet.pickVideo(context, cameraOnly: true)
        : await ImagePickerSheet.pick(context, cameraOnly: true);
    if (!mounted) return;
    if (file == null) return;
    final seq = DateTime.now().millisecondsSinceEpoch;
    setState(() {
      _picked.add(
        TaskMedia(
          id: 'u_${isVideo ? 'v' : 'p'}_$seq',
          isVideo: isVideo,
          url: file.path,
        ),
      );
    });
  }

  void _removeMedia(int index) {
    setState(() => _picked.removeAt(index));
  }

  void _openPreview(int index) {
    Navigator.pushNamed(
      context,
      AppRoutes.uploadedFilePreview,
      arguments: {
        'taskTitle': _resolvedTitle,
        'taskDate': _resolvedDate,
        'media': List<TaskMedia>.of(_picked),
        'initialIndex': index,
      },
    );
  }

  Future<void> _submit() async {
    if (_picked.isEmpty) {
      ToastHelper.show(context, AppStrings.filesRequiredMsg, isError: true);
      return;
    }
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final repository = resolveTaskRepository();
      String? photoUrl;
      String? videoUrl;
      for (final media in _picked) {
        final uploadedUrl = await repository.uploadFile(media.url);
        if (uploadedUrl == null || uploadedUrl.isEmpty) {
          throw Exception('Media upload failed');
        }
        if (media.isVideo) {
          videoUrl = uploadedUrl;
        } else {
          photoUrl = uploadedUrl;
        }
      }
      await repository.submitTaskProof(
        widget.taskId,
        photoUrl: photoUrl,
        videoUrl: videoUrl,
        remark: _remarkController.text.trim(),
      );
      if (!mounted) return;
      setState(() => _submittedSuccessfully = true);
    } catch (error) {
      if (mounted) {
        setState(() => _submitting = false);
        ToastHelper.show(context, mapError(error), isError: true);
      }
      return;
    }
    if (!mounted) return;
    setState(() => _submitting = false);
    await showCompletionSubmittedDialog(context);
    if (!mounted) return;
    Navigator.pop(context, _submittedSuccessfully);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(
        title: AppStrings.taskProof,
        subtitle: AppStrings.activeAssignment,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16.sdpSpace),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PText.heading3(
                    _resolvedTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    fontWeight: FontWeight.w800,
                  ),
                  SizedBox(height: 8.sdpSpace),
                  PText.subTitle(
                    AppStrings.taskProofSubtitle,
                    fontColor: AppColors.textGrey,
                    height: 1.5,
                  ),
                  SizedBox(height: 16.sdpSpace),
                  Row(
                    children: [
                      _uploadZone(
                        icon: AppAssets.uploadCamera,
                        title: AppStrings.uploadPhoto,
                        hint: AppStrings.uploadPhotoHint,
                        onTap: () => _addMedia(isVideo: false),
                      ),
                      SizedBox(width: 16.sdpSpace),
                      _uploadZone(
                        icon: AppAssets.uploadVideo,
                        title: AppStrings.uploadVideo,
                        hint: AppStrings.uploadVideoHint,
                        onTap: () => _addMedia(isVideo: true),
                      ),
                    ],
                  ),
                  if (_picked.isNotEmpty) ...[
                    SizedBox(height: 16.sdpSpace),
                    Row(
                      children: [
                        PText.subTitle(
                          '${_picked.length} ${AppStrings.mediaFilesPicked}',
                          fontWeight: FontWeight.w600,
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => _openPreview(0),
                          child: PText.small(
                            AppStrings.viewPreview,
                            fontColor: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.sdpSpace),
                    Wrap(
                      spacing: 8.sdpSpace,
                      runSpacing: 8.sdpSpace,
                      children: [
                        for (var i = 0; i < _picked.length; i++) _pickedTile(i),
                      ],
                    ),
                  ],
                  SizedBox(height: 20.sdpSpace),
                  PText.label(
                    AppStrings.remarkOptional,
                    fontWeight: FontWeight.w500,
                    fontColor: AppColors.textSoft,
                  ),
                  SizedBox(height: 8.sdpSpace),
                  CommonTextField(
                    controller: _remarkController,
                    label: '',
                    hint: AppStrings.remarkHint,
                    maxLines: 4,
                  ),
                  SizedBox(height: 16.sdpSpace),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                16.sdpSpace,
                8.sdpSpace,
                16.sdpSpace,
                16.sdpSpace,
              ),
              child: PrimaryButton(
                label: AppStrings.submitCompletion,
                loading: _submitting,
                onPressed: _submit,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pickedTile(int index) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        MediaTile(
          media: _picked[index],
          size: 64,
          onTap: () => _openPreview(index),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: () => _removeMedia(index),
            child: Container(
              width: 22.sdpSize,
              height: 22.sdpSize,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _uploadZone({
    required String icon,
    required String title,
    required String hint,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.sdpSpace),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.sdpRadius),
              border: DashedBorder(
                color: AppColors.primary,
                width: 1,
                dashLength: 5,
                dashGap: 4,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(icon, width: 32.sdpIcon, height: 32.sdpIcon),
                SizedBox(height: 8.sdpSpace),
                PText.subTitle(
                  title,
                  fontWeight: FontWeight.w600,
                  fontColor: AppColors.textDark,
                  align: TextAlign.center,
                ),
                SizedBox(height: 4.sdpSpace),
                PText.small(
                  hint,
                  fontColor: AppColors.textGrey,
                  align: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
