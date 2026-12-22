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
      'Find and save delicious recipes just for you. Share your favorite dishes with the CookingRecipes community.';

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

  @override
  String get proPlanTitle => 'Plan & AI Quota';

  @override
  String get proBadge => 'PRO • Unlimited AI';

  @override
  String freeQuotaStatus(int used, int limit) {
    return 'Free • Used $used/$limit AI calls today';
  }

  @override
  String get paywallHeadline => 'Upgrade to Chef Pro';

  @override
  String get paywallSubtitle =>
      'Unlock unlimited daily AI chef assistance for your smart kitchen.';

  @override
  String get paywallQuotaReachedBanner =>
      'You\'ve reached today\'s free AI limit. Upgrade to Pro or come back tomorrow!';

  @override
  String get paywallUpgradeCta => 'Upgrade to Pro Now (Demo)';

  @override
  String get paywallAlreadyPro => 'You are already on Chef Pro';

  @override
  String get paywallUpgradeSuccess =>
      'Congratulations! Your account has been upgraded to Pro.';

  @override
  String get paywallFeatureUnlimitedAi =>
      'Unlimited AI ingredient scan, barcode & recipe suggestions';

  @override
  String get paywallFeatureNutrition =>
      'Full AI nutrition analysis for any custom recipe';

  @override
  String get paywallFeatureMealPlan =>
      'Generate personalized AI meal plans anytime';

  @override
  String get paywallFeaturePriority => 'Priority AI access with zero daily cap';

  @override
  String get paywallTodayUsage => 'Today\'s AI Usage';

  @override
  String get paywallUnlimitedLabel => 'Unlimited';

  @override
  String get paywallLoginRequired => 'Please sign in to upgrade your account.';

  @override
  String get all => 'All';

  @override
  String get back => 'Back';

  @override
  String get nextStepLabel => 'Next';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get reset => 'Reset';

  @override
  String get refresh => 'Refresh';

  @override
  String get apply => 'Apply';

  @override
  String get ok => 'OK';

  @override
  String get orSeparator => '- OR -';

  @override
  String get loading => 'Loading...';

  @override
  String get noData => 'No data available';

  @override
  String get notUpdated => 'Not updated';

  @override
  String get untitledDish => 'Untitled Dish';

  @override
  String get unnamedDish => 'Unnamed Dish';

  @override
  String get tastyDish => 'Delicious Dish';

  @override
  String get tastyDishDesc => 'Delicious and nutritious dish.';

  @override
  String get everydayDelicious => 'Delicious homemade dish';

  @override
  String get defaultRecipeDesc =>
      'A delicious, nutritious, and easy-to-make homemade dish.';

  @override
  String get editAction => 'Edit';

  @override
  String get viewAll => 'View All';

  @override
  String get plusTab => 'Add';

  @override
  String get myRecipesTab => 'My Recipes';

  @override
  String get genericError => 'An error occurred';

  @override
  String get unexpectedError => 'Something went wrong';

  @override
  String get connectionError => 'Connection error';

  @override
  String errorPrefix(String error) {
    return 'Error: $error';
  }

  @override
  String connectionErrorDetail(String error) {
    return 'Connection error: $error';
  }

  @override
  String servingsCount(int count) {
    return '$count servings';
  }

  @override
  String shortMinutes(int count) {
    return '${count}m';
  }

  @override
  String get dishLabelFallback => 'Dish';

  @override
  String get errSessionExpired => 'Your session has expired';

  @override
  String get errNoConnection =>
      'No network connection or server not responding';

  @override
  String get errCache => 'Local storage read error';

  @override
  String get errNetworkCheck => 'No network connection. Please check again.';

  @override
  String get errInvalidCredentials => 'Incorrect email or password.';

  @override
  String get errStorageFailure => 'Storage error.';

  @override
  String get errServerGeneric => 'A server error occurred';

  @override
  String get errTimeout => 'Server connection timed out. Please try again.';

  @override
  String get errCannotConnect =>
      'Cannot connect to server. Please check your internet connection.';

  @override
  String get errRequestCancelled => 'Request was cancelled.';

  @override
  String get errNetworkUnknown => 'Unknown network error';

  @override
  String get errInvalidData => 'Invalid data';

  @override
  String get errInvalidRecipeData => 'Invalid recipe data';

  @override
  String get errAiBusy => 'AI is busy, please try again later';

  @override
  String get errAiOverloaded => 'Connection failed or AI is overloaded';

  @override
  String errUpload(String error) {
    return 'Upload failed: $error';
  }

  @override
  String errUploadMulti(String error) {
    return 'Multi-image upload failed: $error';
  }

  @override
  String errNetworkWithDetail(String error) {
    return 'Network error: $error';
  }

  @override
  String errServerOffline(String error) {
    return 'Network error or server offline: $error';
  }

  @override
  String errCannotConnectServer(String error) {
    return 'Cannot connect to server: $error';
  }

  @override
  String get errGoogleSignInCancelled => 'Sign-in cancelled';

  @override
  String get errGoogleIdToken => 'Could not retrieve Google ID Token';

  @override
  String get errDeleteSuccess => 'Deleted successfully';

  @override
  String get welcomeBack => 'Welcome Back!';

  @override
  String get loginSubtitle =>
      'Sign in to discover thousands of delicious recipes';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get noAccountQuestion => 'Don\'t have an account? ';

  @override
  String get registerNow => 'Sign Up Now';

  @override
  String get fillEmailPasswordError => 'Please enter both email and password';

  @override
  String get invalidEmailFormat => 'Invalid email format';

  @override
  String get invalidLoginData => 'Invalid login response. Please try again.';

  @override
  String get loginFailed => 'Sign in failed. Please try again.';

  @override
  String get createNewAccount => 'Create New Account';

  @override
  String get signupSubtitle =>
      'Join us to discover and save delicious recipes!';

  @override
  String get fullNameLabel => 'Full Name';

  @override
  String get fullNameRequired => 'Please enter your full name';

  @override
  String get fullNameHint => 'John Doe';

  @override
  String get emailRequired => 'Please enter your email';

  @override
  String get invalidEmail => 'Invalid email address';

  @override
  String get phoneLabel => 'Phone Number';

  @override
  String get phoneRequired => 'Please enter your phone number';

  @override
  String get phoneInvalid => 'Invalid phone number';

  @override
  String get passwordMin6Error => 'Password must be at least 6 characters';

  @override
  String get passwordMin6Hint => 'At least 6 characters';

  @override
  String get confirmPasswordLabel => 'Confirm Password';

  @override
  String get passwordMismatchError => 'Passwords do not match';

  @override
  String get reenterPasswordHint => 'Re-enter your password';

  @override
  String get registerAccountBtn => 'Create Account';

  @override
  String get alreadyHaveAccountQuestion => 'Already have an account? ';

  @override
  String get loginNow => 'Sign In Now';

  @override
  String get otpSentEmail => 'OTP code sent! Please check your email.';

  @override
  String get emailExistsOrError =>
      'This email already exists or a system error occurred.';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordSubtitle =>
      'We\'ll send an email with a verification code to reset your password.';

  @override
  String get emailAddressLabel => 'Email address...';

  @override
  String get enterEmailHint => 'Enter your email...';

  @override
  String get sendCodeBtn => 'Send Code';

  @override
  String get sendOtpFailed =>
      'Failed to send code. Email not found or server error.';

  @override
  String get otpVerifyTitle => 'Verify OTP';

  @override
  String get registerTitle => 'Sign Up';

  @override
  String get otpSentTo => 'Verification code sent to:';

  @override
  String get otpRequired6Digits => 'Please enter all 6 OTP digits';

  @override
  String get registerSuccessLogin => 'Registration successful! Please sign in.';

  @override
  String get otpInvalidOrServerError => 'Invalid OTP code or server error!';

  @override
  String get resendOtpSending => 'Resending verification code...';

  @override
  String get resendOtpSuccess => 'New code sent to your email!';

  @override
  String get resendOtpFailed => 'Resend failed. Please try again later.';

  @override
  String get verifyAndRegisterBtn => 'Verify & Register';

  @override
  String get noCodeReceived => 'Didn\'t receive the code? ';

  @override
  String get resendNow => 'Resend Now';

  @override
  String resendAfter(String timer) {
    return 'Resend in $timer';
  }

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get resetPasswordSubtitle => 'Set a new password for your account:';

  @override
  String get newPasswordLabel => 'New Password';

  @override
  String get confirmAndLoginBtn => 'Confirm & Sign In';

  @override
  String get fillAllFieldsError => 'Please fill in all fields';

  @override
  String get confirmPasswordMismatchError =>
      'Confirmation password does not match';

  @override
  String get resetPasswordSuccess =>
      'Password changed successfully! Redirecting to home...';

  @override
  String get resetPasswordError => 'System error or OTP expired.';

  @override
  String get personalProfileTitle => 'Personal Profile';

  @override
  String get bodyStatsSection => 'Body Metrics & Fitness';

  @override
  String get contactInfoSection => 'Contact Information';

  @override
  String get aiNutritionNotesSection => 'Nutrition & AI Notes';

  @override
  String get savingLabel => 'Saving...';

  @override
  String get saveProfileChanges => 'Save Profile Changes';

  @override
  String get chooseFromGallery => 'Choose from Gallery';

  @override
  String get takePhotoCamera => 'Take Photo with Camera';

  @override
  String get avatarUpdateSuccess => 'Avatar updated successfully!';

  @override
  String get avatarUpdateError => 'Failed to update profile picture.';

  @override
  String get avatarUploadError => 'Failed to upload image to server.';

  @override
  String get profileUpdateSuccess => 'Profile updated successfully!';

  @override
  String get profileUpdateError => 'Failed to update profile on server.';

  @override
  String ageYears(String age) {
    return '$age yrs';
  }

  @override
  String get heightLabel => 'Height';

  @override
  String get weightLabel => 'Weight';

  @override
  String get bmiLabel => 'BMI Index';

  @override
  String get bmiInsufficientData => 'Insufficient data';

  @override
  String get bmiUnderweight => 'Underweight';

  @override
  String get bmiNormal => 'Normal';

  @override
  String get bmiBalanced => 'Balanced';

  @override
  String get bmiOverweight => 'Overweight';

  @override
  String get bmiObese1 => 'Obese Class I';

  @override
  String get bmiObese2 => 'Obese Class II';

  @override
  String get bmiNeedWeightLoss => 'Need weight loss';

  @override
  String get healthFitnessGoalLabel => 'Health & Fitness Goal';

  @override
  String get loginEmailLabel => 'Login Email';

  @override
  String get healthConditionLabel => 'Health Conditions';

  @override
  String get allergiesAvoidLabel => 'Allergies / Restrictions';

  @override
  String get aiPersonalizedAdviceLabel => 'Personalized AI Advice';

  @override
  String get deleteAccountConfirmRequired => 'Please enter confirmation';

  @override
  String get deleteAccountFailed => 'Unable to delete account';

  @override
  String get surveyEnterKitchen => 'Enter Kitchen';

  @override
  String get surveyWelcomeTitle => 'Welcome to CookingRecipes!';

  @override
  String get surveyWelcomeSubtitle =>
      'Before getting started, let\'s personalize your culinary experience.';

  @override
  String get surveyGenderQuestion => 'What is your gender?';

  @override
  String get surveyGenderSubtitle =>
      'This helps us calculate your daily nutrition needs.';

  @override
  String get genderLabel => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get chooseAnOption => 'Choose an option';

  @override
  String get surveyAgeQuestion => 'How old are you?';

  @override
  String get surveyAgeSubtitle =>
      'Age helps tailor your personalized meal plan.';

  @override
  String get ageLabel => 'Age';

  @override
  String get ageHint => 'e.g. 25';

  @override
  String get ageRequired => 'Please enter your age';

  @override
  String get surveyBodyStatsTitle => 'Body Measurements';

  @override
  String get surveyBodyStatsSubtitle =>
      'Set your height and weight to calculate BMI.';

  @override
  String get estimatedBmi => 'Estimated BMI';

  @override
  String get surveyTargetWeightTitle => 'Target Weight?';

  @override
  String get surveyTargetWeightSubtitle =>
      'This helps us recommend the right meal portions.';

  @override
  String get surveyHealthHabitsTitle => 'Health & Habits';

  @override
  String get surveyHealthHabitsSubtitle =>
      'Select all that apply to you (optional).';

  @override
  String get allergiesHabitsGroup => 'Allergies / Exclusions';

  @override
  String get habitsLabel => 'Eating Habits';

  @override
  String get favoriteCuisinesLabel => 'Favorite Cuisines & Regions';

  @override
  String get dietLabel => 'Diet Preference';

  @override
  String get dietQuestion => 'Which diet do you follow?';

  @override
  String get vegetarianDetailsLabel => 'Vegetarian Details (Important)';

  @override
  String get vegetarianDetailsHint => 'e.g. No garlic or onion...';

  @override
  String get otherRestrictionsLabel =>
      'Other allergies / ingredients to avoid (optional)';

  @override
  String get otherRestrictionsHint =>
      'e.g. Shrimp paste, fish sauce, cilantro, chili, offal...';

  @override
  String get surveyCuisineAndDietTitle => 'Habits & Taste';

  @override
  String get surveyCuisineAndDietSubtitle =>
      'Helps AI prioritize dishes matching your regional taste and diet.';

  @override
  String get surveyGoalQuestion => 'What is your nutrition goal?';

  @override
  String get surveyGoalSubtitle => 'Tell us your primary wellness objective.';

  @override
  String get noGoalData => 'No goal options available';

  @override
  String get goalLabel => 'Goal';

  @override
  String get chooseMainGoal => 'Choose your main goal';

  @override
  String get surveyAnalyzingAi => 'AI is calculating your meal plan...';

  @override
  String get noAnalysisData => 'No analysis data available';

  @override
  String get aiNutritionAnalysisTitle => 'AI Nutrition Analysis';

  @override
  String get analysisSubtitle => 'Personalized analysis based on your profile.';

  @override
  String get waterLabel => 'Water';

  @override
  String get perDaySuffix => '/day';

  @override
  String get kcalPerDay => 'kcal/day';

  @override
  String get macrosRatioTitle => 'Macro Breakdown';

  @override
  String get sampleMacrosNote =>
      '(Sample macro ratios while AI details are pending)';

  @override
  String get expertAdviceTitle => 'Expert Advice';

  @override
  String get shouldDoLabel => 'Recommended:';

  @override
  String get shouldAvoidLabel => 'Avoid:';

  @override
  String get surveyDoneTitle => 'All Set!';

  @override
  String get surveyDoneSubtitle =>
      'Your profile is saved. Let\'s start cooking!';

  @override
  String foundRecipesForYou(int count) {
    return 'Found $count recipes matched for you!';
  }

  @override
  String get pleaseFillAllRequired => 'Please fill in all required fields';

  @override
  String get serverConnectionRetry =>
      'Server connection error. Please try again!';

  @override
  String get personalizedMenuBanner => 'Personalized menu for you';

  @override
  String get helloGreeting => 'Hello,';

  @override
  String get aiMenuTodayTitle => 'Today\'s AI Menu';

  @override
  String get suggestionTag => 'Suggested';

  @override
  String suggestionForMeal(String meal) {
    return 'Suggested for $meal';
  }

  @override
  String get homeSearchHint =>
      'Search dishes (Vietnamese, Korean, Italian...)...';

  @override
  String get shoppingBagMenu => 'Shopping List';

  @override
  String get dishNotFoundTitle => 'No dishes found';

  @override
  String dishNotFoundDesc(String query) {
    return 'No recipes matched \"$query\". Try searching for something else!';
  }

  @override
  String get clearSearch => 'Clear Search';

  @override
  String get noRecipesYetTitle => 'No recipes yet';

  @override
  String get noFilteredRecipesDesc => 'No recipes match the selected filters.';

  @override
  String get noSharedRecipesDesc =>
      'No community recipes have been shared yet.';

  @override
  String get resetFilterBtn => 'Reset Filters';

  @override
  String get reloadListBtn => 'Reload List';

  @override
  String get communitySharedTitle => 'Community Recipes';

  @override
  String get savedToast => 'Saved!';

  @override
  String get unsavedToast => 'Removed from saved';

  @override
  String get searchFilterTitle => 'Search Filters';

  @override
  String get difficultyLabel => 'Difficulty';

  @override
  String get mealTimeLabel => 'Meal Time';

  @override
  String get dietFilterLabel => 'Dietary Preference';

  @override
  String get cuisineRegionLabel => 'Cuisine / Region';

  @override
  String get cookingMethodLabel => 'Cooking Method';

  @override
  String get updatingText => 'Updating...';

  @override
  String viewResultsCount(int count) {
    return 'View ($count) results';
  }

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get allNotificationsMarkedRead => 'All notifications marked as read';

  @override
  String get unreadTab => 'Unread';

  @override
  String get noNotificationsTitle => 'No notifications yet';

  @override
  String get noUnreadNotificationsTitle => 'No unread notifications';

  @override
  String get noNotificationsDesc =>
      'Recipe updates, approvals, and kitchen tips will appear here.';

  @override
  String get noUnreadNotificationsDesc =>
      'You\'ve caught up on all your notifications!';

  @override
  String get newNotificationTitle => 'New Notification';

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    return '$count mins ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count hrs ago';
  }

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get recipeDetailNotFound => 'Recipe details could not be found.';

  @override
  String get aboutSubtitle => 'Smart AI kitchen companion for every home cook';

  @override
  String get ourStoryTitle => 'Our Story';

  @override
  String get ourStoryP1 =>
      'Founded in 2025, Cooking Recipes was built to make everyday home cooking simpler, healthier, and more inspiring using ingredients already in your kitchen.';

  @override
  String get ourStoryP2 =>
      'We combine AI ingredient recognition, accurate nutrition analysis, and a growing library of Vietnamese and international dishes.';

  @override
  String get ourValuesTitle => 'Our Values';

  @override
  String get valueInnovationTitle => 'Innovation';

  @override
  String get valueInnovationDesc =>
      'Applying smart AI to personalize meal suggestions and reduce food waste.';

  @override
  String get valueCustomerTitle => 'User First';

  @override
  String get valueCustomerDesc =>
      'Every feature is designed around convenience and healthy family meals.';

  @override
  String get valueCollabTitle => 'Community Sharing';

  @override
  String get valueCollabDesc =>
      'Connecting home cooks to share and discover cherished recipes together.';

  @override
  String get contactHeadline => 'Get in Touch With Us';

  @override
  String get contactIntro =>
      'We\'d love to hear your thoughts and feedback. Send us any questions or suggestions about Cooking Recipes, and our support team will respond as soon as possible.';

  @override
  String get contactFormTitle => 'Send Us a Message';

  @override
  String get yourNameLabel => 'Your Name';

  @override
  String get yourNameHint => 'Enter your name';

  @override
  String get yourNameRequired => 'Please enter your name';

  @override
  String get yourEmailLabel => 'Your Email';

  @override
  String get yourEmailHint => 'Enter your email';

  @override
  String get yourEmailRequired => 'Please enter your email';

  @override
  String get yourEmailInvalid => 'Please enter a valid email address';

  @override
  String get yourMessageLabel => 'Message';

  @override
  String get yourMessageHint => 'Type your message here...';

  @override
  String get yourMessageRequired => 'Please enter your message';

  @override
  String get sendMessageBtn => 'Send Message';

  @override
  String get messageSentSuccess => 'Message sent successfully!';

  @override
  String get privacyLastUpdated => 'Last updated: December 15, 2024';

  @override
  String get privacyS1Title => 'Information We Collect';

  @override
  String get privacyS1Body =>
      'We collect information you provide directly, such as when creating an account, updating your health profile, managing pantry items, or contacting us.';

  @override
  String get privacyS2Title => 'How We Use Your Information';

  @override
  String get privacyS2Body =>
      'We use collected information to operate, maintain, and improve AI recipe suggestions, nutrition analysis, and account support.';

  @override
  String get privacyS3Title => 'Information Sharing';

  @override
  String get privacyS3Body =>
      'We do not sell, trade, or transfer your personally identifiable information to outside parties without advance notice.';

  @override
  String get privacyS4Title => 'Data Security';

  @override
  String get privacyS4Body =>
      'We implement appropriate technical and organizational measures to protect your personal data against unauthorized access, loss, or alteration.';

  @override
  String get privacyS5Title => 'Your Rights';

  @override
  String get privacyS5Body =>
      'You have the right to access, update, or permanently delete your account and personal data anytime in Settings.';

  @override
  String get privacyS6Title => 'Local Storage & Sessions';

  @override
  String get privacyS6Body =>
      'The app uses secure local storage to persist your login session, language preference, and shopping list.';

  @override
  String get privacyS7Title => 'Children\'s Privacy';

  @override
  String get privacyS7Body =>
      'Our services are not intended for children under 13, and we do not knowingly collect personal information from children under 13.';

  @override
  String get privacyS8Title => 'Changes to This Policy';

  @override
  String get privacyS8Body =>
      'We may update this privacy policy from time to time and will post any changes on this page with the updated date.';

  @override
  String get privacyContactIntro =>
      'If you have any questions about this Privacy Policy, please contact us:';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get timeUnder15 => 'Under 15 mins';

  @override
  String get time15to30 => '15-30 mins';

  @override
  String get time30to60 => '30-60 mins';

  @override
  String get timeOver60 => 'Over 1 hour';

  @override
  String get createRecipeTitle => 'Create Recipe';

  @override
  String get editRecipeTitle => 'Edit Recipe';

  @override
  String get dishNameLabel => 'Dish Name';

  @override
  String get dishNameHint => 'e.g. Beef Pho';

  @override
  String get enterDishNameHint => 'Enter dish name';

  @override
  String get shortDescLabel => 'Short Description';

  @override
  String get shortDescHint => 'Briefly describe this dish...';

  @override
  String get timeFieldLabel => 'Time';

  @override
  String get tagsCategoryTitle => 'Categories (Tags)';

  @override
  String get addRowBtn => 'Add Row';

  @override
  String get stepsMethodLabel => 'Instructions (Steps)';

  @override
  String get stepsHint =>
      'One step per line.\ne.g.\nStep 1: Wash vegetables\nStep 2: Boil meat...';

  @override
  String get stepsEditLabel => 'Steps';

  @override
  String get stepsEditHint => 'One step per line...';

  @override
  String get tutorialVideoLabel => 'Tutorial Video';

  @override
  String get tapSelectCoverImage => 'Tap to select cover photo';

  @override
  String get videoSelectedFromDevice => 'Video selected from device';

  @override
  String get newVideoSelected => 'New video selected';

  @override
  String get uploadVideoFromGallery => 'Upload video from gallery';

  @override
  String get changeVideoFromDevice => 'Change video (Upload from device)';

  @override
  String get tapSelectVideoReplaceYoutube =>
      'Tap to select (replaces YouTube link if set)';

  @override
  String get tapSelectVideoKeepOld =>
      'Tap to select (keeps current video if unchanged)';

  @override
  String get youtubeTiktokLinkLabel => 'YouTube/TikTok Link';

  @override
  String get ingredientNotFound => 'Ingredient not found!';

  @override
  String get ingredientNameLabel => 'Ingredient Name';

  @override
  String get ingredientShortLabel => 'Name';

  @override
  String get ingredientHint => 'e.g. Chicken breast';

  @override
  String get qtyShortLabel => 'Qty';

  @override
  String get unitLabel => 'Unit';

  @override
  String get mealSectionLabel => 'Meal Time';

  @override
  String get dietSectionLabel => 'Diet';

  @override
  String get requiredFieldMsg => 'Required';

  @override
  String enterFieldMsg(String label) {
    return 'Enter $label';
  }

  @override
  String get publishRecipeBtn => 'Publish Recipe';

  @override
  String get saveChangesBtn => 'Save Changes';

  @override
  String loadTagsError(String error) {
    return 'Failed to load tags: $error';
  }

  @override
  String get selectValidIngredientError =>
      'Please select valid ingredients from the suggestion list!';

  @override
  String get addAtLeastOneIngredientError =>
      'Please enter at least 1 ingredient';

  @override
  String get enterIngredientsToAnalyze => 'Please enter ingredients to analyze';

  @override
  String get nutritionAnalyzedSuccess => 'Analysis complete!';

  @override
  String get nutritionUpdatedSuccess => 'Nutrition updated!';

  @override
  String analyzeFailedError(String error) {
    return 'Analysis failed: $error';
  }

  @override
  String aiConnectionError(String error) {
    return 'AI connection error: $error';
  }

  @override
  String get checkInputsError => 'Please check the highlighted input fields';

  @override
  String get selectDishImageError => 'Please select a dish photo';

  @override
  String get analyzeNutritionBeforePostError =>
      'Please tap \'Analyze Nutrition (AI)\' before publishing!';

  @override
  String get uploadingRecipeText => 'Uploading recipe...';

  @override
  String get uploadingVideoText => 'Uploading video...';

  @override
  String get uploadVideoFailedError => 'Failed to upload video to server';

  @override
  String get createRecipeSuccess => 'Recipe created successfully!';

  @override
  String get updateRecipeSuccess => 'Updated successfully!';

  @override
  String get reanalyzeNutritionBtn => 'Re-analyze Nutrition (AI)';

  @override
  String get nutritionAnalyzedBtn => 'Analyzed (Tap to re-run)';

  @override
  String get analyzeNutritionBtn => 'Analyze Nutrition (AI)';

  @override
  String get analysisResultTitle => 'Analysis Result';

  @override
  String dividedByServings(int count) {
    return 'Per $count servings';
  }

  @override
  String get totalPotLabel => 'Total (Pot)';

  @override
  String get oneServingLabel => '1 Serving';

  @override
  String get otherNutritionDetails => 'More details (Sugar, Sodium...)';

  @override
  String get sugarLabel => 'Sugar';

  @override
  String get sodiumLabel => 'Sodium';

  @override
  String get sugarFullLabel => 'Sugar';

  @override
  String get sodiumFullLabel => 'Sodium';

  @override
  String get myRecipesTitle => 'My Recipes';

  @override
  String get noMyRecipesTitle => 'No recipes yet';

  @override
  String get noMyRecipesDesc =>
      'Share your favorite homemade recipes with the community!';

  @override
  String get createRecipeNowBtn => 'Create Recipe Now';

  @override
  String get recipeUpdatedMsg => 'Recipe updated';

  @override
  String get confirmDeleteTitle => 'Confirm Delete';

  @override
  String get confirmDeleteRecipeMsg =>
      'Are you sure you want to delete this recipe?';

  @override
  String get collectionTitle => 'Saved Collection';

  @override
  String get searchSavedHint => 'Search saved recipes...';

  @override
  String get noSavedRecipesTitle => 'No saved recipes';

  @override
  String get noSavedRecipesDesc =>
      'Bookmark your favorite recipes to view them here!';

  @override
  String get savedBadge => 'Saved';

  @override
  String get removedFromSavedMsg => 'Removed from saved list';

  @override
  String get recipeNotSyncedError =>
      'This dish ID isn\'t synced yet. Please try again later.';

  @override
  String get savedToCollectionMsg => 'Saved to collection';

  @override
  String get actionErrorMsg => 'Action failed';

  @override
  String get startCookingNowBtn => 'Start Cooking Now';

  @override
  String get editFeatureUpdatingMsg => 'Edit feature is coming soon';

  @override
  String get deleteRecipeQuestion => 'Delete Recipe?';

  @override
  String get cannotUndoWarning => 'This action cannot be undone.';

  @override
  String get introSectionTitle => 'Description';

  @override
  String difficultyValueLabel(String value) {
    return 'Difficulty: $value';
  }

  @override
  String get classificationInfoTitle => 'Tags & Classification';

  @override
  String chefTipsLabel(String tips) {
    return 'Chef\'s Tips: $tips';
  }

  @override
  String get videoGuideTitle => 'Video Tutorial';

  @override
  String get addToShoppingListTooltip => 'Add to Shopping List';

  @override
  String addedToShoppingListMsg(int count) {
    return 'Added $count ingredients to Shopping List!';
  }

  @override
  String get alreadyInShoppingListMsg =>
      'All ingredients are already in your Shopping List!';

  @override
  String get viewCartAction => 'View List';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get selectAll => 'Select All';

  @override
  String get directionsTitle => 'Instructions';

  @override
  String stepTimeLabel(int step, String time) {
    return 'Step $step: $time';
  }

  @override
  String setTimerLabel(String time) {
    return 'Set Timer: $time';
  }

  @override
  String get stepDefaultNoDesc => 'Step has no description';

  @override
  String get instructionsUpdating => 'Instructions are being updated...';

  @override
  String get ingredientsUpdating => 'Ingredients are being updated...';

  @override
  String get cookingModeTitle => 'Cooking Mode';

  @override
  String stepProgress(int current, int total) {
    return 'Step $current / $total';
  }

  @override
  String get viewIngredientsTooltip => 'View Ingredients';

  @override
  String get neededIngredientsTitle => 'Ingredients Needed';

  @override
  String get noIngredientsInfo => 'No ingredient details available';

  @override
  String get noInstructionsInfo => 'No cooking instructions available';

  @override
  String stepBadge(int step) {
    return 'STEP $step';
  }

  @override
  String get timerForStep => 'Timer for this step';

  @override
  String suggestedTimeLabel(String time) {
    return 'Suggested time: $time';
  }

  @override
  String get prevStepBtn => 'Previous';

  @override
  String get finishDishBtn => 'Finish Cooking 🎉';

  @override
  String get nextStepBtn => 'Next Step';

  @override
  String get dishCompletedTitle => 'Dish Completed!';

  @override
  String dishCompletedDesc(String title) {
    return 'Congrats on finishing \"$title\"! Enjoy your delicious homemade meal!';
  }

  @override
  String get backToRecipeBtn => 'Back to Recipe';

  @override
  String get kitchenTimerTitle => 'Kitchen Timer';

  @override
  String get timerFinished => '🔔 TIME\'S UP!';

  @override
  String get timerRunning => 'Counting down...';

  @override
  String get timerPaused => 'Paused';

  @override
  String get minusOneMin => '-1 min';

  @override
  String get plusOneMin => '+1 min';

  @override
  String get plusFiveMin => '+5 min';

  @override
  String get shoppingListTitle => 'Shopping List';

  @override
  String itemsToBuyCount(int count) {
    return '$count items to buy';
  }

  @override
  String get clearBoughtItems => 'Clear bought items';

  @override
  String get clearAllCart => 'Clear all items';

  @override
  String get ingredientInputHint => 'Ingredient name...';

  @override
  String get qtyHintExample => 'Qty (e.g. 500g)';

  @override
  String get emptyShoppingListTitle => 'Your shopping list is empty';

  @override
  String get emptyShoppingListDesc =>
      'Add missing ingredients from any recipe or type quickly above.';

  @override
  String toBuySection(int count) {
    return 'TO BUY ($count)';
  }

  @override
  String boughtSection(int count) {
    return 'BOUGHT ($count)';
  }

  @override
  String get savingToPantry => 'Saving to pantry...';

  @override
  String moveBoughtToPantryBtn(int count) {
    return 'Move $count bought items to Pantry';
  }

  @override
  String get transferPantryDialogTitle => 'Move to Pantry?';

  @override
  String transferPantryDialogMsg(int count) {
    return 'This will add $count bought items to your Pantry with a default 5-day expiry date.';
  }

  @override
  String transferPantrySuccess(int count) {
    return '🎉 Successfully moved $count items to your Pantry!';
  }

  @override
  String fromDishLabel(String name) {
    return 'From: $name';
  }

  @override
  String get myPantryTitle => 'My Pantry';

  @override
  String get shoppingListTooltip => 'Shopping List';

  @override
  String get suggestDishesBtn => 'Suggest Recipes (AI)';

  @override
  String get thinkingText => 'Thinking...';

  @override
  String get emptyPantryTitle => 'Your pantry is empty!';

  @override
  String get emptyPantryDesc =>
      'Scan barcodes or snap photos of your ingredients to get smart dish suggestions.';

  @override
  String get addIngredientBtn => 'Add Ingredients';

  @override
  String get noExpiringItemsTitle => 'No expiring items';

  @override
  String get emptyFreezerTitle => 'Freezer is empty';

  @override
  String get emptyCoolerTitle => 'Fridge is empty';

  @override
  String get noExpiringItemsDesc =>
      'Great! All your food items are still fresh and safe.';

  @override
  String get emptyCategoryDesc =>
      'You don\'t have any items in this storage category yet.';

  @override
  String get addItemFab => 'Add Item';

  @override
  String get addNewIngredientTitle => 'Add New Ingredient';

  @override
  String get scanBarcodeMenu => 'Scan Barcode';

  @override
  String get scanIngredientAiMenu => 'Scan Ingredients (AI)';

  @override
  String get storageFreezer => 'Freezer';

  @override
  String get storageFridge => 'Fridge';

  @override
  String get storagePantry => 'Pantry';

  @override
  String get expiringSoonTab => 'Expiring';

  @override
  String get editInfoTitle => 'Edit Item Info';

  @override
  String get dishItemNameLabel => 'Item Name';

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get convertedWeightLabel => 'Converted Weight';

  @override
  String get expiryDateLabel => 'Expiry Date';

  @override
  String get expiryDateColonLabel => 'Expiry Date:';

  @override
  String get storageFreezerEmoji => '❄️ Freezer';

  @override
  String get storageFridgeEmoji => '🌱 Fridge';

  @override
  String get pantryEmptyToast => 'Your pantry is empty!';

  @override
  String get aiChefThinkingTitle => 'AI Chef is thinking...';

  @override
  String get aiChefThinkingDesc => 'Combining ingredients from your pantry...';

  @override
  String get aiNoDishesError => 'AI couldn\'t generate recipes yet...';

  @override
  String get todaySuggestionsTitle => 'Suggested For You Today';

  @override
  String get suggestionHistoryTitle => 'Suggestion History';

  @override
  String deletedItemsCount(int count) {
    return 'Deleted $count items';
  }

  @override
  String deleteCountBtn(int count) {
    return 'Delete ($count)';
  }

  @override
  String get selectToDeleteTooltip => 'Select to delete';

  @override
  String get historyLoadError => 'Failed to load history';

  @override
  String get noHistoryYet => 'No history yet';

  @override
  String dishesSuggestedCount(int count) {
    return '$count recipes suggested';
  }

  @override
  String get confirmDeleteQuestion => 'Confirm Delete?';

  @override
  String confirmDeleteItemMsg(String name) {
    return 'Are you sure you want to delete \'$name\'?';
  }

  @override
  String deleteItemErrorMsg(String error) {
    return 'Failed to delete item: $error';
  }

  @override
  String get dataLoadError => 'Failed to load data';

  @override
  String get updateSuccessMsg => 'Updated successfully!';

  @override
  String get expiredStatus => 'Expired';

  @override
  String get expiresTodayStatus => 'Expires today';

  @override
  String daysLeftStatus(int days) {
    return '${days}d left';
  }

  @override
  String expDateShortPrefix(String date) {
    return 'EXP: $date';
  }

  @override
  String get unnamedItem => 'Unnamed Item';

  @override
  String get barcodeScannerTitle => 'Scan Barcode';

  @override
  String get placeBarcodeInFrame => 'Place the barcode inside the frame';

  @override
  String get galleryLabel => 'Gallery';

  @override
  String get barcodeLabel => 'Barcode';

  @override
  String get scanAiLabel => 'AI Scan';

  @override
  String get noBarcodeFound => 'No barcode found in image';

  @override
  String get cameraError => 'Camera Error';

  @override
  String get aiFoodScannerTitle => 'AI Food Scanner';

  @override
  String get aiAnalyzingMsg => 'AI is analyzing...';

  @override
  String get takeNewPhotoBtn => 'Take New Photo';

  @override
  String get pickFromGalleryBtn => 'Choose from Gallery';

  @override
  String get imageAnalyzeError => 'Image analysis failed';

  @override
  String get scanResultTitle => 'Scan Results';

  @override
  String get productNotFound => 'Product not found';

  @override
  String get notificationTitle => 'Notice';

  @override
  String get goBackBtn => 'Go Back';

  @override
  String get barcodeProductFallback => 'Barcode Product';

  @override
  String get packagedGoodsCategory => 'Packaged Food';

  @override
  String get otherCategory => 'Other';

  @override
  String addedToStorageMsg(String name, String storage) {
    return 'Added $name to $storage!';
  }

  @override
  String get nutritionPer100Title => 'Nutrition Facts (per 100g/ml)';

  @override
  String get descriptionTitle => 'Description';

  @override
  String get noDescriptionText => 'No description available.';

  @override
  String get storeAtLabel => 'Storage';

  @override
  String get selectDateHint => 'Select date';

  @override
  String get addToPantryBtn => 'Add to Pantry';

  @override
  String get unitWeightExampleLabel => 'Unit (pcs/g)';

  @override
  String get convertedWeightGramsLabel => 'Weight (g)';

  @override
  String savedPantryCountMsg(int saved, int total) {
    return 'Saved $saved/$total items to pantry!';
  }

  @override
  String get saveToPantryBtn => 'Save to Pantry';

  @override
  String get productNameFallback => 'Product Name';
}
