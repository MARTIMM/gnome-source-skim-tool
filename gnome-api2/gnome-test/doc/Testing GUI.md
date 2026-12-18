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

### Test code

* Module class **Gnome::T4**.
  * [x] **Gnome::T4** is a singleton class. It is initialized in this module.
  * [x] Set environment variable `GNOME_GUI_TESTING`.
  * [x] Add the received raku objest in a Hash after checking if the object is stored before.
  * [x] Load the protocol Hash in `BUILD()` of module **Gnome::T4**.
  * [x] Process the protocol Hash in a thread so it can wait for the gui to complete.

* Module class **Gnome::GObject::Object**.
  * [x] If GNOME_GUI_TESTING is set, send the raku object to `.add-object-info()`.

### Options and arguments
Test command line. Most options are made lengthy on purpose as to not interfere with any user options. These options are also removed before the user can process its own options.

#### Direct call of user program
Usage:
```
rakudo -I<libraries> -MGnome::T4 \
  --PROTOCOL_FILE=<protocol-file> --START_PROTOCOL=<key> \
  <user-program> <options> <arguments>
```
* [x] Option `-MGnome::T4` to load the module. Defined by the rakudo program, so for this, there is no work to do.
* [x] Option `--PROTOCOL=<filename>.YAML` to provide the test protocol.
* [x] Option `--START_PROTOCOL=<key>`. Used to start a test protocol pointed by the key in the protocol file.
Both options are not optional but written this way to be recognizable by **Gnome::T**.

#### Special starter program
A starter program for ease of use. It is called `run-test.raku` and is installed when **Gnome::T** is installed. The options are also made short.

Usage:
```
run-test.raku [-T=<protocol-file>] <key> <user-program> <options> <arguments>
```
* [x] Call the user program with the test module option `-MGnome::T4` set.
* [x] Option `--T=<filename>.YAML` for the test protocol. The protocol file is set to the program name and extension '.yaml' by default. It becomes the `--PROTOCOL=…` option to start testing on the user program.
* [x] The `<key>` argument becomes the `--START_PROTOCOL=<key>` option.

Example
```
run-test.raku test1 xt/button02.raku
```

### Test steps

The test protocol resides in a YAML file of which the top level are keys to one or more test steps. One of these keys is given as an argument to the `run-test.raku` program and defines the start of the test.

Format of test protocol file:
```
protocol-key1:
  - test: step-spec
    arg1: argv1
    …
  - test: step-spec
    arg1: argv1
    …
protocol-key2:
…
```

The steps values are displayed here in a table with its use. It always has `test` as its key.
|Test|Usage|implemented
|-|-|-|
emit-signal | send a signal to a widget to force an event | :sparkles: :satisfied:
finish | Finish testing. Program keeps running | :satisfied: :thinking:
get-value | call a method of a widget to check for its value | :sparkles: :satisfied:
loop-test-protocol | Repeat a test protocol | :pen: :thinking:
pause | Pause testing to let the user do something | :pen:
run-test-protocol | Refer to another key for testing | :sparkles: :satisfied:
set-value | Set a value of a widget | :sparkles: :satisfied:
start-logging | Log results in a file | :pen:
stop-logging | Stop logging | :pen:
step-wait | time to wait between steps. 0.0 is default | :satisfied:
wait-available | Wait for a widget to be created | :satisfied:
wait-until | Wait until a widget enters some state | :satisfied:
wait-while | Wait while a widget is in some state | :satisfied:

where
|symbol|meaning|
|-|-|
:satisfied:|Satisfied with solution
:sparkles:| Very useful
:pen:|Needs to be implemented
:thinking:| Not sure to implement or the implementation needs more

#### emit-signal

Send a signal to a widget. Example usage;
```
  - test:             emit-signal
    widget:           Gtk4-Button2
    signal:           clicked
```
* test: must be `emit-signal`.
* widget: the stored name of the widget to send the signal to.
* signal: the name of the signal to use.
* args: any arguments to send to the callbeck.

#### finish

Finish testing. Close any log windows and files.
```
  - test:             finish
```
* test: must be `finish`.

#### get-value

Get a value from a widget and test it agains a given value. `ok` from **Test** is used for the test.
```
  - test:             get-value
    widget:           Gtk4-Button2
    type:             Gnome::Gtk4::Button
    method:           get-sensitive
    result:           false
```
* test: must be `get-value`.
* widget: the stored name of the widget to get the value from.
* type: The raku type of the widget.
* method: The method to call to get the value.
* args: any arguments to send to the method.
* result: The value to compare the returned value with.

#### loop-test-protocol

#### pause

#### run-test-protocol
Use the given key to select another test protocol.
```
  - test:             run-test-protocol
    protocol:         [ prepare, wait-for-window ]
```
* test: must be `run-test-protocol`.
* protocol: A key pointing to another test protocol. When there are more protocols to run in succession, it can be specified in an array as shown in the example.

#### set-value
Used to set a value in a widget.
```
  - test:             set-value
    widget:           Gtk4-Button2
    type:             Gnome::Gtk4::Button
    method:           set-sensitive
    args:             [ true ]
```
* test: must be `set-value`.
* widget: the stored name of the widget to get the value from.
* type: The raku type of the widget.
* method: The method to call to get the value.
* args: any arguments to send to the method.

#### start-logging

#### stop-logging

#### step-wait
Set wait time between steps. By default, there is no wait time (set to 0.0). Using this can help to follow the changes in the gui.
```
  - test:             step-wait
    wait-time:        0.8
```
* test: must be `step-wait`.
* wait-time: the time to wait between test steps.

#### wait-available
Wait for a widget to be created. On creation time the widget gets its name and stored in such a way that it can be found and acted upon.
```
  - test:             wait-available
    widget:           Gtk4-Window1
    wait-time:        0.5
```
* test: must be `wait-available`.
* widget: the stored name of the widget to get the value from.
* wait-time: Time to wait before testing again.

#### wait-until
Wait until some value is set. The example shows a test to wait until the result of the call to `.is-visible()` becomes True.
```
  - test:             wait-until
    widget:           Gtk4-Window1
    type:             Gnome::Gtk4::Window
    method:           is-visible
    result:           true
    wait-time:        0.5
```
* test: must be `wait-until`.
* widget: the stored name of the widget to get the value from.
* type: The raku type of the widget.
* method: The method to call to get the value.
* args: any arguments to send to the callbeck.
* result: The value to compare the returned value with. Wait until the value is the same as the result.
* wait-time: Time to wait before testing again.

#### wait-while
Wait until some value is changed. The example shows a test to wait while the result of the call to `.is-visible()` is False.
```
  - test:             wait-while
    widget:           Gtk4-Window1
    type:             Gnome::Gtk4::Window
    method:           is-visible
    result:           false
    wait-time:        0.5
```
* test: must be `wait-while`.
* widget: the stored name of the widget to get the value from.
* type: The raku type of the widget.
* method: The method to call to get the value.
* args: any arguments to send to the callbeck.
* result: The value to compare the returned value with. Wait while the value is the same as the result.
* wait-time: Time to wait before testing again.

## TODO

* [ ] How to capture data from input fields or other widgets which only need to display and from which data only is retrieved from getters and set by setters. There might be no event involved. With pausing/resuming, the user is able to set a field himself. A field can also be set from a step.

* [ ] Displaying results could be nicer.
* [ ] Logging.
* [ ] Extend the use of the **Test** module.
* [ ] Loop prevention on `run-test-protocol`.
* [ ] Repetative work possible in a loop.
* [ ] Reading data from a file to set fields.
* [ ] A larger gui program has lots of buttons, menus and other widgets, They are all counted similarly. How to keep track of the proper widget? I can explain the use of `.expose-object()` from **Gnome::Gtk4::Builder**.
* [ ] Some tests have the possibility to process options too. I wonder if that is needed.
* [ ] Set a focus to e.g. a part of a listview or dropdown to get items in view.
* [ ] Sending shortcut keys.