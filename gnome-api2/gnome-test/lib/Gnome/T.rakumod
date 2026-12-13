use v6.d;

use NativeCall;

use Gnome::Gtk4::Builder:api<2>;

use Gnome::N::X:api<2>;
use Gnome::N::NativeLib:api<2>;
use Gnome::N::N-Object:api<2>;
use Gnome::N::TopLevelClassSupport:api<2>;
use Gnome::N::GlibToRakuTypes:api<2>;

use YAMLish;

#-------------------------------------------------------------------------------
unit class Gnome::T;
also is Gnome::N::TopLevelClassSupport;

my Gnome::T $instance;

has Hash $.test-data = %();
has Hash $.object-data = %();
has Str $.protocol-file;
has Gnome::Gtk4::Builder $.builder;

#-------------------------------------------------------------------------------
END {
  if ? $instance {
    my Gnome::T $t = $instance;

dd $t.object-data;
    %*ENV<GNOME_GUI_TESTING>:delete;
  }
}

#-------------------------------------------------------------------------------
submethod BUILD ( ) {
note "$?LINE ", self.^name;

  if ! $!builder {
    $!builder .= new-builder;
    self._set-builder($!builder);
  }

  # Turn on gui testing
  %*ENV<GNOME_GUI_TESTING> = 1;

  # Check the options and when found, save any data and remove options
  # from argument list
  my Int $argi = @*ARGS.elems - 1;
  for @*ARGS.reverse -> $a {
    if $a ~~ m/^'--' PROTOCOL '='?/ {
      $!protocol-file = $a;
      $!protocol-file ~~ s/^'--' PROTOCOL '='?//;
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
dd $!test-data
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
# Initialize the object to process the arguments
Gnome::T.instance;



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
