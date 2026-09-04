import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../models/task_models.dart';
import '../widgets/task_widgets.dart';

/// Full-screen media preview — light theme, simplified layout.
/// AppBar (back + "Preview") → main preview → attachment queue (no 1/5 counter).
class UploadedFilePreviewScreen extends StatefulWidget {
  final String taskTitle;
  final String taskDate;
  final List<TaskMedia> media;
  final int initialIndex;

  const UploadedFilePreviewScreen({
    super.key,
    required this.taskTitle,
    required this.taskDate,
    required this.media,
    this.initialIndex = 0,
  });

  @override
  State<UploadedFilePreviewScreen> createState() => _UploadedFilePreviewScreenState();
}

class _UploadedFilePreviewScreenState extends State<UploadedFilePreviewScreen> {
  late PageController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= widget.media.length) return;
    _controller.jumpToPage(index);
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: AppBar(
        backgroundColor: AppColors.scaffold,
        elevation: 0,
        leading: IconButton(
          icon: SvgPicture.asset(
            AppAssets.arrowLeft,
            width: 24.sdpIcon,
            height: 24.sdpIcon,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: Column(
          children: [
            PText.title(AppStrings.mediaPreview, fontWeight: FontWeight.w700),
            if (widget.media.isNotEmpty)
              PText.small(
                '${_index + 1} of ${widget.media.length}',
                fontColor: AppColors.textGrey,
              ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              onPageChanged: (i) => setState(() => _index = i),
              itemCount: widget.media.length,
              itemBuilder: (_, i) {
                final m = widget.media[i];
                final isFile = m.url.startsWith('/') || m.url.startsWith('file://');
                return Padding(
                  padding: EdgeInsets.all(16.sdpSpace),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.sdpRadius),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        isFile
                            ? Image.file(File(m.url), fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: AppColors.borderLight, child: const Icon(Icons.broken_image, color: AppColors.textGrey)))
                            : CachedNetworkImage(
                                imageUrl: m.url,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => Container(color: AppColors.borderLight),
                                errorWidget: (_, __, ___) => Container(color: AppColors.borderLight, child: const Icon(Icons.broken_image, color: AppColors.textGrey)),
                              ),
                        if (m.isVideo)
                          Center(
                            child: Container(
                              width: 64.sdpSize,
                              height: 64.sdpSize,
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: SvgPicture.asset(
                                  AppAssets.playCircle,
                                  width: 40.sdpIcon,
                                  height: 40.sdpIcon,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (widget.media.length > 1) ...[
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
              child: Align(
                alignment: Alignment.centerLeft,
                child: PText.label(
                  AppStrings.mediaUpper,
                  fontWeight: FontWeight.w500,
                  fontColor: AppColors.textSoft,
                ),
              ),
            ),
            SizedBox(height: 8.sdpSpace),
            SizedBox(
              height: 64.sdpSize,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
                scrollDirection: Axis.horizontal,
                itemCount: widget.media.length,
                separatorBuilder: (_, __) => SizedBox(width: 8.sdpSpace),
                itemBuilder: (_, i) => MediaTile(
                  media: widget.media[i],
                  size: 56,
                  selected: i == _index,
                  onTap: () => _goTo(i),
                ),
              ),
            ),
            SizedBox(height: 16.sdpSpace),
          ],
        ],
      ),
    );
  }
}
