import 'package:common_ui/text/common_text.dart';
import 'package:common_util/extension/string_extension.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Widget commonProgressIndicator({String? message}) => Positioned.fill(
      child: AbsorbPointer(
        absorbing: true,
        child: Container(
          color: Colors.transparent,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CupertinoActivityIndicator(color: Colors.blueAccent),
                SizedBox(height: 12),
                if (message.isNotNullOrEmpty) CommonText(message ?? ""),
              ],
            ),
          ),
        ),
      ),
    );

Widget imageLoadingBuilder({
  Color color = Colors.white,
}) =>
    SizedBox(
      child: Center(
        child: CupertinoActivityIndicator(color: color),
      ),
    );
