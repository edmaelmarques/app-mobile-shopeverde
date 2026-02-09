import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:quick/domain/di/dependency_manager.dart';
import 'package:quick/domain/interface/chat.dart';
import 'package:quick/domain/model/models.dart';
import 'package:quick/infrastructure/service/services.dart';
import 'package:quick/infrastructure/firebase/firebase_service.dart';
import 'package:quick/infrastructure/local_storage/local_storage.dart';

class ChatRepository implements ChatInterface {
  @override
  void deleteMessage({
    required String chatDocId,
    String? docId,
    MessageModel? lastMessage,
  }) {
    if (docId == null) {
      deleteChat(chatDocId);
      return;
    }
    FirebaseService.store
        .collection("chat")
        .doc(chatDocId)
        .collection("message")
        .doc(docId)
        .delete();
    if (lastMessage != null) {
      FirebaseService.store.collection("chat").doc(chatDocId).update({
        "lastMessage": lastMessage.message,
        "lastMessageId": lastMessage.doc,
        "time": lastMessage.time,
        "read": lastMessage.read,
      });
    }
  }

  @override
  Future<void> deleteChat(String chatDocId) async {
    await FirebaseService.store.collection("chat").doc(chatDocId).delete();
  }

  @override
  void readMessage({required String chatDocId, required String docId}) {
    FirebaseService.store
        .collection("chat")
        .doc(chatDocId)
        .collection("message")
        .doc(docId)
        .update({"read": true});
    FirebaseService.store
        .collection("chat")
        .doc(chatDocId)
        .update({"read": true});
  }

  @override
  void editMessage({
    required String message,
    required String chatDocId,
    required String docId,
    required bool isLast,
  }) {
    FirebaseService.store
        .collection("chat")
        .doc(chatDocId)
        .collection("message")
        .doc(docId)
        .update({"message": message});
    if (isLast) {
      FirebaseService.store.collection("chat").doc(chatDocId).update({
        "lastMessage": message,
      });
    }
  }

  @override
  Future<Either<List<ChatModel>, dynamic>> getChatList(
      {String? lastDocId}) async {
    try {
      List<ChatModel> list = [];
      final QuerySnapshot<Map<String, dynamic>> res;
      if (lastDocId != null) {
        final lastDoc =
            await FirebaseService.store.collection("chat").doc(lastDocId).get();
        res = await FirebaseService.store
            .collection("chat")
            .where("ids", arrayContainsAny: [LocalStorage.getUser().id])
            .orderBy("time", descending: true)
            .startAfterDocument(lastDoc)
            .limit(10)
            .get();
      } else {
        res = await FirebaseService.store
            .collection("chat")
            .where("ids", arrayContainsAny: [LocalStorage.getUser().id])
            .orderBy("time", descending: true)
            .limit(10)
            .get();
      }

      final lst = res.docs
          .map((e) =>
              ChatModel.fromJson(chat: e.data(), doc: e.id).senderId ?? 0)
          .toList();
      final users = await showChatUser(ids: lst);
      users.fold((s) {
        for (var element in res.docs) {
          final chat =
              ChatModel.fromJson(chat: element.data(), doc: element.id);
          final List<UserModel> user =
              s.where((e) => chat.senderId == e.id).toList();
          if (user.isNotEmpty) {
            list.add(ChatModel.fromJson(
                chat: element.data(), doc: element.id, user: user.first));
          } else {
            list.add(ChatModel.fromJson(chat: element.data(), doc: element.id));
          }
        }
      }, (r) {
        for (var element in res.docs) {
          list.add(ChatModel.fromJson(chat: element.data(), doc: element.id));
        }
      });
      return left(list);
    } catch (e) {
      debugPrint("get chat list error ==> $e");
      return right(e.toString());
    }
  }

  @override
  Future<Either<MessageModel, dynamic>> sendMessage(
      {required MessageModel message, required String chatDocId}) async {
    final res = await FirebaseService.store
        .collection("chat")
        .doc(chatDocId)
        .collection("message")
        .add(message.toJson());
    final messageRes = await res.get();
    FirebaseService.store.collection("chat").doc(chatDocId).update({
      "time": Timestamp.now(),
      "lastMessage": message.message,
      "read": false,
      "lastMessageId": messageRes.id
    });
    return left(MessageModel.fromJson(messageRes.data(), messageRes.id));
  }

  @override
  Future<Either<ChatModel, dynamic>> createChat({required int id}) async {
    try {
      final res = await FirebaseService.store
          .collection("chat")
          .add(ChatModel().toJson(senderId: id, message: ''));
      final chatRes = await res.get();
      debugPrint("create chat ==> ${chatRes.id}: ${chatRes.data()}");
      return left(ChatModel.fromJson(
        chat: chatRes.data(),
        doc: chatRes.id,
      ));
    } catch (e) {
      return right(e.toString());
    }
  }

  @override
  void replyMessage(
      {required String chatDocId, required MessageModel message}) {
    FirebaseService.store
        .collection("chat")
        .doc(chatDocId)
        .collection("message")
        .add(message.toJson());
  }

  @override
  Future<Either<ChatModel, dynamic>> getChat({required int sellerId}) async {
    try {
      List<ChatModel> list = [];

      final res = await FirebaseService.store.collection("chat").where("ids",
          arrayContainsAny: [LocalStorage.getUser().id, sellerId]).get();
      for (var element in res.docs) {
        list.add(ChatModel.fromJson(
          chat: element.data(),
          doc: element.id,
        ));
      }
      if (list.isEmpty) {
        return right("");
      }
      for (var element in list) {
        if (element.ownerId == LocalStorage.getUser().id &&
            element.senderId == sellerId) {
          return left(element);
        }
      }

      return right("");
    } catch (e) {
      return right(e.toString());
    }
  }

  @override
  Future<Either<List<UserModel>, dynamic>> showChatUser(
      {required List<int> ids}) async {
    try {
      final data = {
        if (LocalStorage.getSelectedCurrency()?.id != null)
          'currency_id': LocalStorage.getSelectedCurrency()?.id,
        "lang": LocalStorage.getLanguage()?.locale ?? "en",
        for (int i = 0; i < ids.length; i++) "ids[$i]": ids[i]
      };
      final client = dioHttp.client(requireAuth: true);
      final response = await client.get(
        '/api/v1/dashboard/user/chat-users',
        queryParameters: data,
      );
      return left(SearchUserResponse.fromJson(response.data).data ?? []);
    } catch (e, s) {
      debugPrint('==> get user chat details failure: $e,$s');
      return right(AppHelpers.errorHandler(e));
    }
  }
}
