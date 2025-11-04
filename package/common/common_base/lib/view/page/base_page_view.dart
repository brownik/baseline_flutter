import 'package:common_base/view/base_view.dart';
import 'package:flutter/cupertino.dart';

abstract class BasePageView<T> extends BaseView {
  final List<T> itemList;
  final PageController controller;
  final Axis scrollDirection;
  final bool allowImplicitScrolling;
  final bool pageSnapping;
  final ScrollPhysics? physics;
  final Function(int)? onPageChanged;

  const BasePageView({
    super.key,
    required this.itemList,
    required this.controller,
    required this.scrollDirection,
    this.allowImplicitScrolling = true,
    this.pageSnapping = true,
    this.physics,
    this.onPageChanged,
  });
}

abstract class BasePageViewState<T> extends BaseViewState<BasePageView> {
  late final List<T> itemList;

  @override
  void initView() {
    super.initView();
    itemList = widget.itemList as List<T>;
  }

  Widget itemBuilder(BuildContext context, int index);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return PageView.builder(
      controller: widget.controller,
      scrollDirection: widget.scrollDirection,
      itemCount: itemList.length,
      allowImplicitScrolling: widget.allowImplicitScrolling,
      pageSnapping: widget.pageSnapping,
      physics: widget.physics,
      onPageChanged: widget.onPageChanged,
      itemBuilder: (context, index) => itemBuilder(context, index),
    );
  }
}
