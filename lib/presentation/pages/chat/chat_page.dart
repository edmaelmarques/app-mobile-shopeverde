// ignore_for_file: avoid_function_literals_in_foreach_calls

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grouped_list/grouped_list.dart';
import 'package:quick/application/chat/chat_bloc.dart';
import 'package:quick/domain/di/dependency_manager.dart';
import 'package:quick/domain/model/model/message_model.dart';
import 'package:quick/domain/model/model/product_model.dart';
import 'package:quick/domain/model/model/user_model.dart';
import 'package:quick/infrastructure/service/services.dart';
import 'package:quick/infrastructure/firebase/firebase_service.dart';
import 'package:quick/infrastructure/local_storage/local_storage.dart';
import 'package:quick/presentation/components/components.dart';
import 'package:quick/presentation/pages/chat/widget/send_button.dart';
import 'package:quick/presentation/style/style.dart';
import 'package:quick/presentation/style/theme/theme.dart';
import 'widget/message_item.dart';

part 'chat_page_mixin.dart';

class ChatPage extends StatefulWidget {
  final UserModel? sender;
  final String? chatId;
  final ProductData? product;

  const ChatPage({super.key, required this.sender, this.chatId, this.product});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> with ChatPageMixin {
  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      key: sendButtonKey,
      appBar: (colors) => _appBar(colors),
      body: (colors) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BlocBuilder<ChatBloc, ChatState>(
            buildWhen: (p, n) {
              return p.chatModel?.docId != n.chatModel?.docId ||
                  p.isMessageLoading != n.isMessageLoading;
            },
            builder: (context, state) {
              if (state.isMessageLoading) {
                return Loading();
              } else if (widget.chatId == null &&
                  state.chatModel?.docId == null) {
                return Center(
                    child: Text(
                  AppHelpers.getTranslation(TrKeys.noMessagesHereYet),
                  style: CustomStyle.interNormal(
                      color: colors.textBlack, size: 15),
                ));
              }
              return StreamBuilder(
                  stream: FirebaseService.store
                      .collection("chat")
                      .doc(widget.chatId ?? state.chatModel?.docId ?? "")
                      .collection("message")
                      .orderBy("time", descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    List<MessageModel> messages = [];
                    for (var element in snapshot.data?.docs ?? []) {
                      messages.add(
                          MessageModel.fromJson(element.data(), element.id));
                    }
                    readMessage(messages,
                        widget.chatId ?? state.chatModel?.docId ?? "");
                    return Expanded(
                      child: GroupedListView<MessageModel, DateTime>(
                        elements: messages,
                        reverse: true,
                        order: GroupedListOrder.DESC,
                        groupBy: (element) => TimeService.dateFormatYMD(
                            element.time ?? DateTime.now()),
                        groupSeparatorBuilder: (DateTime groupByValue) =>
                            Center(
                                child: Container(
                          margin: REdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: colors.socialButtonColor,
                            borderRadius: BorderRadius.circular(50.r),
                          ),
                          padding: REdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          child: Text(
                            TimeService.dateFormatDM(groupByValue),
                            style:
                                CustomStyle.interNormal(color: colors.textHint),
                          ),
                        )),
                        itemBuilder: (context, MessageModel element) {
                          // print(messages.lastOrNull?.doc);
                          return MessageItem(
                            colors: colors,
                            message: element,
                            replyMessage: messages.firstWhere(
                                (e) => e.doc == element.replyDocId,
                                orElse: () => MessageModel(
                                    message: "", senderId: 0, doc: "")),
                            edit: (id) {
                              editMessageId = id;
                              messageController.text = element.message ?? "";
                              focusNode.requestFocus();
                            },
                            reply: (message) {
                              replyMessage = message;
                              focusNode.requestFocus();
                              sendButtonKey.currentState?.setState(() {});
                            },
                            delete: (id) {
                              if (messages.length > 1) {
                                deleteMessage(
                                    id,
                                    messages.firstOrNull?.doc == id
                                        ? messages[messages.length - 2]
                                        : null);
                              } else {
                                deleteMessage(null, null);
                                Navigator.pop(context);
                              }
                            },
                          );
                        },
                        itemComparator: (message, newMessage) =>
                            message.time?.compareTo(
                                newMessage.time ?? DateTime.now()) ??
                            0,
                      ),
                    );
                  });
            },
          )
        ],
      ),
      bottomNavigationBar: (colors) => BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          return state.isMessageLoading
              ? SizedBox.shrink()
              : SendButton(
                  focusNode: focusNode,
                  product: product,
                  colors: colors,
                  replyMessage: replyMessage,
                  sendMessage: () {
                    editMessageId != null
                        ? editMessage()
                        : replyMessage?.doc != null
                            ? reply()
                            : sendMessage(
                                chatId: state.chatModel?.docId,
                                product: product,
                              );
                  },
                  controller: messageController,
                  removeReplyMessage: () {
                    replyMessage = null;
                    focusNode.unfocus();
                    sendButtonKey.currentState?.setState(() {});
                  },
                  sendImage: () {
                    AppHelpers.openDialogImagePicker(
                      context: context,
                      openCamera: () async {
                        String? titleImg = await ImgService.getCamera();
                        if (context.mounted && (titleImg != null)) {
                          event.add(ChatEvent.sendImage(
                              context: context,
                              file: titleImg,
                              chatId: widget.chatId));
                          Navigator.pop(context);
                        }
                      },
                      openGallery: () async {
                        String? titleImg = await ImgService.getGallery();
                        if (context.mounted && (titleImg != null)) {
                          event.add(ChatEvent.sendImage(
                              context: context,
                              file: titleImg,
                              chatId: widget.chatId));
                          Navigator.pop(context);
                        }
                      },
                    );
                  },
                  removeProduct: () {
                    product = null;
                    focusNode.unfocus();
                    sendButtonKey.currentState?.setState(() {});
                  },
                );
        },
      ),
    );
  }

  AppBar _appBar(CustomColorSet colors) {
    return AppBar(
      toolbarHeight: 46.r,
      backgroundColor: colors.backgroundColor,
      automaticallyImplyLeading: false,
      elevation: 0.2,
      shadowColor: colors.textBlack,
      leading: PopButton(color: colors.textBlack),
      title: Row(
        children: [
          CustomNetworkImage(
            url: widget.sender?.img,
            height: 34,
            name: widget.sender?.firstname,
            width: 34,
            radius: 17,
          ),
          8.horizontalSpace,
          Text(
            widget.sender?.firstname ?? AppHelpers.getTranslation(TrKeys.chats),
            style: CustomStyle.interSemi(color: colors.textBlack, size: 16),
          ),
        ],
      ),
    );
  }
}
