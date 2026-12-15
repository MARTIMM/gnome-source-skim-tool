#!/usr/bin/env -S rakudo

use v6.d;

sub MAIN ( Str $gui-test, Str :$T is copy = '', Str :$P is copy = '' ) {
  my Str $includes = '-Ilib -I../gnome-native/lib -I../gnome-gobject/lib';
  my Str $module = 'Gnome::T4';

  $P = 'start-tests' unless ?$P;

  if ! $T {
    $T = $gui-test;
    $T ~~ s/\. \w* $/.yaml/;
  }

  elsif $T !~~ m/ \. yaml $/ {
    $T ~= '.yaml';
  }

note "rakudo $includes -M$module $gui-test --PROTOCOL_FILE=$T";
  shell "rakudo $includes -M$module $gui-test --PROTOCOL_FILE=$T --START_PROTOCOL=$P";
}

