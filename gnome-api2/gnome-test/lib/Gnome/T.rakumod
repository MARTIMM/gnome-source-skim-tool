use v6.d;

use NativeCall;

use Gnome::N::X;
use Gnome::N::NativeLib;
use Gnome::N::N-Object;
use Gnome::N::TopLevelClassSupport;
use Gnome::N::GlibToRakuTypes;

use YAMLish;

#-------------------------------------------------------------------------------
unit class Gnome::T;
also is Gnome::N::TopLevelClassSupport;

my Gnome::T $instance;

has Array $.test-data = [];
has Str $.protocol-file;

#-------------------------------------------------------------------------------
# Test variables used by Gnome::T. Here they are defined and 'disabled'.
#my $*TEST_GUI = False;
has $.TEST_PHASE is rw = 1;

#-------------------------------------------------------------------------------
END {
  if ? $instance {
    my Gnome::T $t = $instance;

    dd $t.test-data;

    if $t.TEST_PHASE == 1 {
      note "Saving gathered protocol data in {$t.protocol-file}";
#      $t.protocol-file.IO.spurt(save-yaml($t.test-data));
    }

    %*ENV<GNOME_GUI_TESTING>:delete;
  }
}

#-------------------------------------------------------------------------------
submethod BUILD ( ) {

  # Variables set to False in TopLevelClassSupport
  # Turn on gui testing and set default phase
  %*ENV<GNOME_GUI_TESTING> = 1;
  $!TEST_PHASE = 2;

  # Check the options and when found, save any data and remove options
  # from argument list
  my Int $argi = @*ARGS.elems - 1;
  for @*ARGS.reverse -> $a {
    if $a ~~ m/^'--' PROTOCOL '='?/ {
      $!protocol-file = $a;
      $!protocol-file ~~ s/^'--' PROTOCOL '='?//;
      @*ARGS.splice( $argi, 1);
    }

    elsif $a ~~ m/^'--' PHASE1/ {
      $!TEST_PHASE = 1;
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

#note "$?LINE {$*TEST_GUI}, {$!TEST_PHASE}, {$!protocol-file//'-'}";

  if $!TEST_PHASE == 2 {
    note "Load protocol data from $!protocol-file";
#    $!test-data = load-yaml($!protocol-file.IO.slurp);
#note "$?LINE $!test-data.raku()";
  }
}

#-------------------------------------------------------------------------------
method new ( ) { ... }

#-------------------------------------------------------------------------------
method instance ( --> Gnome::T ) {
  $instance //= self.bless;
  $instance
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
