import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:quick/presentation/app_assets.dart';
import 'package:quick/presentation/route/app_route.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // if (LocalStorage.getToken().isEmpty) {
      //   AuthRoute.goLogin(context);
      //   FlutterNativeSplash.remove();
      //   return;
      // }
      AppRoute.goMain(context);
      FlutterNativeSplash.remove();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      Assets.imagesBackground,
      fit: BoxFit.cover,
    );
  }
}
