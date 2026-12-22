#include "flutter_window.h"

#include <flutter/standard_method_codec.h>

#include <algorithm>
#include <iterator>
#include <optional>

#include "flutter/generated_plugin_registrant.h"

namespace {
constexpr UINT_PTR kGamepadTimer = 1;
// Etwa 60-mal je Sekunde; ohne Controller sucht der Zeitgeber alle zwei Sekunden.
constexpr UINT kGamepadInterval = 16;
constexpr int kGamepadSearch = 120;
}  // namespace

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

  HMODULE xinput = LoadLibraryW(L"xinput1_4.dll");
  if (!xinput) {
    xinput = LoadLibraryW(L"xinput9_1_0.dll");
  }
  if (xinput) {
    xinput_get_state_ = reinterpret_cast<XInputGetStateFn>(
        GetProcAddress(xinput, "XInputGetState"));
    pad_wait_ = kGamepadSearch;
    SetTimer(GetHandle(), kGamepadTimer, kGamepadInterval, nullptr);
  }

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

void FlutterWindow::PollGamepad() {
  if (!xinput_get_state_ || !window_channel_) {
    return;
  }
  XINPUT_STATE state = {};
  if (pad_index_ < 0) {
    if (++pad_wait_ < kGamepadSearch) {
      return;
    }
    pad_wait_ = 0;
    for (DWORD i = 0; i < XUSER_MAX_COUNT; i++) {
      if (xinput_get_state_(i, &state) == ERROR_SUCCESS) {
        pad_index_ = static_cast<int>(i);
        break;
      }
    }
    if (pad_index_ < 0) {
      return;
    }
  } else if (xinput_get_state_(pad_index_, &state) != ERROR_SUCCESS) {
    pad_index_ = -1;
    pad_packet_ = 0;
    SendGamepad(false, XINPUT_GAMEPAD{});
    return;
  } else if (state.dwPacketNumber == pad_packet_) {
    return;
  }
  pad_packet_ = state.dwPacketNumber;
  SendGamepad(true, state.Gamepad);
}

// Reihenfolge wie in lib/app/steuergeraet.dart: verbunden, Tasten, linker und
// rechter Stick (nach unten positiv).
void FlutterWindow::SendGamepad(bool connected, const XINPUT_GAMEPAD& pad) {
  static constexpr WORD kButtons[] = {
      XINPUT_GAMEPAD_DPAD_UP,       XINPUT_GAMEPAD_DPAD_DOWN,
      XINPUT_GAMEPAD_DPAD_LEFT,     XINPUT_GAMEPAD_DPAD_RIGHT,
      XINPUT_GAMEPAD_A,             XINPUT_GAMEPAD_B,
      XINPUT_GAMEPAD_X,             XINPUT_GAMEPAD_Y,
      XINPUT_GAMEPAD_LEFT_SHOULDER, XINPUT_GAMEPAD_RIGHT_SHOULDER,
      XINPUT_GAMEPAD_START,         XINPUT_GAMEPAD_BACK};
  int buttons = 0;
  for (int i = 0; i < static_cast<int>(std::size(kButtons)); i++) {
    if (pad.wButtons & kButtons[i]) {
      buttons |= 1 << i;
    }
  }
  flutter::EncodableList values = {
      flutter::EncodableValue(connected ? 1 : 0),
      flutter::EncodableValue(buttons),
      flutter::EncodableValue(static_cast<int>(pad.sThumbLX)),
      flutter::EncodableValue(-static_cast<int>(pad.sThumbLY)),
      flutter::EncodableValue(static_cast<int>(pad.sThumbRX)),
      flutter::EncodableValue(-static_cast<int>(pad.sThumbRY))};
  window_channel_->InvokeMethod(
      "pad", std::make_unique<flutter::EncodableValue>(std::move(values)));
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
  if (GetHandle()) {
    KillTimer(GetHandle(), kGamepadTimer);
  }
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
    case WM_TIMER:
      if (wparam == kGamepadTimer) {
        PollGamepad();
        return 0;
      }
      break;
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
