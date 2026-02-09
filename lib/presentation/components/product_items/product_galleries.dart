import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick/app_constants.dart';
import 'package:quick/domain/model/models.dart';
import 'package:quick/presentation/style/style.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../media/custom_network_image.dart';

class ProductGalleries extends StatelessWidget {
  final double height;
  final double width;
  final String? img;
  final List<Galleries> galleries;

  const ProductGalleries({
    super.key,
    required this.galleries,
    required this.height,
    required this.width,
    required this.img,
  });

  @override
  Widget build(BuildContext context) {
    if (galleries.length < 2) {
      return CustomNetworkImage(
        url: galleries.isNotEmpty ? galleries.first.path : img,
        preview: galleries.isNotEmpty ? galleries.first.preview : null,
        height: height,
        width: double.infinity,
        topRadius: AppConstants.radius,
      );
    } else {
      return _MultiImages(height, width, galleries);
    }
  }
}

class _MultiImages extends StatefulWidget {
  final double height;
  final double width;
  final List<Galleries> galleries;

  const _MultiImages(this.height, this.width, this.galleries);

  @override
  State<_MultiImages> createState() => _MultiImagesState();
}

class _MultiImagesState extends State<_MultiImages> {
  late PageController pageController;

  @override
  void initState() {
    pageController = PageController();
    super.initState();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      return Stack(
      children: [
        SizedBox(
          height: widget.height.r,
          width: widget.width,
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppConstants.radius.r),
            ),
            child: PageView.builder(
                itemCount: widget.galleries.length,
                scrollDirection: Axis.horizontal,
                controller: pageController,
                itemBuilder: (context, index) {
                  return CustomNetworkImage(
                    url: widget.galleries[index].path,
                    preview: widget.galleries[index].preview,
                    height: widget.height,
                    width: double.infinity,
                    topRadius: AppConstants.radius,
                  );
                }),
          ),
        ),
        Positioned(
          bottom: 4.r,
          left: 0,
          right: 0,
          child: Container(
              height: 4.r,
              width: widget.width.r,
              alignment: Alignment.bottomCenter,
              child: SmoothPageIndicator(
                  controller: pageController,
                  count: widget.galleries.length,
                  effect: ScrollingDotsEffect(
                      dotWidth: 20.r,
                      strokeWidth: 12.r,
                      spacing: 6.r,
                      activeDotScale: 1,
                      radius: 2.r,
                      dotHeight: 3.r,
                      activeDotColor: CustomStyle.black,
                      paintStyle: PaintingStyle.fill),
                  onDotClicked: (index) {})),
        )
      ],
    );
  }
}
