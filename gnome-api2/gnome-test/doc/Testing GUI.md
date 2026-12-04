# Testing GUI

Purpose is to test the graphical user interface for Gnome Gtk4 applications. In the past, a start is made for the Gtk3 version in the `:api<1>` repository. Here a new setup for Gtk4 in the `:api<2>` is made from the ground up.

## Events

In the `:api<1>` version, there were already tests made in the raku test files to test events on widgets. We'll start with that. That is, extending the signal processing, because it might be needed for the GUI tests. Quite a few are also useful for the end user, e.g. block a handler temporarely when a list widget is updated with many new items. For each insertion of an item, it can fire the event handler.

The methods needed/available for event processing are;
* **Gnome::GObject::Object** using a role **Gnome::N::GObjectSupport** 
  * [x] `.register-signal()` on all widgets inheriting from **Gnome::GObject::Object**.
* **Gnome::GObject::T-signal**
  * [x] `.emit()`. Emit an event by handler id.
  * [x] `.emit-by-name()`. Emit an event by signal name
  * [x] `.handler-disconnect()`.
  * [ ] `.handler-block()`.
  * [ ] `.handler-unblock()`.
  * [ ] `.handler-is-connected()`.
  * [ ] `.handler-find()`.
  * [ ] `.handler-is-connected()`.
  * [ ] `.has-handler-pending()`.

## A module with test functions

Suppose it is possible to add a module containing modules and functions which can make hooks in the user program to test the user interface. We could do something like;
```
raku -MGnome::Test gui-program.raku
```
This module must have a `BEGIN { }` block to scan through arguments specially for test purposes. After finding an option, it must be removed before it can make problems e.g. in a `MAIN () { }` block where argumenst and options are defined. The options also must not clash with user options, so make them all uppercase and not too short. An example could be `--TEST-PROTOCOL`.

## Widget ids

All widgets needed to be tested must have an id to look them up and send a signal to evoke an event. When using an interface builder like Cambalanche, most ids can be set. When the interface builder is not used, the user must program the id on the widget using `.expose-object()` defined in **Gnome::Gtk4::Builder**.
