// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cooking Recipes';

  @override
  String get settings => 'Settings';

  @override
  String get account => 'Account';

  @override
  String get profile => 'Personal Information';

  @override
  String get profileSubtitle => 'Edit your profile and survey data';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get vietnamese => 'Vietnamese';

  @override
  String get english => 'English';

  @override
  String get logout => 'Log Out';

  @override
  String get logoutSubtitle => 'Sign out of your account';

  @override
  String get logoutConfirm => 'Are you sure you want to log out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get search => 'Search';

  @override
  String get searchRecipes => 'Search recipes...';

  @override
  String get appInformation => 'App Information';

  @override
  String get addRecipe => 'Add Recipe';

  @override
  String get savedRecipes => 'Saved Recipes';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get aboutUs => 'About Us';

  @override
  String get contactUs => 'Contact Us';

  @override
  String get accountAndSecurity => 'Account & Security';

  @override
  String get login => 'Log In';

  @override
  String get signup => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get home => 'Home';

  @override
  String get pantry => 'Pantry';

  @override
  String get scan => 'Scan Ingredients';

  @override
  String get recipes => 'Recipes';

  @override
  String get favorites => 'Favorites';

  @override
  String get cookingTime => 'Cooking Time';

  @override
  String get servings => 'Servings';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get instructions => 'Instructions';

  @override
  String get nutrition => 'Nutrition';

  @override
  String get calories => 'Calories';

  @override
  String minutes(int count) {
    return '$count mins';
  }

  @override
  String get onboardingTitle1 =>
      'Explore Vietnamese cuisine across all regions';

  @override
  String get onboardingDesc1 =>
      'Find and save delicious recipes just for you. Share your favorite dishes with the CookBook community.';

  @override
  String get onboardingTitle2 => 'Personalized dish recommendations for you';

  @override
  String get onboardingDesc2 =>
      'Switch up your taste every day with recommendations personalized to your preferences and habits.';

  @override
  String get next => 'Continue';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountSubtitle =>
      'Permanently remove your account and data';

  @override
  String get deleteAccountWarning =>
      'This action cannot be undone. All your recipes, pantry items, and profile data will be permanently deleted.';

  @override
  String get deleteAccountPrompt =>
      'Enter your password (or type DELETE for Google accounts) to confirm:';

  @override
  String get deleteAccountSuccess => 'Your account has been deleted.';
}
