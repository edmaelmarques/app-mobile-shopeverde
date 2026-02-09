import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quick/domain/model/model/product_model.dart';
import 'package:quick/presentation/components/blur_wrap.dart';
import 'package:quick/presentation/route/app_route.dart';
import 'package:remixicon/remixicon.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick/app_constants.dart';
import 'package:quick/domain/model/model/message_model.dart';
import 'package:quick/infrastructure/service/services.dart';
import 'package:quick/infrastructure/local_storage/local_storage.dart';
import 'package:quick/presentation/components/media/custom_network_image.dart';
import 'package:quick/presentation/pages/chat/widget/image_chat_screen.dart';
import 'package:quick/presentation/style/style.dart';
import 'package:quick/presentation/style/theme/theme.dart';
import 'package:swipe_to/swipe_to.dart';
import 'focused_custom_menu.dart';

class MessageItem extends StatelessWidget {
  final CustomColorSet colors;
  final MessageModel message;
  final MessageModel? replyMessage;
  final ValueChanged<String> edit;
  final ValueChanged<MessageModel> reply;
  final ValueChanged<String> delete;

  const MessageItem({
    super.key,
    required this.colors,
    required this.message,
    required this.edit,
    required this.reply,
    required this.delete,
    required this.replyMessage,
  });

  @override
  Widget build(BuildContext context) {
    bool owner = LocalStorage.getUser().id == message.senderId;
    return FocusedMenuHolder(
      menuBoxDecoration: BoxDecoration(color: colors.newBoxColor),
      borderColor: colors.transparent,
      menuWidth: MediaQuery.sizeOf(context).width / 2,
      menuItems: owner
          ? [
              if (message.type != "image")
                _focusedItem(
                    context: context,
                    title: TrKeys.edit,
                    icon: Remix.edit_box_line,
                    onPressed: () => edit(message.doc ?? "")),
              if (message.type != "image")
                _focusedItem(
                    context: context,
                    title: TrKeys.copy,
                    icon: Remix.file_copy_2_line,
                    onPressed: () {
                      AppHelpers.errorSnackBar(
                          context: context,
                          message: AppHelpers.getTranslation(TrKeys.messageCopied));
                      Clipboard.setData(
                        ClipboardData(
                          text: message.message ?? "",
                        ),
                      );
                    }),
              _focusedItem(
                  context: context,
                  title: TrKeys.reply,
                  icon: Remix.reply_line,
                  onPressed: () => reply(message)),
              _focusedItem(
                context: context,
                title: TrKeys.delete,
                icon: Remix.delete_bin_6_line,
                onPressed: () => delete(message.doc ?? ""),
                color: CustomStyle.red,
              ),
            ]
          : [
              _focusedItem(
                context: context,
                title: TrKeys.reply,
                icon: Remix.reply_line,
                onPressed: () => reply(message),
              ),
              if (message.type != "image")
                _focusedItem(
                    context: context,
                    title: TrKeys.copy,
                    icon: Remix.file_copy_2_line,
                    onPressed: () {
                      AppHelpers.errorSnackBar(
                          context: context,
                          message: AppHelpers.getTranslation(TrKeys.messageCopied));
                      Clipboard.setData(
                        ClipboardData(
                          text: message.message ?? "",
                        ),
                      );
                    }),
            ],
      child: SwipeTo(
        key: UniqueKey(),
        onLeftSwipe: (dr) {
          return reply(message);
        },
        child: Container(
          color: colors.transparent,
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              if (owner) const Spacer(),
              message.type == "image"
                  ? _image(owner, context)
                  : _message(owner, context),
            ],
          ),
        ),
      ),
    );
  }

  FocusedMenuItem _focusedItem({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return FocusedMenuItem(
      backgroundColor: colors.newBoxColor,
      title: Text(
        AppHelpers.getTranslation(title),
        style:
            CustomStyle.interNormal(color: color ?? colors.textBlack, size: 14),
      ),
      trailingIcon: Icon(icon, color: color ?? colors.textBlack),
      onPressed: onPressed,
    );
  }

  Widget _image(bool owner, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ImageChatPage(image: message.message ?? ""),
          ),
        );
      },
      child: Container(
        width: MediaQuery.sizeOf(context).width * 2 / 3,
        height: MediaQuery.sizeOf(context).width * 2 / 3,
        margin: EdgeInsets.only(bottom: 8.r, left: 8.r, right: 8.r),
        padding: EdgeInsets.all(2.r),
        decoration: BoxDecoration(
          color: owner ? colors.primary : colors.newBoxColor,
          borderRadius: BorderRadius.circular(AppConstants.radius.r),
        ),
        child: Stack(
          children: [
            CustomNetworkImage(
              url: message.message,
              height: MediaQuery.sizeOf(context).width * 2 / 3,
              width: MediaQuery.sizeOf(context).width * 2 / 3,
              radius: AppConstants.radius,
            ),
            Positioned(bottom: 8.r, right: 8.r, child: _time(owner))
          ],
        ),
      ),
    );
  }

  Widget _message(bool owner, BuildContext context) {
    return (message.message?.length ?? 0) > 26 || message.product != null
        ? Container(
            width: MediaQuery.sizeOf(context).width * 2 / 3,
            margin: EdgeInsets.only(bottom: 8.r, left: 8.r, right: 8.r),
            padding: EdgeInsets.symmetric(vertical: 8.r, horizontal: 12.r),
            decoration: BoxDecoration(
              color: owner ? colors.primary : colors.newBoxColor,
              borderRadius: BorderRadius.circular(AppConstants.radius.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (replyMessage?.doc != "") _reply(context, owner),
                if (message.product != null) _productItem(context, owner),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        message.message ?? "",
                        style: CustomStyle.interNormal(
                            color: owner ? colors.white : colors.textBlack,
                            size: 12.sp),
                      ),
                    ),
                    _time(owner)
                  ],
                ),
              ],
            ),
          )
        : Container(
            margin: EdgeInsets.only(bottom: 8.r, left: 8.r, right: 8.r),
            padding: EdgeInsets.symmetric(vertical: 8.r, horizontal: 12.r),
            decoration: BoxDecoration(
              color: owner ? colors.primary : colors.newBoxColor,
              borderRadius: BorderRadius.circular(AppConstants.radius.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (replyMessage?.doc != "") _reply(context, owner),
                Row(
                  children: [
                    Text(
                      message.message ?? "",
                      style: CustomStyle.interNormal(
                          color: owner ? colors.white : colors.textBlack,
                          size: 12.sp),
                    ),
                    _time(owner)
                  ],
                ),
              ],
            ),
          );
  }

  _time(owner) {
    return BlurWrap(
      radius: BorderRadius.circular(AppConstants.radius / 1.4),
      blur: message.type == 'image' ? 12 : 0,
      child: Container(
        decoration: BoxDecoration(
            color: message.type == 'image'
                ? CustomStyle.whiteWithOpacity
                : CustomStyle.transparent),
        padding: message.type == 'image'
            ? REdgeInsets.symmetric(horizontal: 4, vertical: 2)
            : EdgeInsets.only(top: 10.r, left: 6.r),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              TimeService.dateFormatHM(message.time),
              style: CustomStyle.interRegular(
                  color: owner ? colors.white : colors.textBlack, size: 10.sp),
            ),
            if (owner)
              Icon(
                message.read ? Remix.check_double_line : Remix.check_line,
                size: 12.r,
                color: colors.white,
              ),
          ],
        ),
      ),
    );
  }

  _reply(BuildContext context, owner) {
    return BlurWrap(
      radius: BorderRadius.circular(AppConstants.radius / 1.6),
      child: Container(
        decoration: const BoxDecoration(color: CustomStyle.whiteWithOpacity),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 4.r,
                decoration: BoxDecoration(
                  color: owner ? CustomStyle.dividerColor : CustomStyle.icon,
                ),
              ),
              Padding(
                padding: REdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: replyMessage?.type == "image"
                    ? CustomNetworkImage(
                        url: replyMessage?.message,
                        height: 56,
                        width: 56,
                        fit: BoxFit.contain,
                        radius: 0)
                    : (replyMessage?.message?.length ?? 0) > 26
                        ? SizedBox(
                            width: MediaQuery.sizeOf(context).width * 2 / 3,
                            child: Text(
                              replyMessage?.message ?? "",
                              style: CustomStyle.interNormal(
                                  color:
                                      owner ? colors.white : colors.textBlack,
                                  size: 12.sp),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          )
                        : Text(
                            replyMessage?.message ?? "",
                            style: CustomStyle.interNormal(
                                color: owner ? colors.white : colors.textBlack,
                                size: 12.sp),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
              )
            ],
          ),
        ),
      ),
    );
  }

  _productItem(BuildContext context, owner) {
    return Padding(
      padding: REdgeInsets.only(bottom: 4),
      child: InkWell(
        radius: AppConstants.radius / 1.4,
        onTap: () {
          ProductRoute.goProductPage(
              context: context,
              product: ProductData.fromJson(message.product!.toJson()));
        },
        child: BlurWrap(
          radius: BorderRadius.circular(AppConstants.radius / 1.4),
          child: Container(
            decoration:
                const BoxDecoration(color: CustomStyle.whiteWithOpacity),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Container(
                    width: 4.r,
                    decoration: BoxDecoration(
                      color:
                          owner ? CustomStyle.dividerColor : CustomStyle.icon,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding:
                          REdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Row(
                        children: [
                          CustomNetworkImage(
                            url: message.product?.img,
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
                                  message.product?.title ?? "",
                                  style: CustomStyle.interNormal(
                                    size: 12,
                                    letterSpacing: -0.5,
                                    color:
                                        owner ? colors.white : colors.textBlack,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  AppHelpers.numberFormat( message.product?.price,
                                    symbol: message.product?.currency,
                                  ),
                                  style: CustomStyle.interSemi(
                                    size: 14,
                                    letterSpacing: -0.5,
                                    color:
                                        owner ? colors.white : colors.textBlack,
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
