enum RouterData {
  splash('/', 'splash_screen'), // Root Screen
  mainWeb('/main_web', 'main_web_screen');

  const RouterData(this.path, this.name);

  final String path;
  final String name;
}
