// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Study Cafe: Pomodoro Timer';

  @override
  String get deepFocus => 'Deep Focus';

  @override
  String get cafeBreak => 'Cafe Break';

  @override
  String get longBreak => 'Long Break';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get reset => 'Reset';

  @override
  String get totalPoints => 'Total Points';

  @override
  String get totalHours => 'Total Hours';

  @override
  String get points => 'Points';

  @override
  String get hours => 'Hours';

  @override
  String get sessions => 'Sessions';

  @override
  String get virtualCafe => 'Virtual Cafe';

  @override
  String get statistics => 'Statistics';

  @override
  String get settings => 'Settings';

  @override
  String get profile => 'Profile';

  @override
  String get achievements => 'Achievements';

  @override
  String get insufficientPoints => 'Not enough points! Focus a bit more 🎯';

  @override
  String get purchaseSuccess => 'Purchase successful! ☕';

  @override
  String get inventory => 'Inventory';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get allTime => 'All Time';

  @override
  String get weeklyChart => 'Weekly Study Chart';

  @override
  String get achievementBadges => 'Achievement Badges';

  @override
  String get progress => 'Progress';

  @override
  String get dayMonday => 'Mon';

  @override
  String get dayTuesday => 'Tue';

  @override
  String get dayWednesday => 'Wed';

  @override
  String get dayThursday => 'Thu';

  @override
  String get dayFriday => 'Fri';

  @override
  String get daySaturday => 'Sat';

  @override
  String get daySunday => 'Sun';

  @override
  String get threeDayStreak => '3 Day Streak';

  @override
  String get threeDayStreakDesc => 'Study 3 days in a row';

  @override
  String get first100Points => 'First 100 Points';

  @override
  String get first100PointsDesc => 'Collect 100 points';

  @override
  String get focusMaster => 'Focus Master';

  @override
  String get focusMasterDesc => 'Study for 10 hours';

  @override
  String get weekStreak => '1 Week Streak';

  @override
  String get weekStreakDesc => 'Study 7 days in a row';

  @override
  String get pointHunter => 'Point Hunter';

  @override
  String get pointHunterDesc => 'Collect 1000 points';

  @override
  String get dailyMotivation => 'Daily Motivation';

  @override
  String get motivationText =>
      'Success is the sum of small efforts repeated day in and day out. Take one more step today! 🚀';

  @override
  String get language => 'Language';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'English';

  @override
  String get notifications => 'Notifications';

  @override
  String get allow => 'Allow';

  @override
  String get notNow => 'Not Now';

  @override
  String get close => 'Close';

  @override
  String get turnOffSound => 'Turn Off Sound';

  @override
  String get selectAmbientSound => 'Select Ambient Sound';

  @override
  String get startTimer => 'Start timer';

  @override
  String get pauseTimer => 'Pause timer';

  @override
  String buyItem(String name, int cost) {
    return 'Buy $name, $cost points';
  }

  @override
  String get achievementUnlocked => 'Achievement Unlocked!';

  @override
  String get awesome => 'Awesome!';

  @override
  String get somethingWentWrong => 'Something went wrong 😔';

  @override
  String get rain => 'Rain';

  @override
  String get brownNoise => 'Brown Noise';

  @override
  String get coffeeShop => 'Coffee Shop';

  @override
  String get fireplace => 'Fireplace';

  @override
  String get lofiBeats => 'Lo-Fi Beats';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get login => 'Log In';

  @override
  String get signUp => 'Sign Up';

  @override
  String get displayName => 'Name';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get noAccountSignup => 'Don\'t have an account? Sign up';

  @override
  String get createAccount => 'Create Account';

  @override
  String get agreeToTerms =>
      'I agree to the terms of service and privacy policy';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get logout => 'Log Out';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get inviteFriends => 'Invite Friends';

  @override
  String get help => 'Help';

  @override
  String get watchAdForPoints => 'Watch Ad +50 Points';

  @override
  String get leaderboard => 'Global Leaderboard';

  @override
  String get cancel => 'Cancel';

  @override
  String get send => 'Send';

  @override
  String get verify => 'Verify';

  @override
  String get tryAgain => 'Try again';

  @override
  String get other => 'Other';

  @override
  String get navFocus => 'Focus';

  @override
  String get navStats => 'Stats';

  @override
  String get navCafe => 'Cafe';

  @override
  String get days => 'Days';

  @override
  String get authErrorUnknown => 'Something went wrong. Please try again.';

  @override
  String get authErrorUserNotFound => 'User not found';

  @override
  String get authErrorDeleteFailed => 'Could not delete the account';

  @override
  String get authErrorResetFailed => 'Could not send the email';

  @override
  String get authErrorEmailInUse => 'This email is already in use';

  @override
  String get authErrorInvalidEmail => 'Invalid email address';

  @override
  String get authErrorWeakPassword =>
      'Password is too weak (at least 6 characters)';

  @override
  String get authErrorWrongPassword => 'Wrong email or password';

  @override
  String get authErrorTooManyRequests =>
      'Too many attempts. Please try again later';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get orDivider => 'or';

  @override
  String get authGoogleSignInFailed =>
      'Google sign-in failed. Please try again.';

  @override
  String get adPrivacySettings => 'Ad privacy settings';

  @override
  String get reportPlayer => 'Report player';

  @override
  String get hidePlayer => 'Hide this player';

  @override
  String get reportReasonTitle => 'Why are you reporting this player?';

  @override
  String get reportReasonName => 'Inappropriate name';

  @override
  String get reportReasonCheating => 'Cheating';

  @override
  String get reportReasonOther => 'Other';

  @override
  String get reportSent => 'Thanks. We will review this report.';

  @override
  String get reportFailed =>
      'Could not send the report. You may have already reported this player.';

  @override
  String get playerHidden => 'Player hidden';

  @override
  String get showHiddenPlayers => 'Show hidden players';

  @override
  String get monthlyChart => 'Last 30 Days';

  @override
  String get allTimeChart => 'Last 6 Months';

  @override
  String hoursShort(String value) {
    return '${value}h';
  }

  @override
  String get notificationsOn => 'On';

  @override
  String get notificationsOff => 'Off';

  @override
  String get notificationsOnHelp =>
      'Study Cafe tells you when a focus session or a break ends. To change this, open your phone\'s Settings > Apps > Study Cafe > Notifications.';

  @override
  String get notificationsOffHelp =>
      'Notifications are turned off. To get a reminder when a session ends, open your phone\'s Settings > Apps > Study Cafe > Notifications and turn them on.';

  @override
  String get shareAction => 'Share';

  @override
  String get inviteYourCode => 'Your invite code';

  @override
  String inviteMessageWithCode(String code, String link) {
    return 'Start focusing with Study Cafe! Use my code $code to get +100 points: $link';
  }

  @override
  String get focusTogether => 'Focus together';

  @override
  String focusTogetherMessage(String link) {
    return 'Let\'s do a Pomodoro together! Join me on Study Cafe and let\'s focus: $link';
  }

  @override
  String focusTogetherMessageWithCode(String code, String link) {
    return 'Let\'s do a Pomodoro together! Join me on Study Cafe, use my code $code for +100 points and let\'s focus: $link';
  }

  @override
  String get inviteEnterCodeTitle => 'Have a friend\'s code?';

  @override
  String get inviteCodeHint => 'Invite code';

  @override
  String get inviteRedeem => 'Redeem';

  @override
  String inviteRedeemed(int points) {
    return '🎉 Code accepted! +$points points';
  }

  @override
  String get inviteCodeInvalid =>
      'That code is not valid. Codes have 6 letters and numbers.';

  @override
  String get inviteCodeOwn => 'You can\'t use your own code.';

  @override
  String get inviteCodeAlready => 'You have already used an invite code.';

  @override
  String get inviteCodeNotFound => 'We couldn\'t find that code.';

  @override
  String get inviteSignInRequired =>
      'Log in to get your invite code and earn points.';

  @override
  String inviteRewardEarned(int count, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count friends joined',
      one: 'A friend joined',
    );
    return '🎉 $_temp0 with your code! +$points points';
  }

  @override
  String get itemEspresso => 'Espresso';

  @override
  String get itemGreenTea => 'Green Tea';

  @override
  String get itemCheesecake => 'Cheesecake';

  @override
  String giftReceived(String name, String item) {
    return '$name sent you $item';
  }

  @override
  String giftToastMany(int count) {
    return '$count new treats from friends 🎁';
  }

  @override
  String get giftToastView => 'View';

  @override
  String get giftsEmpty =>
      'No treats yet. When a friend sends you one, it will show up here.';

  @override
  String get giftsClearAll => 'Clear all';

  @override
  String get giftsClearConfirm => 'Remove all notifications?';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '$count d ago';
  }

  @override
  String get sendTreat => 'Send a treat';

  @override
  String get sendTreatTitle => 'Send a treat to a friend';

  @override
  String get sendTreatChoose => 'Choose a treat';

  @override
  String sendTreatCost(int cost) {
    return '$cost points';
  }

  @override
  String get sendTreatFriends => 'Focusing right now';

  @override
  String get sendTreatInfo =>
      'Only friends who are in a focus session right now can receive treats.';

  @override
  String get sendTreatNobody =>
      'Nobody is focusing right now. Check back in a bit!';

  @override
  String sendTreatMinLeft(int minutes) {
    return '$minutes min left';
  }

  @override
  String get sendTreatSend => 'Send';

  @override
  String sendTreatSent(String emoji, String name) {
    return '$emoji Sent to $name!';
  }

  @override
  String get sendTreatUnavailable =>
      'They just stopped focusing, or you already sent them a treat a moment ago.';

  @override
  String get sendTreatSignIn => 'Log in to send treats to friends.';

  @override
  String get sendTreatRefresh => 'Refresh';

  @override
  String get focusStatusTitle => 'Show when I\'m focusing';

  @override
  String get focusStatusHelp =>
      'Friends can send you treats while a focus session is running. Other users can see your display name and when your session ends.';

  @override
  String get focusStatusSignIn => 'Log in to turn this on.';

  @override
  String get authErrorGeneric => 'An error occurred';

  @override
  String get authSignInFailed => 'Could not sign in';

  @override
  String get authSignUpFailed => 'Could not sign up';

  @override
  String get emailRequired => 'Email is required';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get passwordRequired => 'Password is required';

  @override
  String get passwordTooShort => 'Password must be at least 6 characters';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get passwordHint => 'At least 6 characters';

  @override
  String get signingIn => 'Signing in...';

  @override
  String get signingUp => 'Signing up...';

  @override
  String get continueAsGuest => 'Continue as guest';

  @override
  String get resetPasswordTitle => 'Reset Password';

  @override
  String get yourEmailAddress => 'Your email address';

  @override
  String get resetEmailSent => 'Password reset email sent';

  @override
  String get deleteConfirmTitle =>
      'Are you sure you want to delete your account?';

  @override
  String get deleteIrreversible =>
      'This cannot be undone. All your data will be permanently deleted:';

  @override
  String get deleteItemStudy => 'All your study data';

  @override
  String get deleteItemBadges => 'Badges and points you\'ve earned';

  @override
  String get deleteItemStreak => 'Your streak records';

  @override
  String get deleteItemCafe => 'Your virtual cafe inventory';

  @override
  String get deleteConfirmCheckbox =>
      'I confirm that my account will be permanently deleted';

  @override
  String get deleting => 'Deleting account...';

  @override
  String get deleteWebHint =>
      'If the button doesn\'t work, you can delete it on the web:';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get securityCheck => 'Security Check';

  @override
  String get reauthPrompt => 'Enter your password again to delete your account';

  @override
  String get guestName => 'Guest';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get signInOrSignUp => 'Log In / Sign Up';

  @override
  String get logoutConfirm => 'Are you sure you want to log out?';

  @override
  String get leaderboardLoadFailed => 'Could not load the leaderboard';

  @override
  String get leaderboardEmpty => 'Nobody is on the leaderboard yet';

  @override
  String get leaderboardSignInPrompt => 'Log in to join the leaderboard';

  @override
  String streakDays(int count) {
    return '🔥 $count-day streak';
  }

  @override
  String pointsCount(int count) {
    return '$count pts';
  }

  @override
  String get noStudyData => 'No study data yet';

  @override
  String get adNotCompleted => 'Ad not completed';

  @override
  String get adUnavailable => 'The ad is not available right now';

  @override
  String get shareCaption =>
      '🔥 I\'m focusing with Study Cafe! #StudyCafe #Pomodoro';

  @override
  String shareCaptionWithLink(String link) {
    return '🔥 I\'m focusing with Study Cafe! Join me: $link';
  }

  @override
  String get shareSubject => 'I studied with Study Cafe!';

  @override
  String shareSummary(int minutes, int streak, int points, String link) {
    return '🎯 I focused for $minutes minutes today!\n\n🔥 My $streak-day streak continues\n⭐ I earned $points points in total\n\nStart focusing with Study Cafe too!\n$link\n\n#StudyCafe #Pomodoro #StudyGram #Focus';
  }

  @override
  String get shareCardFailed => 'Could not create the card';

  @override
  String get shareCardStreak => 'STREAK';

  @override
  String get shareCardPoints => 'POINTS';

  @override
  String shareCardLongest(int days) {
    return 'Longest: $days days';
  }

  @override
  String get inviteBonus =>
      'You get +200 points for every friend who joins with your code, and they get +100!';

  @override
  String get inviteStep1 => 'Share your invite code with a friend';

  @override
  String get inviteStep2 => 'They sign up and enter your code on this screen';

  @override
  String get inviteStep3 => 'You get +200 points and they get +100!';

  @override
  String inviteMessage(String link) {
    return 'Start focusing with Study Cafe! $link';
  }

  @override
  String get faqPomodoroQ => 'What is the Pomodoro technique?';

  @override
  String get faqPomodoroA =>
      'A productive study method built on 25 minutes of focus followed by a 5-minute break. After every 4 sessions, take a longer 15-30 minute break.';

  @override
  String get faqPointsQ => 'How do I earn points?';

  @override
  String get faqPointsA =>
      'You earn 10 points for every completed Pomodoro session and 2 points for breaks. You can also earn +50 points by watching an ad.';

  @override
  String get faqCafeQ => 'What can I do in the virtual cafe?';

  @override
  String get faqCafeA =>
      'Spend your points on virtual items like coffee, tea and dessert, and set the mood with ambient sounds.';

  @override
  String get faqStreakQ => 'How do I keep my streak?';

  @override
  String get faqStreakA =>
      'Complete at least one Pomodoro session every day to keep your streak going. If you skip a day, it resets.';

  @override
  String get faqDataQ => 'Is my data safe?';

  @override
  String get faqDataA =>
      'Your data is stored on your device. Log in to join the leaderboard. You can read our privacy policy for details.';

  @override
  String get faqDeleteQ => 'How do I delete my account?';

  @override
  String get faqDeleteA =>
      'Go to Profile → Delete Account, or delete it permanently from the web.';

  @override
  String get helpMoreQuestions => 'Have another question?';

  @override
  String contactUs(String email) {
    return 'Contact us: $email';
  }

  @override
  String get onboardFocusTitle => 'Focus';

  @override
  String get onboardFocusBody =>
      'Study efficiently with the Pomodoro technique. 25 minutes of focus, 5 minutes of break.';

  @override
  String get onboardEarnTitle => 'Earn';

  @override
  String get onboardEarnBody =>
      'Earn points after every session. Buy coffee, tea and dessert in your virtual cafe.';

  @override
  String get onboardAchieveTitle => 'Achieve';

  @override
  String get onboardAchieveBody =>
      'Unlock badges, keep your streak alive and track your stats.';

  @override
  String get notifFocusDone => 'Focus session done, time for a break! ☕';

  @override
  String get notifBreakDone => 'Break is over, time to focus!';

  @override
  String get shareCardFocused => 'FOCUSED';

  @override
  String get shareCardMinutes => 'minutes';

  @override
  String get shareCardMyStreak => 'MY STREAK';

  @override
  String daysCount(int count) {
    return '$count days';
  }

  @override
  String get daysUnit => 'days';

  @override
  String get adRewardEarned => '🎉 You earned +50 points!';

  @override
  String get shareRewardEarned => '🎉 You earned +25 points for sharing!';

  @override
  String get shareYourSuccess => 'Share Your Achievement';

  @override
  String get deleteAccountPermanently => 'Delete Account Permanently';

  @override
  String get inviteTitle => 'Invite Your Friends';

  @override
  String get howItWorks => 'How It Works';

  @override
  String get onboardNext => 'Next';

  @override
  String get onboardSkip => 'Skip';

  @override
  String get splashTagline => 'Gamified Study Cafe';

  @override
  String get rewardedAdHint => 'Earn +50 points';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get consentTitle => 'Help us improve Study Cafe';

  @override
  String get consentBody =>
      'With your permission, Study Cafe collects anonymous usage statistics and crash reports (Google Firebase Analytics and Crashlytics). They include things like which screens are used, your device model and Android version, and an app instance ID. They never include your name, email or study content. This data is processed on Google servers outside Türkiye. Nothing is collected until you choose.';

  @override
  String get consentFootnote =>
      'Either choice keeps every feature working. You can change it any time in Settings. Ads are handled separately by Google AdMob.';

  @override
  String get consentAccept => 'Allow';

  @override
  String get consentDecline => 'Do not allow';

  @override
  String get consentPrivacyLink => 'Read the privacy policy';

  @override
  String get analyticsConsentTitle => 'Anonymous usage and crash data';

  @override
  String get analyticsConsentHelp =>
      'Helps us fix problems. Off means nothing is sent.';

  @override
  String get exportData => 'Export my data';

  @override
  String get exportDataHelp =>
      'Saves a copy of your progress and account details as a JSON file.';

  @override
  String get exportDataFailed => 'Could not export your data.';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get clearCacheHelp =>
      'Removes temporary files such as share images. Your progress, points and settings are kept.';

  @override
  String get cacheCleared => 'Cache cleared.';

  @override
  String cafeBalance(int points) {
    return 'Your balance: $points points';
  }

  @override
  String cafeBoostDesc(String boost, int sessions) {
    return 'Earn $boost points for your next $sessions focus sessions.';
  }

  @override
  String get cafeShieldDesc =>
      'Covers a missed day so your streak does not break. Used automatically.';

  @override
  String cafeOwned(int count) {
    return 'Owned: $count';
  }

  @override
  String cafeBuy(int cost) {
    return 'Buy · $cost points';
  }

  @override
  String get cafeUse => 'Use now';

  @override
  String cafeBoostStarted(String boost, int sessions) {
    return 'Boost on! $boost points for your next $sessions focus sessions.';
  }

  @override
  String get cafeBoostBusy =>
      'A boost is already running. Use the next one when it ends.';

  @override
  String cafeBoostBanner(String boost, int sessions) {
    return '$boost points · $sessions focus sessions left';
  }

  @override
  String cafeShieldBanner(int count) {
    return 'Streak shields: $count';
  }

  @override
  String peopleFocusing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are focusing right now',
      one: '1 person is focusing right now',
    );
    return '$_temp0';
  }

  @override
  String sessionRewardPlain(int points) {
    return '+$points points earned!';
  }

  @override
  String sessionRewardBoost(int points, String boost) {
    return '+$points points earned ($boost boost)!';
  }

  @override
  String get reminderTitle => 'Daily study reminder';

  @override
  String get reminderHelp =>
      'A friendly nudge at the time you choose. It is skipped on days you already studied.';

  @override
  String reminderAt(String time) {
    return 'Reminder at $time';
  }

  @override
  String get dailyGoalTitle => 'Daily goal';

  @override
  String dailyGoalProgress(int done, int goal) {
    return '$done / $goal min today';
  }

  @override
  String get dailyGoalReached => 'Goal reached! Great work today.';

  @override
  String get dailyGoalChange => 'Change your daily goal';

  @override
  String get subjectPick => 'Choose a subject';

  @override
  String get subjectTitle => 'What are you studying?';

  @override
  String get subjectNone => 'No subject';

  @override
  String get subjectAddHint => 'Add a subject (e.g. Math)';

  @override
  String get statsBySubject => 'By subject';

  @override
  String levelLabel(int level) {
    return 'Level $level';
  }

  @override
  String get weeklyReportTitle => 'Weekly report';

  @override
  String weeklyReportSummary(int minutes, int days) {
    return '$minutes min focused over $days days this week';
  }

  @override
  String weeklyReportChange(int percent) {
    return '$percent% vs last week';
  }

  @override
  String get weeklyReportShare => 'Share report';

  @override
  String weeklyReportMessage(int minutes, String link) {
    return 'I studied $minutes minutes this week with Study Cafe! $link';
  }

  @override
  String get weeklyCardCaption => 'minutes this week';

  @override
  String weeklyCardDays(int days) {
    return 'Studied on $days days';
  }

  @override
  String weeklyCardTop(String subject) {
    return 'Top subject: $subject';
  }

  @override
  String get streakShare => 'Share streak';

  @override
  String get streakCardTitle => 'MY STUDY STREAK';

  @override
  String streakCardCaption(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days in a row',
      one: 'day in a row',
    );
    return '$_temp0';
  }

  @override
  String streakMessage(int days, String link) {
    return '$days-day study streak on Study Cafe! Can you beat it? $link';
  }

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get tasksAddHint => 'Add a task';

  @override
  String get tasksDelete => 'Delete task';

  @override
  String get roomTitle => 'Study room';

  @override
  String get roomIntro =>
      'Study together with friends. Enter a friend’s invite code to join their room, or host your own and share your code.';

  @override
  String get roomCodeHint => 'Invite code (6 characters)';

  @override
  String get roomCodeInvalid => 'A code has 6 characters.';

  @override
  String get roomJoin => 'Join room';

  @override
  String roomHost(String code) {
    return 'Host my room ($code)';
  }

  @override
  String get roomJoinFailed =>
      'Could not join. Check the code and your connection.';

  @override
  String get roomSignInRequired => 'Log in to use study rooms.';

  @override
  String roomCodeLabel(String code) {
    return 'Room $code';
  }

  @override
  String get roomLeave => 'Leave room';

  @override
  String roomInviteMessage(String code, String link) {
    return 'Study with me on Study Cafe! Room code: $code $link';
  }

  @override
  String get roomActiveNow => 'Active now';

  @override
  String roomActiveMinutes(int minutes) {
    return 'Active $minutes min ago';
  }

  @override
  String roomActiveHours(int hours) {
    return 'Active $hours h ago';
  }

  @override
  String roomActiveDays(int days) {
    return 'Active $days d ago';
  }

  @override
  String get onboardGoalTitle => 'Set your daily focus goal';

  @override
  String get onboardGoalBody =>
      'Small, steady sessions beat marathons. Pick a goal you can hit every day and keep your streak alive.';

  @override
  String onboardGoalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get sfxTitle => 'Sound effects';

  @override
  String get cafeTabMenu => 'Menu';

  @override
  String get cafeTabHall => 'Hall';

  @override
  String get cafeTabChat => 'Chat';

  @override
  String get cafeTabGame => 'Games';

  @override
  String get cafeDrinks => 'Drinks';

  @override
  String get cafeFood => 'Food';

  @override
  String get chatHint => 'Write a message...';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEmpty => 'No messages yet. Say hello.';

  @override
  String get chatSignIn => 'Sign in to join the chat.';

  @override
  String get chatClosed => 'The chat is closed for now.';

  @override
  String get chatRulesTitle => 'Chat rules';

  @override
  String get chatRulesBody =>
      'Be kind. Swearing, insults, harassment, links and personal details are not allowed. Everyone can see your messages and your name. Offenders can be reported, blocked and removed. You must be at least 13 to chat.';

  @override
  String get chatAccept => 'I agree';

  @override
  String get chatTooLong => 'That message is too long.';

  @override
  String get chatNoContact => 'Links and contact details are not allowed.';

  @override
  String get chatProfanity =>
      'Please keep it clean: swearing and slang are blocked.';

  @override
  String get chatTooFast => 'Wait a few seconds before the next message.';

  @override
  String get chatHidden => 'Message hidden';

  @override
  String get chatDelete => 'Delete message';

  @override
  String get chatReport => 'Report message';

  @override
  String get chatBlock => 'Block this person';

  @override
  String get chatReported => 'Report sent. Thank you.';

  @override
  String get chatAlreadyReported => 'You already reported this person.';

  @override
  String get chatBlocked => 'Blocked. You will not see their messages.';

  @override
  String get hallTitle => 'Studying now';

  @override
  String get hallEmpty =>
      'Nobody is showing their focus session right now. Turn on focus status to appear here.';

  @override
  String hallMinutesLeft(int minutes) {
    return '$minutes min left';
  }

  @override
  String get skipSession => 'Skip';

  @override
  String get tonightsOrder => 'Tonight\'s Order';

  @override
  String get ambientSoundLabel => 'Ambient sound';

  @override
  String get brewChoice => 'Brew choice';

  @override
  String get soundOff => 'Off';

  @override
  String get noBrew => 'Order in the cafe';

  @override
  String get volume => 'Volume';

  @override
  String get cafeDecor => 'Your Corner';

  @override
  String get decorOwned => 'Unlocked';

  @override
  String get decorNotEnough => 'Not enough points yet';

  @override
  String sessionOfFour(int n) {
    return 'Session $n of 4';
  }

  @override
  String decorPrice(int cost) {
    return '$cost PTS';
  }

  @override
  String dailyAverage(String hours) {
    return 'Daily average: $hours h';
  }

  @override
  String streakNextMilestone(int current, int target) {
    return 'Next milestone: $current/$target days';
  }
}
