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

Then in that hook, `.expose-object()` from **Gnome::Gtk4::Builder** is used to set an id on the object. The name is created using `.^mro()` with a few of the classes removed and changed into a string with spaces converted into dashes and other characters removed. Furthermore a counter is added to prevent getting the same name. This mostly happens with buttons.

All information about the object can be stored in an array which can be stored in a YAML file. 

The hook in question should only work in testing operation. This is done by testing a boolean value which is set when the testing module **Gnome::T4** is loaded with the `-M` option. This variable is set as an environment variable to make it visible in all classes and roles.

## Testing

The test exists of two phases. In the first phase, the user starts the application and enter the sequence of actions which must be tested later automatically. In this phase, the actions are registered and also stored in the same YAML file mentioned above. In the second phase, the file is provided to run the test automatically.

Why testing if the interface works?
* After making changes, the user can run the procedure again to see if the program still works. That will be much faster without the handy work.
* The tests can be used as an install test.
* Another reason is that some part of the program must be tested after several menu selections, input fields and button clicks. To reach that, it would be nice to automate that first part and stop at the point where the test starts.
* It might also be possible to store data at the moment that the program crashes by CATCHing the thrown error and then the data gathered sofar.

However, if a part of the gui changes, phase one must be recreated.

## Test procedure, commands and modules

* Test code
  * Module class **Gnome::T4**.
    * [x] **Gnome::T4** is a singleton class. It is initialized in this module.
    * [x] Set test variable to True in a `BEGIN {}` block.
    * [x] Store phase of test: one or two.
    * [x] Initialize test protocol Hash.
    * [x] Load the protocol Hash in `BUILD()` of module **Gnome::T4** at phase 2.
    * [x] Save Hash in YAML file at phase one in an `END {}` block.
  * In `register-signal` method.
    * [ ] Set a test environment variable. If True, activate hook.
      * [ ] Devise a key for the object calling for registration of a signal.
      * [ ] Store the handle id with the object key.
      * Phase one
        * [ ] In the subs handling the signal, add code to store all data of the incoming event in the Hash under the created object key.
        * [ ] A keyboard shortcut key can be used to stop the test.
        * [ ] When test is stopped, store gathered data in the YAML file.
      * Phase two
        * [ ] Use the info from the Hash to mimic an event using `emit()`.
        * [ ] Test results somehow.

* Command line
  * [x] Option `-MGnome::T4` to load the module. Defined by the rakudo program, so here there is no work to do.
  * [x] Option `--PHASE1` to select the first phase. Otherwise it is meant to be phase 2.
  * [x] Option `--PROTOCOL=<filename>.YAML` to store and use the test protocol. The protocol file is set to the program name and extension '.yaml' by default.

## Unanswered questions

* How to capture data from input fields.
