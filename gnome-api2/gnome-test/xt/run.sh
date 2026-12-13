#!/usr/bin/env tcsh
clear
raku -Ilib -I../gnome-native/lib -I../gnome-gobject/lib -MGnome::T $1
#  -PROTOCOL=$2
