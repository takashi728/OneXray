#include "my_application.h"

int main(int argc, char** argv) {
  g_autofree gchar* executable = g_path_get_basename(argv[0]);
  const bool portable = g_str_equal(executable, "OneXray-Unlimited");
  if (portable) {
    // Keep the installed client's profiles and preferences out of this build.
    g_autofree gchar* root = g_build_filename(
        g_get_home_dir(), ".local", "share", "OneXray-Unlimited", nullptr);
    g_setenv("XDG_DATA_HOME", root, TRUE);
    g_setenv("XDG_CONFIG_HOME", root, TRUE);
    g_setenv("XDG_CACHE_HOME", root, TRUE);
  }
  g_autoptr(MyApplication) app = my_application_new();
  if (portable) {
    g_application_set_application_id(G_APPLICATION(app), APPLICATION_ID ".unlimited");
    g_set_prgname("OneXray-Unlimited");
  }
  return g_application_run(G_APPLICATION(app), argc, argv);
}
