import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import '../constants/app_config.dart';

/// نافذة ويندوز تُنشأ أولاً بعنوان مؤقت، ثم يُستبدل بعنوان العيادة حسب نوع البناء.
void scheduleClinicWindowTitle() {
  if (!Platform.isWindows) return;
  _renameWindow();
  Future<void>.delayed(const Duration(milliseconds: 400), _renameWindow);
  Future<void>.delayed(const Duration(milliseconds: 1200), _renameWindow);
}

void _renameWindow() {
  try {
    final user32 = DynamicLibrary.open('user32.dll');
    final findWindow = user32.lookupFunction<
        IntPtr Function(Pointer<Utf16> className, Pointer<Utf16> windowName),
        int Function(Pointer<Utf16> className, Pointer<Utf16> windowName)>(
      'FindWindowW',
    );
    final setWindowText = user32.lookupFunction<
        Int32 Function(IntPtr hwnd, Pointer<Utf16> text),
        int Function(int hwnd, Pointer<Utf16> text)>('SetWindowTextW');

    final current = 'ClinicApp'.toNativeUtf16();
    final hwnd = findWindow(nullptr, current);
    calloc.free(current);
    if (hwnd == 0) return;
    final next = AppConfig.appTitle.toNativeUtf16();
    setWindowText(hwnd, next);
    calloc.free(next);
  } catch (_) {}
}
