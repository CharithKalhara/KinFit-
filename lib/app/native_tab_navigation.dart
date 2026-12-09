import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const nativeTabChannel = MethodChannel('lk.kinfit/native_tabs');
const nativeIconChannel = MethodChannel('lk.kinfit/native_icons');
final nativeTabRouteObserver = RouteObserver<ModalRoute<dynamic>>();
