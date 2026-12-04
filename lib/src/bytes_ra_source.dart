import 'dart:typed_data';

import '../random_access_source.dart';

class BytesRASource extends RandomAccessSource {
  late final SyncBytesRASource _syncSource;

  Uint8List get bytes => _syncSource._bytes;

  /// Creates a [BytesRASource] from the given [bytes].
  BytesRASource(Uint8List bytes) {
    _syncSource = SyncBytesRASource(bytes);
  }

  @override
  Future<int> length() async => bytes.length;

  @override
  Future<int> readByte() async => _syncSource.readByte();

  @override
  Future<Uint8List> read(int count) async => _syncSource.read(count);

  @override
  Future<int> readInto(List<int> buffer, int offset, int count) async =>
      _syncSource.readInto(buffer, offset, count);

  @override
  Future<int> position() async => _syncSource.position();

  @override
  Future<bool> seekable() async => true;

  @override
  Future<void> seekCore(int position) async =>
      _syncSource._setPosition(position);

  @override
  Future<Uint8List> readToEnd() async => _syncSource.readToEnd();

  @override
  Future<void> close() async {}
}

class SyncBytesRASource {
  final Uint8List _bytes;
  int _position = 0;

  SyncBytesRASource(this._bytes);

  int length() {
    return _bytes.length;
  }

  int readByte() {
    if (_position >= _bytes.length) {
      return -1;
    }
    return _bytes[_position++];
  }

  Uint8List read(int length) {
    if (_position >= _bytes.length) {
      return Uint8List(0);
    }
    final end = (_position + length).clamp(0, _bytes.length);
    final result = Uint8List.sublistView(_bytes, _position, end);
    _position = end;
    return result;
  }

  int readInto(List<int> buffer, int offset, int count) {
    if (_position >= _bytes.length) {
      return 0;
    }
    final end = (_position + count).clamp(0, _bytes.length);
    final bytesToRead = end - _position;
    buffer.setRange(offset, offset + bytesToRead, _bytes, _position);
    _position = end;
    return bytesToRead;
  }

  int position() {
    return _position;
  }

  bool _isSeekPositionOOR(int position) => position < 0 || position > length();

  /// Attempts to seek to [position], returning false if it cannot be reached.
  /// This method never throws.
  bool trySeek(int position) {
    try {
      if (_isSeekPositionOOR(position)) {
        return false;
      }
      _setPosition(position);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Seeks to [position], throwing if it is out of range or the seek fails.
  void mustSeek(int position) {
    if (_isSeekPositionOOR(position)) {
      throw RangeError.value(position, 'position');
    }
    _setPosition(position);
  }

  void _setPosition(int position) {
    _position = position;
  }

  Uint8List readToEnd() {
    final result = Uint8List.sublistView(_bytes, _position);
    _position = _bytes.length;
    return result;
  }
}
