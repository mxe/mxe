/*
 * This file is part of MXE. See LICENSE.md for licensing information.
 */

#include <gtkmm/application.h>
#include <gtkmm/button.h>
#include <gtkmm/window.h>

class TestWindow : public Gtk::Window
{
public:
  TestWindow() : m_button("Hello World")
  {
    m_button.signal_clicked().connect(sigc::mem_fun(*this, &Gtk::Window::close));
    set_child(m_button);
  }

private:
  Gtk::Button m_button;
};

int main(int argc, char *argv[])
{
  auto app = Gtk::Application::create("org.mxe.test");
  return app->make_window_and_run<TestWindow>(argc, argv);
}
