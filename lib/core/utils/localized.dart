/// Picks the German or English variant of a text.
///
/// The app supports exactly two languages. Screens receive `isGerman` from
/// the app state and call `tr(isGerman, 'Hallo', 'Hello')`.
String tr(bool isGerman, String german, String english) =>
    isGerman ? german : english;
