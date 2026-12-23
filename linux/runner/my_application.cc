#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include <fcntl.h>
#include <glib-unix.h>
#include <linux/joystick.h>
#include <sys/ioctl.h>
#include <unistd.h>

#include <cerrno>
#include <cstring>

#include "flutter/generated_plugin_registrant.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  FlMethodChannel* window_channel;
  gboolean fullscreen;
  // Controller (js-Schnittstelle des Kernels)
  int pad_fd;
  guint pad_source;
  guint pad_search;
  int pad_buttons;
  int pad_axes[8];
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Merkt sich, ob das Fenster gerade im Vollbild ist (auch über die Tasten des Systems).
static gboolean window_state_cb(GtkWidget* widget, GdkEventWindowState* event,
                                gpointer user_data) {
  MY_APPLICATION(user_data)->fullscreen =
      (event->new_window_state & GDK_WINDOW_STATE_FULLSCREEN) != 0;
  return FALSE;
}

// Fenster der App: Vollbild und Beenden (Kanal „mordakte/fenster“).
static void window_method_cb(FlMethodChannel* channel, FlMethodCall* call,
                             gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  GtkWindow* window = gtk_application_get_active_window(GTK_APPLICATION(self));
  const gchar* method = fl_method_call_get_name(call);
  g_autoptr(FlMethodResponse) response = nullptr;
  if (window != nullptr && strcmp(method, "vollbild") == 0) {
    FlValue* args = fl_method_call_get_args(call);
    gboolean on = fl_value_get_type(args) == FL_VALUE_TYPE_BOOL
                      ? fl_value_get_bool(args)
                      : !self->fullscreen;
    if (on) {
      gtk_window_fullscreen(window);
    } else {
      gtk_window_unfullscreen(window);
    }
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(fl_value_new_bool(on)));
  } else if (strcmp(method, "istVollbild") == 0) {
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(fl_value_new_bool(self->fullscreen)));
  } else if (window != nullptr && strcmp(method, "beenden") == 0) {
    response = FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }
  fl_method_call_respond(call, response, nullptr);
  if (window != nullptr && strcmp(method, "beenden") == 0) {
    gtk_window_close(window);
  }
}

// Controller: Jede Änderung geht als „pad“ an lib/app/steuergeraet.dart.
// Reihenfolge: verbunden, Tasten, linker und rechter Stick (nach unten positiv).
static void send_pad(MyApplication* self, gboolean connected) {
  if (self->window_channel == nullptr) {
    return;
  }
  // Kreuz auf den Achsen 6 und 7, Tasten wie beim Xbox-Pad (so meldet auch Steam jedes Gerät).
  int buttons = (self->pad_axes[7] < -16000 ? 1 : 0) |
                (self->pad_axes[7] > 16000 ? 2 : 0) |
                (self->pad_axes[6] < -16000 ? 4 : 0) |
                (self->pad_axes[6] > 16000 ? 8 : 0);
  static const int order[] = {0, 1, 2, 3, 4, 5, 7, 6};
  for (int i = 0; i < 8; i++) {
    if (self->pad_buttons & (1 << order[i])) {
      buttons |= 1 << (4 + i);
    }
  }
  g_autoptr(FlValue) values = fl_value_new_list();
  fl_value_append_take(values, fl_value_new_int(connected ? 1 : 0));
  fl_value_append_take(values, fl_value_new_int(connected ? buttons : 0));
  static const int sticks[] = {0, 1, 3, 4};
  for (int axis : sticks) {
    fl_value_append_take(values,
                         fl_value_new_int(connected ? self->pad_axes[axis] : 0));
  }
  fl_method_channel_invoke_method(self->window_channel, "pad", values, nullptr,
                                  nullptr, nullptr);
}

static void close_pad(MyApplication* self) {
  if (self->pad_fd >= 0) {
    close(self->pad_fd);
    self->pad_fd = -1;
  }
}

static gboolean pad_read_cb(gint fd, GIOCondition condition,
                            gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  struct js_event event;
  gboolean changed = FALSE;
  ssize_t length;
  while ((length = read(fd, &event, sizeof(event))) == sizeof(event)) {
    int type = event.type & ~JS_EVENT_INIT;
    if (type == JS_EVENT_BUTTON && event.number < 31) {
      if (event.value) {
        self->pad_buttons |= 1 << event.number;
      } else {
        self->pad_buttons &= ~(1 << event.number);
      }
      changed = TRUE;
    } else if (type == JS_EVENT_AXIS && event.number < 8) {
      self->pad_axes[event.number] = event.value;
      changed = TRUE;
    } else {
      continue;
    }
    // Drücken und Loslassen einzeln melden, auch wenn beides in einem Bild ankommt.
    if (type == JS_EVENT_BUTTON || event.number >= 6) {
      send_pad(self, TRUE);
      changed = FALSE;
    }
  }
  gboolean gone = length == 0 || (length < 0 && errno != EAGAIN);
  if (gone) {
    close_pad(self);
    self->pad_source = 0;
    send_pad(self, FALSE);
    return G_SOURCE_REMOVE;
  }
  if (changed) {
    send_pad(self, TRUE);
  }
  return G_SOURCE_CONTINUE;
}

// Sucht ein Gamepad; das virtuelle Xbox-Pad von Steam hat Vorrang.
static gboolean pad_search_cb(gpointer user_data) {
  MyApplication* self = MY_APPLICATION(user_data);
  if (self->pad_fd >= 0) {
    return G_SOURCE_CONTINUE;
  }
  int found = -1;
  for (int i = 0; i < 8; i++) {
    g_autofree gchar* path = g_strdup_printf("/dev/input/js%d", i);
    int fd = open(path, O_RDONLY | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0) {
      continue;
    }
    guint8 axes = 0, buttons = 0;
    char name[128] = "";
    ioctl(fd, JSIOCGAXES, &axes);
    ioctl(fd, JSIOCGBUTTONS, &buttons);
    ioctl(fd, JSIOCGNAME(sizeof(name) - 1), name);
    gboolean gamepad = axes >= 6 && buttons >= 8;
    gboolean preferred = gamepad && strstr(name, "X-Box 360 pad") != nullptr;
    if (gamepad && (found < 0 || preferred)) {
      if (found >= 0) {
        close(found);
      }
      found = fd;
    } else {
      close(fd);
    }
    if (preferred) {
      break;
    }
  }
  if (found >= 0) {
    self->pad_fd = found;
    self->pad_buttons = 0;
    memset(self->pad_axes, 0, sizeof(self->pad_axes));
    self->pad_source = g_unix_fd_add(
        found, static_cast<GIOCondition>(G_IO_IN | G_IO_ERR | G_IO_HUP),
        pad_read_cb, self);
  }
  return G_SOURCE_CONTINUE;
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  // Ein zweiter Start holt das laufende Spiel nach vorn. Zwei Fenster zugleich
  // würden sich gegenseitig den Spielstand überschreiben.
  GtkWindow* running =
      gtk_application_get_active_window(GTK_APPLICATION(application));
  if (running != nullptr) {
    gtk_window_present(running);
    return;
  }
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "Mordakte");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Mordakte");
  }

  gtk_window_set_default_size(window, 1440, 900);
  gtk_window_set_position(window, GTK_WIN_POS_CENTER);
  gtk_widget_set_size_request(GTK_WIDGET(window), 480, 640);
  g_signal_connect(window, "window-state-event", G_CALLBACK(window_state_cb),
                   self);
  g_autofree gchar* exe = g_file_read_link("/proc/self/exe", nullptr);
  if (exe != nullptr) {
    g_autofree gchar* folder = g_path_get_dirname(exe);
    g_autofree gchar* icon =
        g_build_filename(folder, "data", "mordakte.png", nullptr);
    gtk_window_set_icon_from_file(window, icon, nullptr);
  }

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#0D0C11");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  self->window_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "mordakte/fenster", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(self->window_channel,
                                            window_method_cb, self, nullptr);

  pad_search_cb(self);
  self->pad_search = g_timeout_add_seconds(2, pad_search_cb, self);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    // Ohne brauchbaren D-Bus lieber ohne die Sperre spielen als gar nicht.
    g_warning("Failed to register: %s", error->message);
    g_clear_error(&error);
    g_application_set_flags(application, G_APPLICATION_NON_UNIQUE);
    if (!g_application_register(application, nullptr, &error)) {
      g_warning("Failed to register: %s", error->message);
      *exit_status = 1;
      return TRUE;
    }
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  // MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_handle_id(&self->pad_search, g_source_remove);
  g_clear_handle_id(&self->pad_source, g_source_remove);
  close_pad(self);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  g_clear_object(&self->window_channel);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) { self->pad_fd = -1; }

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID,
                                     nullptr));
}
