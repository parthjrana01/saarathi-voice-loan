import 'dart:async';

/// Emits the latest value of every stream once all of them have emitted.
Stream<List<Object?>> combineLatest(List<Stream<Object?>> streams) {
  final subs = <StreamSubscription<Object?>>[];
  final values = List<Object?>.filled(streams.length, null);
  final seen = List<bool>.filled(streams.length, false);
  late final StreamController<List<Object?>> controller;
  controller = StreamController<List<Object?>>(
    onListen: () {
      for (var i = 0; i < streams.length; i++) {
        subs.add(
          streams[i].listen((v) {
            values[i] = v;
            seen[i] = true;
            if (seen.every((s) => s)) controller.add(List.of(values));
          }, onError: controller.addError),
        );
      }
    },
    onCancel: () => Future.wait(subs.map((s) => s.cancel())),
  );
  return controller.stream;
}
