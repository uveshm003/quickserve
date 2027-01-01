import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quick_serve_flutter/screens/home_shell.dart';

import 'quickserve_world.dart';
import 'sweep_support.dart';

/// Choosing a service, at every size and text scale.
void main() {
  setUpAll(prepareQuickServe);

  const blank = Scaffold();
  final menu = push('/menu', {'id': 'home-cleaning', 'name': 'Home cleaning'});

  pages('menu', [
    ('top', blank, menu),
    ('end', blank, toEnd(menu)),
    ('empty', blank, push('/menu', {'id': 'empty', 'name': 'Home cleaning'})),
    ('details', blank, press(['Whole home deep cleaning'], first: menu)),
    ('details end', blank, toEnd(press(['Whole home deep cleaning'], first: menu))),
  ]);
  pages('menu with a cart', [
    ('top', blank, menu),
    ('another category', blank, press(['Add'], first: push('/menu', {'id': 'bathroom-cleaning', 'name': 'Bathroom cleaning'}))),
  ], cart: true);

  pages('long texts', [
    ('home', const HomeShell(), press(const [])),
    ('home end', const HomeShell(), toEnd()),
    ('menu', blank, menu),
    ('details', blank, press(['Details'], first: menu)),
    ('details end', blank, toEnd(press(['Details'], first: menu))),
  ], server: sendLongTexts);
}
