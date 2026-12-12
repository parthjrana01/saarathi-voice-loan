import 'dart:async';

/// Like `asyncExpand`, but drops the previous inner stream as soon as the
/// outer stream emits again.
Stream<R> switchMap<T, R>(Stream<T> outer, Stream<R> Function(T value) inner) {
  StreamSubscription<T>? outerSub;
  StreamSubscription<R>? innerSub;
  late final StreamController<R> controller;
  controller = StreamController<R>(
    onListen: () {
      outerSub = outer.listen((v) {
        innerSub?.cancel();
        innerSub = inner(v).listen(controller.add, onError: controller.addError);
      }, onError: controller.addError);
    },
    onCancel: () async {
      await innerSub?.cancel();
      await outerSub?.cancel();
    },
  );
  return controller.stream;
}
