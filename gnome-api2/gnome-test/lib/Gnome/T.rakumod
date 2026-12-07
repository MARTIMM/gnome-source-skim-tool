use v6.d;

use NativeCall;

use Gnome::N::X;
use Gnome::N::NativeLib;
use Gnome::N::N-Object;
use Gnome::N::TopLevelClassSupport;
use Gnome::N::GlibToRakuTypes;

#-------------------------------------------------------------------------------
unit class Gnome::T;
also is Gnome::N::TopLevelClassSupport;

has Hash $!test-data = %();

#-------------------------------------------------------------------------------
BEGIN {
  # Variables set to False in TopLevelClassSupport
  $*TEST_GUI = True;
  $*TEST_PHASE = 1;
}

#-------------------------------------------------------------------------------
sub BUILD ( ) {
  my Str $protocol-file;
  ($protocol-file = @*ARGS.grep(/^'--' PROTOCOL '='?/))
                    ~~ s/^'--' PROTOCOL '='?//;
  
  unless ?$protocol-file {
    $protocol-file = $*PROGRAM-NAME;
    $protocol-file ~~ s/\. \w* $/.yaml/;
  }
}

