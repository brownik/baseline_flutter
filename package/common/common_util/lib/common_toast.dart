import 'package:fluttertoast/fluttertoast.dart';

class CommonToast {
  CommonToast.makeToast(String message) {
    Fluttertoast.showToast(msg: message);
  }
}
