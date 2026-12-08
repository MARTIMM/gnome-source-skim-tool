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

All widgets needed to be tested must have an id to look them up and send a signal to evoke an event. A hook should be placed in the `.register-signal()` method because with that method, events are defined, and testing a GUI, it's all about signals and events!

Then in that hook, `.expose-object()` from **Gnome::Gtk4::Builder** is used to set an id on the object. The name is created using `.^mro()` with a few of the classes removed and changed into a string with spaces converted into dashes and other characters removed. Furthermore a counter is added to prevent getting the same name. This mostly happens with buttons.

All information about the object can be stored in an array which can be stored in a YAML file. 

The hook in question should only work in testing operation. This is done by testing a boolean value which is set when the testing module **Gnome::Test** is loaded with the `-M` option. This variable is set as an environment variable to make it visible in all classes and roles.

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
  * Module class **Gnome::T**.
    * [x] **Gnome::T** is a singleton class. It is initialized in this module.
    * [x] Set test variable to True in a `BEGIN {}` block.
    * [x] Store phase of test: one or two.
    * [x] Initialize test protocol Hash.
    * [x] Load the protocol Hash in `BUILD()` of module **Gnome::T** at phase 2.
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
  * [x] Option `-MGnome::T` to load the module. Defined by the rakudo program, so here there is no work to do.
  * [x] Option `--PHASE1` to select the first phase. Otherwise it is meant to be phase 2.
  * [x] Option `--PROTOCOL=<filename>.YAML` to store and use the test protocol. The protocol file is set to the program name and extension '.yaml' by default.

## Unanswered questions

* How to capture data from input fields.
