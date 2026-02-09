import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick/app_constants.dart';
import 'package:quick/application/products/product_bloc.dart';
import 'package:quick/domain/model/model/product_model.dart';
import 'package:quick/infrastructure/local_storage/local_storage.dart';
import 'package:quick/infrastructure/service/services.dart';
import 'package:quick/presentation/components/blur_wrap.dart';
import 'package:quick/presentation/components/button/like_button.dart';
import 'package:quick/presentation/components/product_items/product_info.dart';
import 'package:quick/presentation/route/app_route.dart';
import 'package:quick/presentation/style/style.dart';
import 'package:quick/presentation/style/theme/theme_wrapper.dart';
import 'package:provider/provider.dart';
import 'package:remixicon/remixicon.dart';

import 'product_galleries.dart';

class ProductItem extends StatelessWidget {
  final ProductData product;
  final double height;
  final double width;
  final bool vip;
  final VoidCallback? onLike;

  const ProductItem({
    super.key,
    required this.product,
    this.height = 132,
    this.width = 176,
    this.onLike,
    this.vip = false,
  });

  @override
  Widget build(BuildContext context) {
    return ThemeWrapper(builder: (colors, controller) {
      return InkWell(
        borderRadius: BorderRadius.circular(AppConstants.radius.r),
        onTap: () async {
          await ProductRoute.goProductPage(context: context, product: product);
          if (context.mounted) {
            context.read<ProductBloc>().add(const ProductEvent.updateState());
          }
        },
        child: Stack(
          children: [
            Container(
              width: width,
              decoration: BoxDecoration(
                color: colors.backgroundColor,
                borderRadius: BorderRadius.circular(AppConstants.radius.r),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: width,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppConstants.radius.r),
                        ),
                        color: CustomStyle.shimmerBase),
                    child: Stack(
                      children: [
                        ProductGalleries(
                          galleries: product.galleries ?? [],
                          height: height,
                          width: width,
                          img: product.img,
                        ),
                        SizedBox(
                          height: height.r,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Row(
                                children: [
                                  5.horizontalSpace,
                                  if (vip)
                                    BlurWrap(
                                      radius: BorderRadius.circular(100.r),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 5.r, horizontal: 10.r),
                                        decoration: BoxDecoration(
                                          color: CustomStyle.primary
                                              .withValues(alpha: 0.9),
                                          boxShadow: [
                                            BoxShadow(
                                                color: CustomStyle.primary
                                                    .withValues(alpha: 0.35),
                                                blurRadius: 30.r,
                                                offset: const Offset(0, 10))
                                          ],
                                          borderRadius:
                                              BorderRadius.circular(100.r),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Remix.vip_crown_line,
                                              color: CustomStyle.white,
                                              size: 14.r,
                                            ),
                                            4.horizontalSpace,
                                            Text(
                                              AppHelpers.getTranslation(
                                                  TrKeys.vip),
                                              style: CustomStyle.interSemi(
                                                  color: CustomStyle.white,
                                                  size: 10),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  if (product.condition == 'new' && !vip)
                                    BlurWrap(
                                      radius: BorderRadius.circular(100.r),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            vertical: 5.r, horizontal: 10.r),
                                        decoration: BoxDecoration(
                                          color: colors.backgroundColor
                                              .withValues(alpha: 0.5),
                                          boxShadow: [
                                            BoxShadow(
                                                color: colors.backgroundColor
                                                    .withValues(alpha: 0.35),
                                                blurRadius: 30.r,
                                                offset: const Offset(0, 10))
                                          ],
                                          borderRadius:
                                              BorderRadius.circular(100.r),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Remix.vip_crown_line,
                                              color: colors.textBlack,
                                              size: 14.r,
                                            ),
                                            4.horizontalSpace,
                                            Text(
                                              AppHelpers.getTranslation(
                                                  TrKeys.newKey),
                                              style: CustomStyle.interSemi(
                                                  color: colors.textBlack,
                                                  size: 10),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                  Spacer(),
                                  LikeButton(
                                      colors: colors,
                                      isActive:
                                          LocalStorage.getLikedProductsList()
                                              .contains(product.id),
                                      onTap: () {
                                        LocalStorage.setLikedProductsList(
                                            product.id ?? 0);
                                        context.read<ProductBloc>().add(
                                            const ProductEvent.updateState());
                                        onLike?.call();
                                      })
                                ],
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                  Expanded(
                    child: ProductInfo(
                      width: width,
                      product: product,
                      colors: colors,
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}
