# Testing GUI

Purpose is to test the graphical user interface for Gnome Gtk4 applications. In the past, a start is made for the Gtk3 version in the `:api<1>` repository. Here in the `:api<2>` we use the same ideas as done there.

## Events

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
raku -MGnome::T4 gui-program.raku
```
This module is of a Singleton type class so it will always have the same source of data when instantiated. It will receive data from other sources like **Gnome::GObject::Object** when it sees that the **Gnome::T4** is available. It tests for the environment variable `GNOME_GUI_TESTING`. The name `T4` is used to show its use for Gtk version 4.

## Widget ids

All widgets needed to be tested must have an id to look them up for any action on the object. It is intercepted in **Gnome::GObject::Object** at widget creation time. It sends the object to the method `.add-object-info()` in **Gnome::T4** where a name is created and stored. The names are taken from the object name where the first part `Gnome::` is removed and the remaining `::` substituted with '-'. Then a count is attached. So, the first created button is labeled `Gtk4-Button1` and the next `Gtk4-Button2`.

A problem is that every creation of a raku object in the program will trigger the above process even when a previously created native object was provided. This occurs on many points like in event callback methods getting native objects or when child widgets are retrieved from a grid or other container.

To prevent needless extra entries of the same object, it is necessary to check if the object is given to `.add-object-info()` before. The solution to this, is to add data using a key to the native object when added. When this data is checked and is available, it was already seen before, so it is skipped.

The hook in question should only work in testing operation. This is done by testing an environment variable which is set when the testing module **Gnome::T4** is loaded with the `-M` option.

## Testing

Why testing if the interface works?
* After making changes, the user can run the procedure again to see if the program still works. That will be much faster without the handy work.
* The tests can be used as an install test.
* Another reason is that some part of the program must be tested after several menu selections, input fields and button clicks. To reach that specific part, it would be nice to automate the steps and stop at the point where the test starts.
* Or, go on further to the moment that the program crashes, repair it and rerun.

## Test procedure, commands and modules

* Test code
  * Module class **Gnome::T4**.
    * [x] **Gnome::T4** is a singleton class. It is initialized in this module.
    * [x] Set environment variable `GNOME_GUI_TESTING`.
    * [x] Add the received raku objest in a Hash after checking if the object is stored before.
    * [x] Load the protocol Hash in `BUILD()` of module **Gnome::T4**.
    * [x] Process the protocol Hash in a thread so it can wait for the gui to complete.

  * Module class **Gnome::GObject::Object**.
    * [x] if GNOME_GUI_TESTING is set, send the raku object to `.add-object-info()`.

* Command line
  * [x] Option `-MGnome::T4` to load the module. Defined by the rakudo program, so for this, there is no work to do.
  * [x] Option `--PROTOCOL=<filename>.YAML` to store and use the test protocol. The protocol file is set to the program name and extension '.yaml' by default.
  * [x] Option `--START_PROTOCOL=<key>`. Used to start a test protocol pointed by the key in the protocol file.

  * [x] Use a starter program for ease of use

## Unanswered questions

* How to capture data from input fields or other widgets which only need to display and from which data only is retrieved from getters and set by setters. There might be no event involved.
