use v6.d;

use NativeCall;

use Gnome::Gtk4::Builder:api<2>;
use Gnome::Gtk4::Window:api<2>;

use Gnome::GObject::T-signal:api<2>;
use Gnome::GObject::T-type:api<2>;

use Gnome::N::NativeLib:api<2>;
use Gnome::N::N-Object:api<2>;
use Gnome::N::TopLevelClassSupport:api<2>;
use Gnome::N::GlibToRakuTypes:api<2>;
use Gnome::N::X:api<2>;

use YAMLish;

#-------------------------------------------------------------------------------
unit class Gnome::T4;
also is Gnome::N::TopLevelClassSupport;

my Gnome::T4 $instance;

has Hash $.test-data = %();
has Hash $.object-data = %();
has Str $.protocol-file;
has Gnome::Gtk4::Builder $.builder;

has Gnome::GObject::T-signal $!signal;

#-------------------------------------------------------------------------------
END {
  if ? $instance {
    # only after the users gui is created and displayed we can start the tests
    #$instance.run-test-protocol;

#dd $t.object-data;
    %*ENV<GNOME_GUI_TESTING>:delete;
  }
}

#-------------------------------------------------------------------------------
submethod BUILD ( ) {

  $!signal .= new;
  $!builder .= new-builder;
  self._set-builder($!builder);

  # Turn on gui testing
  %*ENV<GNOME_GUI_TESTING> = 1;

  # Check the options and when found, save any data and remove options
  # from argument list
  my Int $argi = @*ARGS.elems - 1;
  for @*ARGS.reverse -> $a {
    if $a ~~ m/^'--' T '='?/ {
      $!protocol-file = $a;
      $!protocol-file ~~ s/^'--' T '='?//;
      @*ARGS.splice( $argi, 1);
    }

    $argi--;
  }

  # If there is no file, choose the name of the program.
  if ! $!protocol-file {
    $!protocol-file = $*PROGRAM-NAME;
    $!protocol-file ~~ s/\. \w* $/.yaml/;
  }

  elsif $!protocol-file !~~ m/ \. yaml $/ {
    $!protocol-file ~= '.yaml';
  }

  note "Load protocol data from $!protocol-file";
  $!test-data = load-yaml($!protocol-file.IO.slurp);

  #TODO Too early to test, applications gui needs to be build

  my $start-time = now + 1;
  my Promise $p = Promise.at($start-time).then( {
    self.run-test-protocol;
  });
}

#-------------------------------------------------------------------------------
method new ( ) { ... }

#-------------------------------------------------------------------------------
method instance ( --> Gnome::T4 ) {
  $instance //= self.bless;

  $instance
}

#-------------------------------------------------------------------------------
method add-object-info ( Mu $object ) {

  my Str $name = $object.^name;
  $name ~~ s/^ Gnome '::' //;
  $name ~~ s:g/ '::' /-/;
#note "$?LINE $name";
  if $!object-data{$name}:exists {
    $name ~= $!object-data{$name}<counter>++;
  }

  else {
    $!object-data{$name}<counter> = 1;
    $name ~= $!object-data{$name}<counter>++;
  }

note "$?LINE $name";
  $!builder.expose-object( $name, $object);
}

#-------------------------------------------------------------------------------
method add-signal-info ( Mu $current-object, $signal-type, @h, %named-args ) {
  note "$?LINE add-signal-info, $signal-type, ", $current-object.^name;
  note "$?LINE @h.raku()";
  note "$?LINE %named-args.raku()";

  $!test-data.push: %(
    :widget($current-object.^name), :$signal-type,
    :arguments(@h), :options(%named-args)
  );
}

#-------------------------------------------------------------------------------
method run-test-protocol ( ) {
  # Wait for window widget to appear
  while $!object-data<Gtk4Window>:!exists {
    sleep(0.5);
  }

  my $window-name = 'Gtk4Window' ~ ($!object-data<Gtk4Window><counter> - 1).Str;
  my Gnome::Gtk4::Window() $window = $!builder.get-object($window-name);
  while ! $window.is-visible {
    sleep(0.5);
  }

Gnome::N::debug(:on);
  for @($!test-data<test-protocol>) {
note "$?LINE {.gist()}";
    if .<test> eq 'emit-signal' {
      self.emit-signal( .<widget>, .<signal>);
    }
  }
Gnome::N::debug(:off);
}

#-------------------------------------------------------------------------------
method emit-signal ( Str $widget, Str $signal ) {
note "$?LINE $widget, $signal";
  my N-Object $object = $!builder.get-object($widget);
  $!signal.emit-by-name( $object, $signal);
}

#-------------------------------------------------------------------------------
# Initialize the object to process the arguments
Gnome::T4.instance;



=finish

#-------------------------------------------------------------------------------
sub store-signal-info (
  Mu $current-object, Str $signal-type, *@h, *%named-args
) {
  require ::('Gnome::T');
  my $test = ::('Gnome::T').instance;

  $test.add-signal-info( $current-object, $signal-type, @h, %named-args)
    if $test.TEST_PHASE == 1;
}
