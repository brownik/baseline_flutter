import 'package:cupertino_ui/cupertino_ui.dart';

double screenHeight(BuildContext context) => MediaQuery.of(context).size.height;

double screenWidth(BuildContext context) => MediaQuery.of(context).size.width;

double screenPixelRatio(BuildContext context) =>
    MediaQuery.of(context).devicePixelRatio;

double statusBarHeight(BuildContext context) =>
    MediaQuery.of(context).padding.top;
