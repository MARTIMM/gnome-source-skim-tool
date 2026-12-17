#!/usr/bin/env -S rakudo

use v6.d;

sub MAIN (
  Str:D $P is copy, Str:D $gui-test, *@gui-program-arguments,
  Str :$T is copy = '', *%gui-program-options
) {
  my Str $includes = '-Ilib -I../gnome-native/lib -I../gnome-gobject/lib';
  my Str $module = 'Gnome::T';

  if ! $T {
    $T = $gui-test;
    $T ~~ s/\. \w* $/.yaml/;
  }

  elsif $T !~~ m/ \. yaml $/ {
    $T ~= '.yaml';
  }

  say '';
  note "rakudo $includes -M$module $gui-test {|@gui-program-arguments} --PROTOCOL_FILE=$T --START_PROTOCOL=$P {|%gui-program-options}";
  say '';

  shell "rakudo $includes -M$module $gui-test {|@gui-program-arguments} --PROTOCOL_FILE=$T --START_PROTOCOL=$P {|%gui-program-options}";
}

