import 'package:flutter/material.dart';



class PageTransitions {

  static const Duration forward = Duration(milliseconds: 280);

  static const Duration reverse = Duration(milliseconds: 240);



  static Route<T> smooth<T>(Widget page, RouteSettings settings) {

    return _buildRoute<T>(

      page: page,

      settings: settings,

      builder: _smoothTransition,

    );

  }



  static Route<T> sharedAxis<T>(Widget page, RouteSettings settings) {

    return _buildRoute<T>(

      page: page,

      settings: settings,

      builder: _sharedAxisTransition,

    );

  }



  static Route<T> fade<T>(Widget page, RouteSettings settings) {

    return _buildRoute<T>(

      page: page,

      settings: settings,

      builder: _fadeTransition,

    );

  }



  static Route<T> _buildRoute<T>({

    required Widget page,

    required RouteSettings settings,

    required Widget Function(Animation<double>, Widget) builder,

  }) {

    return PageRouteBuilder<T>(

      settings: settings,

      opaque: true,

      transitionDuration: forward,

      reverseTransitionDuration: reverse,

      pageBuilder: (context, animation, secondaryAnimation) {

        return RepaintBoundary(child: page);

      },

      transitionsBuilder: (context, animation, secondaryAnimation, child) {

        final curved = CurvedAnimation(

          parent: animation,

          curve: Curves.easeOutCubic,

          reverseCurve: Curves.easeInCubic,

        );

        return builder(curved, child);

      },

    );

  }



  static Widget _smoothTransition(Animation<double> curved, Widget child) {

    return FadeTransition(

      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),

      child: SlideTransition(

        position: Tween<Offset>(

          begin: const Offset(0.05, 0.015),

          end: Offset.zero,

        ).animate(curved),

        child: ScaleTransition(

          scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),

          child: child,

        ),

      ),

    );

  }



  static Widget _sharedAxisTransition(Animation<double> curved, Widget child) {

    return FadeTransition(

      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),

      child: SlideTransition(

        position: Tween<Offset>(

          begin: const Offset(0.12, 0),

          end: Offset.zero,

        ).animate(curved),

        child: child,

      ),

    );

  }



  static Widget _fadeTransition(Animation<double> curved, Widget child) {

    return FadeTransition(

      opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),

      child: child,

    );

  }



  static Future<T?> pushNamed<T>(

    BuildContext context,

    String route, {

    Object? arguments,

  }) {

    return Navigator.of(context).pushNamed<T>(route, arguments: arguments);

  }



  static Future<T?> pushReplacementNamed<T, TO>(

    BuildContext context,

    String route, {

    Object? arguments,

    TO? result,

  }) {

    return Navigator.of(context).pushReplacementNamed<T, TO>(

      route,

      arguments: arguments,

      result: result,

    );

  }



  static void pop<T>(BuildContext context, [T? result]) {

    Navigator.of(context).pop(result);

  }

}

