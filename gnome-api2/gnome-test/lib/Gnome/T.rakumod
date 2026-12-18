use v6.d;

use NativeCall;
use Test;

use Gnome::Gtk4::Builder:api<2>;
use Gnome::Gtk4::Window:api<2>;

use Gnome::GObject::T-signal:api<2>;
use Gnome::GObject::T-type:api<2>;

use Gnome::N::NativeLib:api<2>;
use Gnome::N::N-Object:api<2>;
use Gnome::N::TopLevelClassSupport:api<2>;
use Gnome::N::GlibToRakuTypes:api<2>;
#use Gnome::N::X:api<2>;
#Gnome::N::debug(:on);

use YAMLish;

#-------------------------------------------------------------------------------
unit class Gnome::T;
also is Gnome::N::TopLevelClassSupport;

my Gnome::T $instance;

has Hash $!test-data = %();
has Hash $!object-data = %();
has Gnome::Gtk4::Builder $!builder;

has Gnome::GObject::T-signal $!signal;
has Rat $!step-wait = 0.0;

#-------------------------------------------------------------------------------
submethod BUILD ( ) {

  $!signal .= new;
  $!builder .= new-builder;
  self._set-builder($!builder);

  # Turn on gui testing
  %*ENV<GNOME_GUI_TESTING> = 1;

  # Check the options and when found, save any data and remove options
  # from argument list
  my Str $protocol-file;
  my Str $protocol-key;
  my Int $argi = @*ARGS.elems - 1;
  for @*ARGS.reverse -> $a {
    if $a ~~ m/^ '--' PROTOCOL_FILE '='?/ {
      $protocol-file = $a;
      $protocol-file ~~ s/^'--' PROTOCOL_FILE '='?//;
      @*ARGS.splice( $argi, 1);
    }

    elsif $a ~~ m/^ '--' START_PROTOCOL '='?/ {
      $protocol-key = $a;
      $protocol-key ~~ s/^'--' START_PROTOCOL '='?//;
      @*ARGS.splice( $argi, 1);
    }

    $argi--;
  }

  note "Load protocol data from $protocol-file";
  $!test-data = load-yaml($protocol-file.IO.slurp);

  # Start thread to do testing from there. In the mean time the GUI can be
  # build. User must provide tests to start testing at the proper moment
  my $start-time = now + 1;
  my Promise $p = Promise.at($start-time).then( {
    my $t0 = now;
    self.run-test-protocol($protocol-key);
    note "Finished testing protocol $protocol-key.",
         " Time spent: ", (now - $t0).fmt('%.3f'), " sec.";

    done-testing;
  });
}

#-------------------------------------------------------------------------------
method new ( ) { ... }

#-------------------------------------------------------------------------------
method instance ( --> Gnome::T ) {
  $instance //= self.bless;

  $instance
}

#-------------------------------------------------------------------------------
method add-object-info ( Mu $object ) {

  # Make a name to store the Builder. Gnome::Gtk4::Label -> Gtk4-Label
  my Str $name = $object.^name;
  $name ~~ s/^ Gnome '::' //;
  $name ~~ s:g/ '::' /-/;

  # Check if $name is already there. If not, make a
  # new entry and set counter to 1
  if $!object-data{$name}:!exists {
    $!object-data{$name} = %();
    $!object-data{$name}<counter> = 1;

    $!object-data{$name}<data> = CArray[gint].new(1);
    $object.set-data( $name, $!object-data{$name}<data>);

#note "$?LINE, $name, $!object-data{$name}.gist()";
    $name ~= $!object-data{$name}<counter>++;
    $!builder.expose-object( $name, $object);
    note "Created '{$object.^name}' with test label '$name'";
  }

  else {
    # It is enough to test the definedness of the pointer
    my $data = $object.get-data($name);
#note "$?LINE, $name, ", $data.raku();
    if ! $data {
      $!object-data{$name}<data> = CArray[gint].new(1);
      $object.set-data( $name, $!object-data{$name}<data>);

#note "$?LINE, $name, $!object-data{$name}.raku()";
      $name ~= $!object-data{$name}<counter>++;
      $!builder.expose-object( $name, $object);

      note "Created '{$object.^name}' with test label '$name'";
    }
  }



#`{{
  $name ~= $!object-data{$name}<counter>++;

  # Store name and object in Builder. Get it with '.get-object($name)'.
  $!builder.expose-object( $name, $object);
#sleep(0.5);
  note "Created '{$object.^name}' with test label '$name'";
}}
}

#-------------------------------------------------------------------------------
method show-fields ( Str $protocol-key, %test ) {
  state $protocol-text = '';
#note "$?LINE $protocol-key, ", %test;
  if $protocol-text ne $protocol-key {
    $protocol-text = $protocol-key;
    note "\nProtocol: ", $protocol-text, "\nTests:\n  ",
         'test'.fmt('%-15s'), %test<test>.fmt('%-50s');
  }

  else {
    note "\n  ", 'test'.fmt('%-15s'), %test<test>.fmt('%-50s');
  }

  for %test.kv -> $k, $v {
    next if $k eq 'test';
    note '  ', $k.fmt('%-15s'), $v.fmt('%-50s');
  }
}

#-------------------------------------------------------------------------------
method run-test-protocol ( Str $protocol-key ) {

  for @($!test-data{$protocol-key}) -> $test {
    self.show-fields( $protocol-key, $test);
    with $test {

      when .<test> eq 'emit-signal' {
        self.emit-signal( .<widget>, .<signal>, .<args> // []);
      }

      when .<test> eq 'finish' {
        note '';
        last;
      }

      when .<test> eq 'get-value' {
        self.get-value(
          .<widget>, .<type>, .<method>, .<args> // [], #.<opts> // %(),
          .<result>
        );
      }

      when .<test> eq 'run-test-protocol' {
        if .<protocol> ~~ Array {
          for @(.<protocol>) -> $p {
            self.run-test-protocol($p);
          }
        }

        else {
          self.run-test-protocol(.<protocol>);
        }
      }

      when .<test> eq 'set-value' {
        self.set-value( .<widget>, .<type>, .<method>, .<args> // []);
      }

      when .<test> eq 'step-wait' {
        $!step-wait = (.<wait-time> // 0.0).Rat;
      }

      when .<test> eq 'wait-available' {
        self.wait-available( .<widget>, .<wait-time> // 1.0);
      }

      when .<test> eq 'wait-until' {
        self.wait-until(
          .<widget>, .<type>, .<method>, .<args> // [], .<opts> // %(),
          .<result>, .<wait-time> // 1.0
        );
      }

      when .<test> eq 'wait-while' {
        self.wait-while(
          .<widget>, .<type>, .<method>, .<args> // [], .<opts> // %(),
          .<result>, .<wait-time> // 1.0
        );
      }

      default {
        note "Test option {.<test>} not implemented";
      }
    }

#note "Sleep $!step-wait";
    sleep($!step-wait) if $!step-wait > 0.0;
  }
}

#-------------------------------------------------------------------------------
method emit-signal ( Str $widget, Str $signal, @args ) {
  my N-Object $object = $!builder.get-object($widget);
  $!signal.emit-by-name( $object, $signal, |@args);
}

#-------------------------------------------------------------------------------
method get-value (
  Str $widget, Str $type, Str $method, Array $args, $result #, Hash $opts
) {
  my N-Object $object = $!builder.get-object($widget);
  require ::($type);
  my $o = ::($type).new(:native-object($object));
  my Bool $_fallback-v2-ok = False;

  my $r = $o._fallback-v2( $method, $_fallback-v2-ok, |$args); #, |$opts);
  is $r, $result, "get-value: .$method\() on $widget -> $r";
}

#-------------------------------------------------------------------------------
method set-value (
  Str $widget, Str $type, Str $method, Array $args
) {
  my N-Object $object = $!builder.get-object($widget);
  require ::($type);
  my $o = ::($type).new(:native-object($object));
  my Bool $_fallback-v2-ok = False;

  $o._fallback-v2( $method, $_fallback-v2-ok, |$args);
#  is $r, $result, "get-value: .$method\() on $widget -> $r";
}

#-------------------------------------------------------------------------------
=begin pod
=head2 wait-available

Wait for the availability of an object. The object names are added to a list at the moment they are created. Only the objects inheriting from B<Gnome::GObject::Object> are recognized and made available.

Protocol fields are:

=item test: test name. Must be C<wait-available>.
=item widget: A object name registered via B<Gnome::GObject::Object> when testing.
=item wait-time: a value to wait. Defaul value is 1 second.

=end pod

method wait-available ( Str $widget, Rat() $wait-time is copy ) {
  my N-Object $object;
  while ! ($object = $!builder.get-object($widget)) {
    sleep($wait-time);
  }
}

#-------------------------------------------------------------------------------
method wait-until (
  Str $widget, Str $type,
  Str $method, Array $args, Hash $opts,
  $result, Rat() $wait-time,
) {
  my N-Object $object = $!builder.get-object($widget);
  require ::($type);
  my $o = ::($type).new(:native-object($object));
  my Bool $_fallback-v2-ok = False;

  until ! (my $r = $o._fallback-v2(
    $method, $_fallback-v2-ok, |$args, |$opts
  )) ~~ $result {

#note "$?LINE $method, $_fallback-v2-ok. $r";
    sleep($wait-time);
  }
#note "$?LINE $method, $_fallback-v2-ok. $r";
}

#-------------------------------------------------------------------------------
method wait-while (
  Str $widget, Str $type,
  Str $method, Array $args, Hash $opts,
  $result, Rat() $wait-time,
) {
  my N-Object $object = $!builder.get-object($widget);
  require ::($type);
  my $o = ::($type).new(:native-object($object));
  my Bool $_fallback-v2-ok = False;
  while ! (my $r = $o._fallback-v2(
    $method, $_fallback-v2-ok, |$args, |$opts
  )) ~~ $result {

#note "$?LINE $method, $_fallback-v2-ok. $r";
    sleep($wait-time);
  }
#note "$?LINE $method, $_fallback-v2-ok. $r";
}

#-------------------------------------------------------------------------------
# Initialize the object to process the arguments
Gnome::T.instance;

