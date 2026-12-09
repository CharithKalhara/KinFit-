import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const nativeTabChannel = MethodChannel('lk.kinfit/native_tabs');
final nativeTabRouteObserver = RouteObserver<ModalRoute<dynamic>>();
