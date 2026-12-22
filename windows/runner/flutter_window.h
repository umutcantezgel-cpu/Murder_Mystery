#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <windows.h>
#include <xinput.h>

#include <memory>

#include "win32_window.h"

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // Fenster der App: Vollbild, Mindestgröße, Beenden (Kanal „mordakte/fenster“).
  void SetFullscreen(bool on);
  void CenterOnMonitor();
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
      window_channel_;
  bool fullscreen_ = false;
  LONG_PTR windowed_style_ = 0;
  WINDOWPLACEMENT windowed_placement_ = {sizeof(WINDOWPLACEMENT)};

  // Controller über XInput: Jede Änderung geht als „pad“ an lib/app/steuergeraet.dart.
  using XInputGetStateFn = DWORD(WINAPI*)(DWORD, XINPUT_STATE*);
  void PollGamepad();
  void SendGamepad(bool connected, const XINPUT_GAMEPAD& pad);
  XInputGetStateFn xinput_get_state_ = nullptr;
  int pad_index_ = -1;
  int pad_wait_ = 0;
  DWORD pad_packet_ = 0;

  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
