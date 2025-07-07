// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(_current != null,
        'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.');
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(instance != null,
        'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?');
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Konnect`
  String get app_name {
    return Intl.message(
      'Konnect',
      name: 'app_name',
      desc: '',
      args: [],
    );
  }

  /// `Sign Up`
  String get sign_upButtonLabel {
    return Intl.message(
      'Sign Up',
      name: 'sign_upButtonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Sign In`
  String get sign_inButtonLabel {
    return Intl.message(
      'Sign In',
      name: 'sign_inButtonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Skip >`
  String get skip_buttonLabel {
    return Intl.message(
      'Skip >',
      name: 'skip_buttonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Sign up with Google`
  String get signUpWithGoogle {
    return Intl.message(
      'Sign up with Google',
      name: 'signUpWithGoogle',
      desc: '',
      args: [],
    );
  }

  /// `Sign up with Apple`
  String get signUpWithApple {
    return Intl.message(
      'Sign up with Apple',
      name: 'signUpWithApple',
      desc: '',
      args: [],
    );
  }

  /// `Sign up with Facebook`
  String get signUpWithFacebook {
    return Intl.message(
      'Sign up with Facebook',
      name: 'signUpWithFacebook',
      desc: '',
      args: [],
    );
  }

  /// `Sign in with Google`
  String get signInWithGoogle {
    return Intl.message(
      'Sign in with Google',
      name: 'signInWithGoogle',
      desc: '',
      args: [],
    );
  }

  /// `Sign in with Apple`
  String get signInWithApple {
    return Intl.message(
      'Sign in with Apple',
      name: 'signInWithApple',
      desc: '',
      args: [],
    );
  }

  /// `Sign in with Facebook`
  String get signInWithFacebook {
    return Intl.message(
      'Sign in with Facebook',
      name: 'signInWithFacebook',
      desc: '',
      args: [],
    );
  }

  /// `Choose from the options below`
  String get tChooseFromTheOptions {
    return Intl.message(
      'Choose from the options below',
      name: 'tChooseFromTheOptions',
      desc: '',
      args: [],
    );
  }

  /// `Agree`
  String get tAgree {
    return Intl.message(
      'Agree',
      name: 'tAgree',
      desc: '',
      args: [],
    );
  }

  /// `How did you hear\nabout us?`
  String get tHowDidYouHear {
    return Intl.message(
      'How did you hear\nabout us?',
      name: 'tHowDidYouHear',
      desc: '',
      args: [],
    );
  }

  /// `about us?`
  String get tAboutUs {
    return Intl.message(
      'about us?',
      name: 'tAboutUs',
      desc: '',
      args: [],
    );
  }

  /// `Social Media`
  String get tSocialMedia {
    return Intl.message(
      'Social Media',
      name: 'tSocialMedia',
      desc: '',
      args: [],
    );
  }

  /// `Search Engine`
  String get tSearchEngine {
    return Intl.message(
      'Search Engine',
      name: 'tSearchEngine',
      desc: '',
      args: [],
    );
  }

  /// `Referred by a Friend`
  String get tReferredByAFriend {
    return Intl.message(
      'Referred by a Friend',
      name: 'tReferredByAFriend',
      desc: '',
      args: [],
    );
  }

  /// `Advertisement`
  String get tAdvertisement {
    return Intl.message(
      'Advertisement',
      name: 'tAdvertisement',
      desc: '',
      args: [],
    );
  }

  /// `Other`
  String get tOther {
    return Intl.message(
      'Other',
      name: 'tOther',
      desc: '',
      args: [],
    );
  }

  /// `CONTINUE`
  String get tCONTINUE {
    return Intl.message(
      'CONTINUE',
      name: 'tCONTINUE',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacy_Policy {
    return Intl.message(
      'Privacy Policy',
      name: 'privacy_Policy',
      desc: '',
      args: [],
    );
  }

  /// `Begin`
  String get onBoardingButtonTitle {
    return Intl.message(
      'Begin',
      name: 'onBoardingButtonTitle',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get tProfile {
    return Intl.message(
      'Profile',
      name: 'tProfile',
      desc: '',
      args: [],
    );
  }

  /// `My Profile`
  String get tMyProfile {
    return Intl.message(
      'My Profile',
      name: 'tMyProfile',
      desc: '',
      args: [],
    );
  }

  /// `Info`
  String get tInfo {
    return Intl.message(
      'Info',
      name: 'tInfo',
      desc: '',
      args: [],
    );
  }

  /// `Verify your profile`
  String get tVerifyProfile {
    return Intl.message(
      'Verify your profile',
      name: 'tVerifyProfile',
      desc: '',
      args: [],
    );
  }

  /// `My Personal Information`
  String get tMyPersonalInformation {
    return Intl.message(
      'My Personal Information',
      name: 'tMyPersonalInformation',
      desc: '',
      args: [],
    );
  }

  /// `Lorem Ipsum Dolor`
  String get tLoremIpsumDolor {
    return Intl.message(
      'Lorem Ipsum Dolor',
      name: 'tLoremIpsumDolor',
      desc: '',
      args: [],
    );
  }

  /// `About Me`
  String get tAboutMe {
    return Intl.message(
      'About Me',
      name: 'tAboutMe',
      desc: '',
      args: [],
    );
  }

  /// `My Settings`
  String get tMySettings {
    return Intl.message(
      'My Settings',
      name: 'tMySettings',
      desc: '',
      args: [],
    );
  }

  /// `Customer Support`
  String get tCustomerSupport {
    return Intl.message(
      'Customer Support',
      name: 'tCustomerSupport',
      desc: '',
      args: [],
    );
  }

  /// `About the App`
  String get tAboutTheApp {
    return Intl.message(
      'About the App',
      name: 'tAboutTheApp',
      desc: '',
      args: [],
    );
  }

  /// `Konnect\n`
  String get tKonnect {
    return Intl.message(
      'Konnect\n',
      name: 'tKonnect',
      desc: '',
      args: [],
    );
  }

  /// ` your way, on your terms.`
  String get tOnboardingOnYourTerms {
    return Intl.message(
      ' your way, on your terms.',
      name: 'tOnboardingOnYourTerms',
      desc: '',
      args: [],
    );
  }

  /// `Empower yourself by connecting in a way that suits you and puts you in full control.`
  String get tEmpowerYourselfByConnecting {
    return Intl.message(
      'Empower yourself by connecting in a way that suits you and puts you in full control.',
      name: 'tEmpowerYourselfByConnecting',
      desc: '',
      args: [],
    );
  }

  /// `Real users, real connections.\n100% Guaranteed.`
  String get tRealUsersRealConnections {
    return Intl.message(
      'Real users, real connections.\n100% Guaranteed.',
      name: 'tRealUsersRealConnections',
      desc: '',
      args: [],
    );
  }

  /// `Your safety and peace of mind is our top priority.`
  String get tSafetyFirst {
    return Intl.message(
      'Your safety and peace of mind is our top priority.',
      name: 'tSafetyFirst',
      desc: '',
      args: [],
    );
  }

  /// `Let's help you create the best version of yourself`
  String get tLetsHelpYouCreate {
    return Intl.message(
      'Let\'s help you create the best version of yourself',
      name: 'tLetsHelpYouCreate',
      desc: '',
      args: [],
    );
  }

  /// `Elevate your journey by unlocking the path to your full potential. Embrace the opportunities ahead and discover the strength within you.`
  String get tElevateYourJourney {
    return Intl.message(
      'Elevate your journey by unlocking the path to your full potential. Embrace the opportunities ahead and discover the strength within you.',
      name: 'tElevateYourJourney',
      desc: '',
      args: [],
    );
  }

  /// `Seamless connections worldwide, join Konnect for a global and secure dating experience!`
  String get tSeamlessConnectionsWorldwide {
    return Intl.message(
      'Seamless connections worldwide, join Konnect for a global and secure dating experience!',
      name: 'tSeamlessConnectionsWorldwide',
      desc: '',
      args: [],
    );
  }

  /// `Empower Your Mind, Embrace Your Well-being.`
  String get tEmpowerYourMindEmbraceYourWellbeing {
    return Intl.message(
      'Empower Your Mind, Embrace Your Well-being.',
      name: 'tEmpowerYourMindEmbraceYourWellbeing',
      desc: '',
      args: [],
    );
  }

  /// `Home`
  String get bottomNavigationBarHomeLabel {
    return Intl.message(
      'Home',
      name: 'bottomNavigationBarHomeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Shorts`
  String get bottomNavigationBarShortsLabel {
    return Intl.message(
      'Shorts',
      name: 'bottomNavigationBarShortsLabel',
      desc: '',
      args: [],
    );
  }

  /// `History`
  String get bottomNavigationBarHistoryLabel {
    return Intl.message(
      'History',
      name: 'bottomNavigationBarHistoryLabel',
      desc: '',
      args: [],
    );
  }

  /// `Message`
  String get bottomNavigationBarMessageLabel {
    return Intl.message(
      'Message',
      name: 'bottomNavigationBarMessageLabel',
      desc: '',
      args: [],
    );
  }

  /// `Switch`
  String get bottomNavigationBarSwitchLabel {
    return Intl.message(
      'Switch',
      name: 'bottomNavigationBarSwitchLabel',
      desc: '',
      args: [],
    );
  }

  /// `unknownException`
  String get unknownException {
    return Intl.message(
      'unknownException',
      name: 'unknownException',
      desc: '',
      args: [],
    );
  }

  /// `parseException`
  String get parseException {
    return Intl.message(
      'parseException',
      name: 'parseException',
      desc: '',
      args: [],
    );
  }

  /// `cancellationException`
  String get cancellationException {
    return Intl.message(
      'cancellationException',
      name: 'cancellationException',
      desc: '',
      args: [],
    );
  }

  /// `noInternetException`
  String get noInternetException {
    return Intl.message(
      'noInternetException',
      name: 'noInternetException',
      desc: '',
      args: [],
    );
  }

  /// `timeoutException`
  String get timeoutException {
    return Intl.message(
      'timeoutException',
      name: 'timeoutException',
      desc: '',
      args: [],
    );
  }

  /// `badCertificateException`
  String get badCertificateException {
    return Intl.message(
      'badCertificateException',
      name: 'badCertificateException',
      desc: '',
      args: [],
    );
  }

  /// `Can not connect to this host`
  String get canNotConnectToHost {
    return Intl.message(
      'Can not connect to this host',
      name: 'canNotConnectToHost',
      desc: '',
      args: [],
    );
  }

  /// `tokenExpired`
  String get tokenExpired {
    return Intl.message(
      'tokenExpired',
      name: 'tokenExpired',
      desc: '',
      args: [],
    );
  }

  /// `emptyEmail`
  String get emptyEmail {
    return Intl.message(
      'emptyEmail',
      name: 'emptyEmail',
      desc: '',
      args: [],
    );
  }

  /// `invalidEmail`
  String get invalidEmail {
    return Intl.message(
      'invalidEmail',
      name: 'invalidEmail',
      desc: '',
      args: [],
    );
  }

  /// `invalidPassword`
  String get invalidPassword {
    return Intl.message(
      'invalidPassword',
      name: 'invalidPassword',
      desc: '',
      args: [],
    );
  }

  /// `invalidUserName`
  String get invalidUserName {
    return Intl.message(
      'invalidUserName',
      name: 'invalidUserName',
      desc: '',
      args: [],
    );
  }

  /// `invalidPhoneNumber`
  String get invalidPhoneNumber {
    return Intl.message(
      'invalidPhoneNumber',
      name: 'invalidPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `invalidDateTime`
  String get invalidDateTime {
    return Intl.message(
      'invalidDateTime',
      name: 'invalidDateTime',
      desc: '',
      args: [],
    );
  }

  /// `passwordsAreNotMatch`
  String get passwordsAreNotMatch {
    return Intl.message(
      'passwordsAreNotMatch',
      name: 'passwordsAreNotMatch',
      desc: '',
      args: [],
    );
  }

  /// `No`
  String get negativeAlertButtonLabel {
    return Intl.message(
      'No',
      name: 'negativeAlertButtonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Yes`
  String get positiveAlertButtonLabel {
    return Intl.message(
      'Yes',
      name: 'positiveAlertButtonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Do you want to change for the Relationship mode`
  String get switchRelationshipLabel {
    return Intl.message(
      'Do you want to change for the Relationship mode',
      name: 'switchRelationshipLabel',
      desc: '',
      args: [],
    );
  }

  /// `Hi, {value}`
  String hiUserString(String value) {
    return Intl.message(
      'Hi, $value',
      name: 'hiUserString',
      desc: 'Name',
      args: [value],
    );
  }

  /// `Welcome to Konnect! Prioritize your mental well-being and Konnect with like minded individuals around the globe. This is the start of your  journey to love and happiness.`
  String get tWelcomeToKonnect {
    return Intl.message(
      'Welcome to Konnect! Prioritize your mental well-being and Konnect with like minded individuals around the globe. This is the start of your  journey to love and happiness.',
      name: 'tWelcomeToKonnect',
      desc: '',
      args: [],
    );
  }

  /// `Verify your profile`
  String get tVerifyYourProfile {
    return Intl.message(
      'Verify your profile',
      name: 'tVerifyYourProfile',
      desc: '',
      args: [],
    );
  }

  /// `Complete your profile verification to ensure a secure and personalized experience.`
  String get tCompleteYourProfileVerifcation {
    return Intl.message(
      'Complete your profile verification to ensure a secure and personalized experience.',
      name: 'tCompleteYourProfileVerifcation',
      desc: '',
      args: [],
    );
  }

  /// `Let’s add a profile picture`
  String get tLetsAddAProfilePicture {
    return Intl.message(
      'Let’s add a profile picture',
      name: 'tLetsAddAProfilePicture',
      desc: '',
      args: [],
    );
  }

  /// `Upload a profile picture. This will help others connect with you more easily. Be genuine, authentic, and real. (Uploading more full-body photos on your profile will help you get better connections.)`
  String get tUploadAProfilePicture {
    return Intl.message(
      'Upload a profile picture. This will help others connect with you more easily. Be genuine, authentic, and real. (Uploading more full-body photos on your profile will help you get better connections.)',
      name: 'tUploadAProfilePicture',
      desc: '',
      args: [],
    );
  }

  /// `Set up your Account`
  String get tSetUpYourAccount {
    return Intl.message(
      'Set up your Account',
      name: 'tSetUpYourAccount',
      desc: '',
      args: [],
    );
  }

  /// `Add image`
  String get addImage {
    return Intl.message(
      'Add image',
      name: 'addImage',
      desc: '',
      args: [],
    );
  }

  /// `You can add photos or videos of yourself in accordance with the app’s privacy policy.`
  String get youCanAddPhotosOrVideos {
    return Intl.message(
      'You can add photos or videos of yourself in accordance with the app’s privacy policy.',
      name: 'youCanAddPhotosOrVideos',
      desc: '',
      args: [],
    );
  }

  /// `Camera`
  String get tcamera {
    return Intl.message(
      'Camera',
      name: 'tcamera',
      desc: '',
      args: [],
    );
  }

  /// `Gallery`
  String get tgallery {
    return Intl.message(
      'Gallery',
      name: 'tgallery',
      desc: '',
      args: [],
    );
  }

  /// `Preview profile picture`
  String get previewProfilePicture {
    return Intl.message(
      'Preview profile picture',
      name: 'previewProfilePicture',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit {
    return Intl.message(
      'Edit',
      name: 'edit',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get tsave {
    return Intl.message(
      'Save',
      name: 'tsave',
      desc: '',
      args: [],
    );
  }

  /// `Public`
  String get tpublic {
    return Intl.message(
      'Public',
      name: 'tpublic',
      desc: '',
      args: [],
    );
  }

  /// `To:`
  String get to {
    return Intl.message(
      'To:',
      name: 'to',
      desc: '',
      args: [],
    );
  }

  /// `Done`
  String get tdone {
    return Intl.message(
      'Done',
      name: 'tdone',
      desc: '',
      args: [],
    );
  }

  /// `Profile Verification`
  String get profileVerification {
    return Intl.message(
      'Profile Verification',
      name: 'profileVerification',
      desc: '',
      args: [],
    );
  }

  /// `Verify your profile to ensure a safe and trustworthy experience for everyone in our community. It only takes a moment and helps us maintain a secure environment.`
  String get verifyYourProfile {
    return Intl.message(
      'Verify your profile to ensure a safe and trustworthy experience for everyone in our community. It only takes a moment and helps us maintain a secure environment.',
      name: 'verifyYourProfile',
      desc: '',
      args: [],
    );
  }

  /// `By proceeding, you consent to the use of your photo, video, and ID for identity verification. Your data will be securely handled as per our Privacy Policy. You can withdraw consent at any time, though this may limit access to certain features.`
  String get byProceedingYouConsent {
    return Intl.message(
      'By proceeding, you consent to the use of your photo, video, and ID for identity verification. Your data will be securely handled as per our Privacy Policy. You can withdraw consent at any time, though this may limit access to certain features.',
      name: 'byProceedingYouConsent',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get next {
    return Intl.message(
      'Next',
      name: 'next',
      desc: '',
      args: [],
    );
  }

  /// `FAQ - Frecuently asked questions about this`
  String get tfaq {
    return Intl.message(
      'FAQ - Frecuently asked questions about this',
      name: 'tfaq',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get tprivacyPolicy {
    return Intl.message(
      'Privacy Policy',
      name: 'tprivacyPolicy',
      desc: '',
      args: [],
    );
  }

  /// `Contact our support team`
  String get tcontactOurSupportTeam {
    return Intl.message(
      'Contact our support team',
      name: 'tcontactOurSupportTeam',
      desc: '',
      args: [],
    );
  }

  /// `Add your preferences`
  String get preferencesPageTitle {
    return Intl.message(
      'Add your preferences',
      name: 'preferencesPageTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose the option that best matches your current mindset in finding meaningful connections. This will help tailor your experience, and you can always update it later in your profile.`
  String get preferencesPagesSubTitle {
    return Intl.message(
      'Choose the option that best matches your current mindset in finding meaningful connections. This will help tailor your experience, and you can always update it later in your profile.',
      name: 'preferencesPagesSubTitle',
      desc: '',
      args: [],
    );
  }

  /// `I’m excited and ready to meet new people right now.`
  String get relationPreferenceOpenLabel {
    return Intl.message(
      'I’m excited and ready to meet new people right now.',
      name: 'relationPreferenceOpenLabel',
      desc: '',
      args: [],
    );
  }

  /// `I'm open to meeting new people, but I'd also appreciate guidance to enhance my well-being and boost my confidence.`
  String get relationPreferenceNeedGuidanceLabel {
    return Intl.message(
      'I\'m open to meeting new people, but I\'d also appreciate guidance to enhance my well-being and boost my confidence.',
      name: 'relationPreferenceNeedGuidanceLabel',
      desc: '',
      args: [],
    );
  }

  /// `Select`
  String get selectButtonLabel {
    return Intl.message(
      'Select',
      name: 'selectButtonLabel',
      desc: '',
      args: [],
    );
  }

  /// `Map search preferences`
  String get MapPreferenceBottomSheetTitle {
    return Intl.message(
      'Map search preferences',
      name: 'MapPreferenceBottomSheetTitle',
      desc: '',
      args: [],
    );
  }

  /// `Set your preferred criteria for searching on the map`
  String get MapPreferenceBottomSheetSubTitle {
    return Intl.message(
      'Set your preferred criteria for searching on the map',
      name: 'MapPreferenceBottomSheetSubTitle',
      desc: '',
      args: [],
    );
  }

  /// `Select by Proximity`
  String get userMapPreferenceProximityTitle {
    return Intl.message(
      'Select by Proximity',
      name: 'userMapPreferenceProximityTitle',
      desc: '',
      args: [],
    );
  }

  /// `Find options closest to your location.`
  String get userMapPreferenceProximitySubTitle {
    return Intl.message(
      'Find options closest to your location.',
      name: 'userMapPreferenceProximitySubTitle',
      desc: '',
      args: [],
    );
  }

  /// `Select by location`
  String get userMapPreferenceLocationTitle {
    return Intl.message(
      'Select by location',
      name: 'userMapPreferenceLocationTitle',
      desc: '',
      args: [],
    );
  }

  /// `Pick options based on your chosen location.`
  String get userMapPreferenceLocationSubTitle {
    return Intl.message(
      'Pick options based on your chosen location.',
      name: 'userMapPreferenceLocationSubTitle',
      desc: '',
      args: [],
    );
  }

  /// `Edit`
  String get edit_label {
    return Intl.message(
      'Edit',
      name: 'edit_label',
      desc: '',
      args: [],
    );
  }

  /// `Apply`
  String get apply_label {
    return Intl.message(
      'Apply',
      name: 'apply_label',
      desc: '',
      args: [],
    );
  }

  /// `Edit your map search preferences`
  String get mapPreferenceHelpTitle {
    return Intl.message(
      'Edit your map search preferences',
      name: 'mapPreferenceHelpTitle',
      desc: '',
      args: [],
    );
  }

  /// `Map Preferences`
  String get mapPreferenceTitle {
    return Intl.message(
      'Map Preferences',
      name: 'mapPreferenceTitle',
      desc: '',
      args: [],
    );
  }

  /// `Select your search preferences`
  String get mapPreferenceSubTitle {
    return Intl.message(
      'Select your search preferences',
      name: 'mapPreferenceSubTitle',
      desc: '',
      args: [],
    );
  }

  /// `Choose your criteria to personalize your match results and enhance your experience.`
  String get mapPreferenceDescription {
    return Intl.message(
      'Choose your criteria to personalize your match results and enhance your experience.',
      name: 'mapPreferenceDescription',
      desc: '',
      args: [],
    );
  }

  /// `FAQ`
  String get faq {
    return Intl.message(
      'FAQ',
      name: 'faq',
      desc: '',
      args: [],
    );
  }

  /// `Below are some frequently asked questions to help you understand the profile verification process and other aspects of the app.`
  String get tbelowAreSomeFrequentlyAskedQuestions {
    return Intl.message(
      'Below are some frequently asked questions to help you understand the profile verification process and other aspects of the app.',
      name: 'tbelowAreSomeFrequentlyAskedQuestions',
      desc: '',
      args: [],
    );
  }

  /// `Close`
  String get tclose {
    return Intl.message(
      'Close',
      name: 'tclose',
      desc: '',
      args: [],
    );
  }

  /// `Write your message here`
  String get writeYourMessageHere {
    return Intl.message(
      'Write your message here',
      name: 'writeYourMessageHere',
      desc: '',
      args: [],
    );
  }

  /// `Chat With`
  String get chatWith {
    return Intl.message(
      'Chat With',
      name: 'chatWith',
      desc: '',
      args: [],
    );
  }

  /// `Support Chat`
  String get supportChat {
    return Intl.message(
      'Support Chat',
      name: 'supportChat',
      desc: '',
      args: [],
    );
  }

  /// `Search in chat`
  String get searchInChat {
    return Intl.message(
      'Search in chat',
      name: 'searchInChat',
      desc: '',
      args: [],
    );
  }

  /// `Support team`
  String get supportTeam {
    return Intl.message(
      'Support team',
      name: 'supportTeam',
      desc: '',
      args: [],
    );
  }

  /// `Anna William`
  String get annaWilliam {
    return Intl.message(
      'Anna William',
      name: 'annaWilliam',
      desc: '',
      args: [],
    );
  }

  /// `So, what can I help you with?`
  String get soWhatCanIHelpYouWith {
    return Intl.message(
      'So, what can I help you with?',
      name: 'soWhatCanIHelpYouWith',
      desc: '',
      args: [],
    );
  }

  /// `I need help navigating the app`
  String get iNeedHelp {
    return Intl.message(
      'I need help navigating the app',
      name: 'iNeedHelp',
      desc: '',
      args: [],
    );
  }

  /// `I don’t know how to take a picture`
  String get iDontKnow {
    return Intl.message(
      'I don’t know how to take a picture',
      name: 'iDontKnow',
      desc: '',
      args: [],
    );
  }

  /// `I need help with my bio`
  String get iNeedHelpWithMyBio {
    return Intl.message(
      'I need help with my bio',
      name: 'iNeedHelpWithMyBio',
      desc: '',
      args: [],
    );
  }

  /// `Some tips about dating`
  String get someTipsAboutDating {
    return Intl.message(
      'Some tips about dating',
      name: 'someTipsAboutDating',
      desc: '',
      args: [],
    );
  }

  /// `Get in contact with a team member`
  String get getInContact {
    return Intl.message(
      'Get in contact with a team member',
      name: 'getInContact',
      desc: '',
      args: [],
    );
  }

  /// `Age {value}`
  String userAge(String value) {
    return Intl.message(
      'Age $value',
      name: 'userAge',
      desc: 'Age',
      args: [value],
    );
  }

  /// `Discovery`
  String get discovery {
    return Intl.message(
      'Discovery',
      name: 'discovery',
      desc: '',
      args: [],
    );
  }

  /// `Search by username or keyword`
  String get searchByUsernameOrKeyword {
    return Intl.message(
      'Search by username or keyword',
      name: 'searchByUsernameOrKeyword',
      desc: '',
      args: [],
    );
  }

  /// `Show more`
  String get showMore {
    return Intl.message(
      'Show more',
      name: 'showMore',
      desc: '',
      args: [],
    );
  }

  /// `show less`
  String get showLess {
    return Intl.message(
      'show less',
      name: 'showLess',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
