#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <algorithm>
#include <optional>

#include "flutter/generated_plugin_registrant.h"

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());
  CenterOnMonitor();

  window_channel_ =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          flutter_controller_->engine()->messenger(), "mordakte/fenster",
          &flutter::StandardMethodCodec::GetInstance());
  window_channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<flutter::EncodableValue>& call,
             std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>>
                 result) {
        if (call.method_name() == "vollbild") {
          const auto* on = std::get_if<bool>(call.arguments());
          SetFullscreen(on ? *on : !fullscreen_);
          result->Success(flutter::EncodableValue(fullscreen_));
        } else if (call.method_name() == "istVollbild") {
          result->Success(flutter::EncodableValue(fullscreen_));
        } else if (call.method_name() == "beenden") {
          result->Success();
          PostMessage(GetHandle(), WM_CLOSE, 0, 0);
        } else {
          result->NotImplemented();
        }
      });

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

// Rahmenloses Vollbild auf dem Bildschirm, auf dem das Fenster gerade steht.
// Der alte Platz und Stil kommen beim Verlassen zurück.
void FlutterWindow::SetFullscreen(bool on) {
  HWND window = GetHandle();
  if (!window || on == fullscreen_) {
    return;
  }
  if (on) {
    MONITORINFO monitor = {sizeof(MONITORINFO)};
    windowed_style_ = GetWindowLongPtr(window, GWL_STYLE);
    if (!GetWindowPlacement(window, &windowed_placement_) ||
        !GetMonitorInfo(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST),
                        &monitor)) {
      return;
    }
    // Vor dem ersten Zeigen ist das Fenster noch verborgen; so soll es nicht zurückkommen.
    if (windowed_placement_.showCmd != SW_SHOWMAXIMIZED) {
      windowed_placement_.showCmd = SW_SHOWNORMAL;
    }
    SetWindowLongPtr(window, GWL_STYLE, windowed_style_ & ~WS_OVERLAPPEDWINDOW);
    SetWindowPos(window, HWND_TOP, monitor.rcMonitor.left,
                 monitor.rcMonitor.top,
                 monitor.rcMonitor.right - monitor.rcMonitor.left,
                 monitor.rcMonitor.bottom - monitor.rcMonitor.top,
                 SWP_NOOWNERZORDER | SWP_FRAMECHANGED);
  } else {
    SetWindowLongPtr(window, GWL_STYLE, windowed_style_);
    SetWindowPlacement(window, &windowed_placement_);
    SetWindowPos(window, nullptr, 0, 0, 0, 0,
                 SWP_NOMOVE | SWP_NOSIZE | SWP_NOZORDER | SWP_NOOWNERZORDER |
                     SWP_FRAMECHANGED);
  }
  fullscreen_ = on;
}

// Mittig auf den Bildschirm, höchstens so groß wie der freie Platz.
void FlutterWindow::CenterOnMonitor() {
  HWND window = GetHandle();
  MONITORINFO monitor = {sizeof(MONITORINFO)};
  RECT frame;
  if (!window || !GetWindowRect(window, &frame) ||
      !GetMonitorInfo(MonitorFromWindow(window, MONITOR_DEFAULTTONEAREST),
                      &monitor)) {
    return;
  }
  const RECT& work = monitor.rcWork;
  const LONG width =
      (std::min)(frame.right - frame.left, work.right - work.left);
  const LONG height =
      (std::min)(frame.bottom - frame.top, work.bottom - work.top);
  SetWindowPos(window, nullptr, work.left + (work.right - work.left - width) / 2,
               work.top + (work.bottom - work.top - height) / 2, width, height,
               SWP_NOZORDER | SWP_NOACTIVATE);
}

void FlutterWindow::OnDestroy() {
  window_channel_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_GETMINMAXINFO: {
      // Darunter bricht das Layout; ein Handyformat bleibt möglich.
      auto* info = reinterpret_cast<MINMAXINFO*>(lparam);
      const double scale = FlutterDesktopGetDpiForHWND(hwnd) / 96.0;
      info->ptMinTrackSize.x = static_cast<LONG>(480 * scale);
      info->ptMinTrackSize.y = static_cast<LONG>(640 * scale);
      return 0;
    }
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
