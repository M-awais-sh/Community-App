import 'Admin.dart';
import 'Community.dart';

class AppSession {
  static Admin? admin;
  static Community? community;

  static void clear() {
    admin = null;
    community = null;
  }
}