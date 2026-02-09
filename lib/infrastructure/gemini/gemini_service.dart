import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
// ignore: depend_on_referenced_packages
import 'package:http/http.dart' as http;
import 'package:quick/infrastructure/local_storage/local_storage.dart';

abstract class GeminiService {
  GeminiService._();

  static final gemini = Gemini.instance;

  static const imageDescribePrompt =
      "I want to sell the ones in this picture. You write me a better description";
  static const imageTitlePrompt =
      "I want to sell the ones in this picture. You write me a better short title";
  static const imageCategoryPrompt =
      "I have Transportation, Reality , Animals category. Which category in the picture best fits.Return only that category to me";

  static Future<Either<String, dynamic>> imageToDesc({
    required List<String> images,
    List<String>? networkImages,
  }) async {
    final language = " in ${LocalStorage.getLanguage()?.title} language. ";
    const size = "Do not exceed 300 symbols";
    try {
      final List<Uint8List> list = [];
      for (int i = 0; i < (networkImages?.length ?? 0); i++) {
        final res = await getImageFromNetwork(networkImages![i]);
        list.add(res);
      }

      final res = await gemini.textAndImage(
        text: imageDescribePrompt + language + size,
        images: [...images.map((e) => File(e).readAsBytesSync()), ...list],
      );
      debugPrint(
          'image to desc success ==> ${res?.content?.parts?.last.text ?? ''}');
      return left(res?.content?.parts?.last.text ?? '');
    } catch (e) {
      debugPrint('image to desc error ==> $e');
      return right(e.toString());
    }
  }

  static Future<Uint8List> getImageFromNetwork(String imageUrl) async {
    final http.Response responseData = await http.get(Uri.parse(imageUrl));
    Uint8List imageBytes = responseData.bodyBytes;
    return imageBytes;
  }
}
