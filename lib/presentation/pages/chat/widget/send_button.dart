import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quick/domain/model/model/product_model.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick/app_constants.dart';
import 'package:quick/application/chat/chat_bloc.dart';
import 'package:quick/domain/model/model/message_model.dart';
import 'package:quick/infrastructure/service/services.dart';

import 'package:quick/presentation/components/components.dart';
import 'package:quick/presentation/style/style.dart';
import 'package:quick/presentation/style/theme/theme.dart';
import 'dart:io' show Platform;

class SendButton extends StatelessWidget {
  final ProductData? product;
  final CustomColorSet colors;
  final VoidCallback sendMessage;
  final VoidCallback sendImage;
  final TextEditingController controller;
  final FocusNode focusNode;
  final MessageModel? replyMessage;
  final VoidCallback removeReplyMessage;
  final VoidCallback removeProduct;

  const SendButton({
    super.key,
    required this.colors,
    required this.sendMessage,
    required this.controller,
    required this.focusNode,
    this.replyMessage,
    required this.removeReplyMessage,
    required this.sendImage,
    this.product,
    required this.removeProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: colors.backgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          6.verticalSpace,
          if (product != null)
            Padding(
              padding: EdgeInsets.only(left: 16.r, top: 8.r, bottom: 8.r),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Icon(
                      Remix.reply_line,
                      color: colors.textBlack,
                    ),
                    8.horizontalSpace,
                    const VerticalDivider(
                      color: CustomStyle.dividerColor,
                      thickness: 2,
                    ),
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width - 120.r,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          children: [
                            CustomNetworkImage(
                              url: product?.img,
                              height: 56,
                              width: 62,
                              fit: BoxFit.cover,
                              radius: AppConstants.radius / 1.2,
                            ),
                            8.horizontalSpace,
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product?.translation?.title ?? "",
                                    style: CustomStyle.interNormal(
                                      size: 12,
                                      letterSpacing: -0.5,
                                      color: colors.textBlack,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    AppHelpers.numberFormat(product?.price),
                                    style: CustomStyle.interSemi(
                                      size: 14,
                                      letterSpacing: -0.5,
                                      color: colors.textBlack,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                    ButtonEffectAnimation(
                        onTap: removeProduct,
                        child: Padding(
                          padding: EdgeInsets.all(8.r),
                          child: Icon(
                            Remix.close_line,
                            color: colors.textBlack,
                            size: 20.r,
                          ),
                        ))
                  ],
                ),
              ),
            ),
          if (replyMessage != null)
            Padding(
              padding: EdgeInsets.only(left: 16.r, top: 8.r, bottom: 8.r),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Icon(
                      Remix.reply_line,
                      color: colors.textBlack,
                    ),
                    8.horizontalSpace,
                    Padding(
                      padding: REdgeInsets.all(4),
                      child: const VerticalDivider(
                        color: CustomStyle.dividerColor,
                        thickness: 2,
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.sizeOf(context).width - 120.r,
                      child: replyMessage?.type == "image"
                          ? Align(
                              alignment: Alignment.centerLeft,
                              child: CustomNetworkImage(
                                  url: replyMessage?.message,
                                  height: 48,
                                  width: 56,
                                  fit: BoxFit.cover,
                                  radius: AppConstants.radius / 1.2),
                            )
                          : Row(
                              children: [
                                Text(
                                  replyMessage?.message ?? "",
                                  style: CustomStyle.interNormal(
                                    size: 12,
                                    letterSpacing: -0.5,
                                    color: colors.textBlack,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                    ),
                    ButtonEffectAnimation(
                        onTap: removeReplyMessage,
                        child: Padding(
                          padding: EdgeInsets.all(8.r),
                          child: Icon(
                            Remix.close_line,
                            color: colors.textBlack,
                            size: 20.r,
                          ),
                        ))
                  ],
                ),
              ),
            ),
          Container(
            height: 54.r,
            margin: EdgeInsets.only(
                left: 16.r,
                right: 16.r,
                bottom: MediaQuery.viewInsetsOf(context).bottom +
                    MediaQuery.paddingOf(context).bottom +
                    (Platform.isAndroid ? 8.r : (-12.r))),
            decoration: BoxDecoration(
              border: Border.all(color: colors.icon),
              borderRadius: BorderRadius.circular(AppConstants.radius.r),
              // color: colors.icon,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                product == null
                    ? IconButton(
                        onPressed: sendImage,
                        icon: Icon(
                          Remix.attachment_2,
                          color: colors.textBlack,
                        ))
                    : 12.horizontalSpace,
                Expanded(
                  child: TextFormField(
                    focusNode: focusNode,
                    // onEditingComplete: sendMessage,
                    controller: controller,
                    cursorWidth: 1.r,
                    cursorColor: colors.textBlack,
                    style: CustomStyle.interNormal(
                      size: 14,
                      letterSpacing: -0.5,
                      color: colors.textBlack,
                    ),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintStyle: CustomStyle.interNormal(
                        size: 12,
                        letterSpacing: -0.5,
                        color: colors.textHint,
                      ),
                      hintText: AppHelpers.getTranslation(TrKeys.typeSomething),
                    ),
                  ),
                ),
                8.horizontalSpace,
                InkWell(
                  onTap: sendMessage,
                  child: Container(
                    width: 42.r,
                    height: 42.r,
                    decoration: BoxDecoration(
                        color: colors.backgroundColor, shape: BoxShape.circle),
                    child: BlocBuilder<ChatBloc, ChatState>(
                      builder: (context, state) {
                        return state.isButtonLoading
                            ? const Loading()
                            : Icon(
                                Remix.send_plane_2_line,
                                size: 18.r,
                                color: colors.textBlack,
                              );
                      },
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
