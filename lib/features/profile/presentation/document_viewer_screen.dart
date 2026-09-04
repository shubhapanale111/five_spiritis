import 'dart:io' show Platform;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/p_text.dart';
import '../../../core/utils/sdp.dart';
import '../../../core/widgets/common_app_bar.dart';

class DocumentViewerScreen extends StatelessWidget {
  final String title;
  final String url;
  final bool isPdf;

  const DocumentViewerScreen({
    super.key,
    required this.title,
    required this.url,
    this.isPdf = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffold,
      appBar: CommonAppBar(title: AppStrings.documentViewer),
      body: SafeArea(
        top: false,
        bottom: Platform.isIOS ? false : true,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 16.sdpSpace,
                vertical: 12.sdpSpace,
              ),
              child: PText.title(title, fontWeight: FontWeight.w600),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.all(16.sdpSpace),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.sdpRadius),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.shadow,
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: isPdf
                    ? SingleChildScrollView(
                        padding: EdgeInsets.all(12.sdpSpace),
                        child: Column(
                          children: [
                            SizedBox(height: 12.sdpSpace),
                            Icon(Icons.picture_as_pdf, size: 64.sdpIcon, color: AppColors.error),
                            SizedBox(height: 12.sdpSpace),
                            PText.subTitle('PDF Preview (dummy)', fontWeight: FontWeight.w600, align: TextAlign.center),
                            SizedBox(height: 8.sdpSpace),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.sdpSpace),
                              child: PText.small(url, fontColor: AppColors.textGrey, align: TextAlign.center),
                            ),
                            SizedBox(height: 16.sdpSpace),
                            // Dummy multi-page PDF as scrollable images
                            for (int i = 0; i < 3; i++) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12.sdpRadius),
                                child: CachedNetworkImage(
                                  imageUrl: 'https://picsum.photos/seed/${(title.hashCode + i) % 1000}/600/800',
                                  fit: BoxFit.contain,
                                  placeholder: (_, __) => SizedBox(height: 200.sdpSize, child: const Center(child: CircularProgressIndicator())),
                                  errorWidget: (_, __, ___) => const Icon(Icons.broken_image, color: AppColors.textGrey, size: 48),
                                ),
                              ),
                              if (i < 2) ...[
                                SizedBox(height: 12.sdpSpace),
                                PText.small('Page ${i + 1} of 3', fontColor: AppColors.textGrey),
                                SizedBox(height: 12.sdpSpace),
                              ],
                            ],
                            SizedBox(height: 12.sdpSpace),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        child: InteractiveViewer(
                          child: Center(
                            child: CachedNetworkImage(
                              imageUrl: url,
                              fit: BoxFit.contain,
                              placeholder: (_, __) => const Center(child: CircularProgressIndicator()),
                              errorWidget: (_, __, ___) => const Icon(Icons.broken_image, color: AppColors.textGrey, size: 48),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
