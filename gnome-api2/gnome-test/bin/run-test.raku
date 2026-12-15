#!/usr/bin/env -S rakudo

use v6.d;

sub MAIN ( Str $gui-test, Str :$T = '', Str :$P = '' ) {
  my Str $includes = '-Ilib -I../gnome-native/lib -I../gnome-gobject/lib';
  my Str $module = 'Gnome::T4';


  if ?$T {


note "rakudo $includes -M$module $gui-test --T=$T";
    shell "rakudo $includes -M$module $gui-test --T=$T";
  }

  else {
note "rakudo $includes -M$module $gui-test";
    shell "rakudo $includes -M$module $gui-test";
  }
}
