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

our $test-data = %();
our $protocol-file;

#-------------------------------------------------------------------------------
BEGIN {
  # Variables set to False in TopLevelClassSupport
  # Turn on gui testing and set default phase
  $Gnome::N::TopLevelClassSupport:TEST_GUI = True;
  $Gnome::N::TopLevelClassSupport:TEST_PHASE = 2;
}

#-------------------------------------------------------------------------------
END {
  if $Gnome::N::TopLevelClassSupport:TEST_PHASE == 1 {
    note "Saving gathered protocol data in $protocol-file";
    $protocol-file.IO.spurt(save-yaml($test-data));
  }
}

#-------------------------------------------------------------------------------
submethod BUILD ( ) {

  # Check the options and when found, save any data and remove options
  # from argument list
  my Int $argi = @*ARGS.elems - 1;
  for @*ARGS.reverse -> $a {
    if $a ~~ m/^'--' PROTOCOL '='?/ {
      $protocol-file = $a;
      $protocol-file ~~ s/^'--' PROTOCOL '='?//;
      @*ARGS.splice( $argi, 1);
    }

    elsif $a ~~ m/^'--' PHASE1/ {
      $Gnome::N::TopLevelClassSupport:TEST_PHASE = 1;
      @*ARGS.splice( $argi, 1);
    }

    $argi--;
  }

  # If there is no file, choose the name of the program.
  if ! $protocol-file {
    $protocol-file = $*PROGRAM-NAME;
    $protocol-file ~~ s/\. \w* $/.yaml/;
  }

  elsif $protocol-file !~~ m/ \. yaml $/ {
    $protocol-file ~= '.yaml';
  }

#note "$?LINE {$Gnome::N::TopLevelClassSupport:TEST_GUI}, {$Gnome::N::TopLevelClassSupport:TEST_PHASE}, {$protocol-file//'-'}";

  if $Gnome::N::TopLevelClassSupport:TEST_PHASE == 2 {
    note "Load protocol data from $protocol-file";
    $test-data = load-yaml($protocol-file.IO.slurp);
note "$?LINE $test-data.raku()";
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
# Initialize the object to process the arguments
Gnome::T.instance;
