import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'F!en'**
  String get appName;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get arabic;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemDefault;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @browse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get browse;

  /// No description provided for @chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @lost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get lost;

  /// No description provided for @found.
  ///
  /// In en, this message translates to:
  /// **'Found'**
  String get found;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @myPosts.
  ///
  /// In en, this message translates to:
  /// **'My Posts'**
  String get myPosts;

  /// No description provided for @changeName.
  ///
  /// In en, this message translates to:
  /// **'Change Name'**
  String get changeName;

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goToHome;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Open Chat'**
  String get openChat;

  /// No description provided for @welcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {userName}'**
  String welcomeTo(String userName);

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @couldNotLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications'**
  String get couldNotLoadNotifications;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @unreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'{count} unread notifications'**
  String unreadNotifications(int count);

  /// No description provided for @failedUpdateNotification.
  ///
  /// In en, this message translates to:
  /// **'Failed to update notification: {error}'**
  String failedUpdateNotification(String error);

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @hideConversation.
  ///
  /// In en, this message translates to:
  /// **'Hide conversation'**
  String get hideConversation;

  /// No description provided for @deleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation'**
  String get deleteConversation;

  /// No description provided for @deleteConversationTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get deleteConversationTitle;

  /// No description provided for @confirmDeleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this conversation?'**
  String get confirmDeleteConversation;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @conversationHiddenSuccess.
  ///
  /// In en, this message translates to:
  /// **'Conversation hidden successfully'**
  String get conversationHiddenSuccess;

  /// No description provided for @conversationDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Conversation deleted successfully'**
  String get conversationDeletedSuccess;

  /// No description provided for @couldNotHideConversation.
  ///
  /// In en, this message translates to:
  /// **'Could not hide conversation: {error}'**
  String couldNotHideConversation(String error);

  /// No description provided for @couldNotDeleteConversation.
  ///
  /// In en, this message translates to:
  /// **'Could not delete conversation: {error}'**
  String couldNotDeleteConversation(String error);

  /// No description provided for @conversationOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Conversation options'**
  String get conversationOptionsTooltip;

  /// No description provided for @hiddenConversationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hidden conversations'**
  String get hiddenConversationsTooltip;

  /// No description provided for @messagesRefreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get messagesRefreshTooltip;

  /// No description provided for @couldNotLoadConversations.
  ///
  /// In en, this message translates to:
  /// **'Could not load conversations'**
  String get couldNotLoadConversations;

  /// No description provided for @noConversationsYet.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversationsYet;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @userLabel.
  ///
  /// In en, this message translates to:
  /// **'User {id}'**
  String userLabel(int id);

  /// No description provided for @editMessage.
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get editMessage;

  /// No description provided for @deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete message'**
  String get deleteMessage;

  /// No description provided for @editMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your new message'**
  String get editMessageHint;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @deleteMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete message?'**
  String get deleteMessageTitle;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This message will be deleted from the conversation.'**
  String get confirmDeleteMessage;

  /// No description provided for @messageUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Message updated successfully'**
  String get messageUpdatedSuccess;

  /// No description provided for @messageDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Message deleted successfully'**
  String get messageDeletedSuccess;

  /// No description provided for @couldNotSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not send message: {error}'**
  String couldNotSendMessage(String error);

  /// No description provided for @couldNotEditMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not edit message: {error}'**
  String couldNotEditMessage(String error);

  /// No description provided for @couldNotDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not delete message: {error}'**
  String couldNotDeleteMessage(String error);

  /// No description provided for @messageEditedLabel.
  ///
  /// In en, this message translates to:
  /// **'Edited'**
  String get messageEditedLabel;

  /// No description provided for @messageSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get messageSent;

  /// No description provided for @messageDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get messageDelivered;

  /// No description provided for @messageSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get messageSeen;

  /// No description provided for @deletedMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'This message was deleted'**
  String get deletedMessageLabel;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatTitle;

  /// No description provided for @couldNotLoadMessages.
  ///
  /// In en, this message translates to:
  /// **'Could not load messages'**
  String get couldNotLoadMessages;

  /// No description provided for @noMessagesGreeting.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hello!'**
  String get noMessagesGreeting;

  /// No description provided for @typeMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessageHint;

  /// No description provided for @hiddenConversationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Hidden Conversations'**
  String get hiddenConversationsTitle;

  /// No description provided for @restoreConversation.
  ///
  /// In en, this message translates to:
  /// **'Restore conversation'**
  String get restoreConversation;

  /// No description provided for @conversationRestoredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Conversation restored successfully'**
  String get conversationRestoredSuccess;

  /// No description provided for @couldNotRestoreConversation.
  ///
  /// In en, this message translates to:
  /// **'Could not restore conversation: {error}'**
  String couldNotRestoreConversation(String error);

  /// No description provided for @couldNotLoadHiddenConversations.
  ///
  /// In en, this message translates to:
  /// **'Could not load hidden conversations'**
  String get couldNotLoadHiddenConversations;

  /// No description provided for @noHiddenConversations.
  ///
  /// In en, this message translates to:
  /// **'No hidden conversations'**
  String get noHiddenConversations;

  /// No description provided for @newMessageNotification.
  ///
  /// In en, this message translates to:
  /// **'You received a new message'**
  String get newMessageNotification;

  /// No description provided for @aiMatchNotification.
  ///
  /// In en, this message translates to:
  /// **'You have a new potential match'**
  String get aiMatchNotification;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @resultsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String resultsCount(int count);

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @governorate.
  ///
  /// In en, this message translates to:
  /// **'Governorate'**
  String get governorate;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @noPostsFound.
  ///
  /// In en, this message translates to:
  /// **'No posts found'**
  String get noPostsFound;

  /// No description provided for @noPostsHint.
  ///
  /// In en, this message translates to:
  /// **'Try a different area or fewer filters.'**
  String get noPostsHint;

  /// No description provided for @couldNotLoadPosts.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load posts'**
  String get couldNotLoadPosts;

  /// No description provided for @loadingPosts.
  ///
  /// In en, this message translates to:
  /// **'Looking for posts…'**
  String get loadingPosts;

  /// No description provided for @bags.
  ///
  /// In en, this message translates to:
  /// **'Bags'**
  String get bags;

  /// No description provided for @electronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get electronics;

  /// No description provided for @accessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get accessories;

  /// No description provided for @clothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get clothing;

  /// No description provided for @booksAndStationery.
  ///
  /// In en, this message translates to:
  /// **'Books & Stationery'**
  String get booksAndStationery;

  /// No description provided for @keysAndOthers.
  ///
  /// In en, this message translates to:
  /// **'Keys & Others'**
  String get keysAndOthers;

  /// No description provided for @identification.
  ///
  /// In en, this message translates to:
  /// **'Identification'**
  String get identification;

  /// No description provided for @officialDocuments.
  ///
  /// In en, this message translates to:
  /// **'Official Documents'**
  String get officialDocuments;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toDate;

  /// No description provided for @selectDateRange.
  ///
  /// In en, this message translates to:
  /// **'Select date range'**
  String get selectDateRange;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @homeIntro.
  ///
  /// In en, this message translates to:
  /// **'Let\'s help lost belongings find their way home.'**
  String get homeIntro;

  /// No description provided for @searchHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Search for lost or found items...'**
  String get searchHomeHint;

  /// No description provided for @lostItems.
  ///
  /// In en, this message translates to:
  /// **'Lost Items'**
  String get lostItems;

  /// No description provided for @foundItems.
  ///
  /// In en, this message translates to:
  /// **'Found Items'**
  String get foundItems;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @recentPosts.
  ///
  /// In en, this message translates to:
  /// **'Recent posts'**
  String get recentPosts;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @createPost.
  ///
  /// In en, this message translates to:
  /// **'Create Post'**
  String get createPost;

  /// No description provided for @createLostPost.
  ///
  /// In en, this message translates to:
  /// **'I Lost Something'**
  String get createLostPost;

  /// No description provided for @createFoundPost.
  ///
  /// In en, this message translates to:
  /// **'I Found Something'**
  String get createFoundPost;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Item title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Item description'**
  String get description;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// No description provided for @area.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// No description provided for @postDetails.
  ///
  /// In en, this message translates to:
  /// **'Post Details'**
  String get postDetails;

  /// No description provided for @postUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This post is no longer available.'**
  String get postUnavailable;

  /// No description provided for @keys.
  ///
  /// In en, this message translates to:
  /// **'Keys'**
  String get keys;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @sensitiveItem.
  ///
  /// In en, this message translates to:
  /// **'Sensitive Item'**
  String get sensitiveItem;

  /// No description provided for @statusMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched'**
  String get statusMatched;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @sensitiveWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect personal information'**
  String get sensitiveWarningTitle;

  /// No description provided for @sensitiveWarning.
  ///
  /// In en, this message translates to:
  /// **'Photos are off. Don\'t include ID numbers, full names on documents or other personal details.'**
  String get sensitiveWarning;

  /// No description provided for @sensitivePublic.
  ///
  /// In en, this message translates to:
  /// **'This post will be visible to everyone.'**
  String get sensitivePublic;

  /// No description provided for @sensitivePendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Not published yet'**
  String get sensitivePendingTitle;

  /// No description provided for @sensitivePendingHint.
  ///
  /// In en, this message translates to:
  /// **'Edit this post and save it to publish it.'**
  String get sensitivePendingHint;

  /// No description provided for @sensitiveVerifyHint.
  ///
  /// In en, this message translates to:
  /// **'Verify the item in chat and never share ID numbers.'**
  String get sensitiveVerifyHint;

  /// No description provided for @conversationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This conversation is no longer available.'**
  String get conversationUnavailable;

  /// No description provided for @itemImageOptional.
  ///
  /// In en, this message translates to:
  /// **'Item image (Optional)'**
  String get itemImageOptional;

  /// No description provided for @photoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable for this category'**
  String get photoUnavailable;

  /// No description provided for @editPost.
  ///
  /// In en, this message translates to:
  /// **'Edit post'**
  String get editPost;

  /// No description provided for @deletePost.
  ///
  /// In en, this message translates to:
  /// **'Delete post'**
  String get deletePost;

  /// No description provided for @deletePostTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete post?'**
  String get deletePostTitle;

  /// No description provided for @confirmDeletePost.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" will be deleted for good, with its likes and matches.'**
  String confirmDeletePost(String title);

  /// No description provided for @postDeleted.
  ///
  /// In en, this message translates to:
  /// **'Post deleted.'**
  String get postDeleted;

  /// No description provided for @couldNotDeletePost.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete the post. Check your connection and try again.'**
  String get couldNotDeletePost;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @savingChanges.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get savingChanges;

  /// No description provided for @postUpdated.
  ///
  /// In en, this message translates to:
  /// **'Post updated.'**
  String get postUpdated;

  /// No description provided for @postUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the changes. Check your connection and try again.'**
  String get postUpdateFailed;

  /// No description provided for @notYourPost.
  ///
  /// In en, this message translates to:
  /// **'You can only edit your own posts.'**
  String get notYourPost;

  /// No description provided for @completedPostNotEditable.
  ///
  /// In en, this message translates to:
  /// **'A completed post can\'t be edited.'**
  String get completedPostNotEditable;

  /// No description provided for @couldNotLoadPost.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the post.'**
  String get couldNotLoadPost;

  /// No description provided for @matchDetails.
  ///
  /// In en, this message translates to:
  /// **'Match details'**
  String get matchDetails;

  /// No description provided for @reviewMatch.
  ///
  /// In en, this message translates to:
  /// **'Review match'**
  String get reviewMatch;

  /// No description provided for @possibleMatch.
  ///
  /// In en, this message translates to:
  /// **'Possible match'**
  String get possibleMatch;

  /// No description provided for @checkBeforeHandover.
  ///
  /// In en, this message translates to:
  /// **'Check before handing over'**
  String get checkBeforeHandover;

  /// No description provided for @checkBeforeHandoverHint.
  ///
  /// In en, this message translates to:
  /// **'A match isn\'t proof of ownership. Verify a detail privately in chat. The posts stay active until both of you confirm the return.'**
  String get checkBeforeHandoverHint;

  /// No description provided for @confirmMatch.
  ///
  /// In en, this message translates to:
  /// **'It\'s a match'**
  String get confirmMatch;

  /// No description provided for @rejectMatch.
  ///
  /// In en, this message translates to:
  /// **'Not a match'**
  String get rejectMatch;

  /// No description provided for @confirmMatchQuestion.
  ///
  /// In en, this message translates to:
  /// **'Confirm that both posts are about the same item? This answer can\'t be changed.'**
  String get confirmMatchQuestion;

  /// No description provided for @rejectMatchQuestion.
  ///
  /// In en, this message translates to:
  /// **'Close this match? This can\'t be undone. Both posts stay active.'**
  String get rejectMatchQuestion;

  /// No description provided for @matchClosed.
  ///
  /// In en, this message translates to:
  /// **'This match is closed'**
  String get matchClosed;

  /// No description provided for @matchClosedHint.
  ///
  /// In en, this message translates to:
  /// **'The posts are no longer matched with each other.'**
  String get matchClosedHint;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @confirmedLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmedLabel;

  /// No description provided for @awaitingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Awaiting confirmation'**
  String get awaitingConfirmation;

  /// No description provided for @awaitingYourDecision.
  ///
  /// In en, this message translates to:
  /// **'Awaiting your decision'**
  String get awaitingYourDecision;

  /// No description provided for @confirmHandover.
  ///
  /// In en, this message translates to:
  /// **'Confirm handover'**
  String get confirmHandover;

  /// No description provided for @confirmAfterReturn.
  ///
  /// In en, this message translates to:
  /// **'Confirm after the item is returned'**
  String get confirmAfterReturn;

  /// No description provided for @confirmAfterReturnHint.
  ///
  /// In en, this message translates to:
  /// **'Only continue if you\'ve already handed over the item. Your request counts as your confirmation.'**
  String get confirmAfterReturnHint;

  /// No description provided for @sendHandoverRequest.
  ///
  /// In en, this message translates to:
  /// **'Confirm and send request'**
  String get sendHandoverRequest;

  /// No description provided for @sendHandoverQuestion.
  ///
  /// In en, this message translates to:
  /// **'Have you already handed over the item?'**
  String get sendHandoverQuestion;

  /// No description provided for @waitingForConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation'**
  String get waitingForConfirmation;

  /// No description provided for @pendingPostsActive.
  ///
  /// In en, this message translates to:
  /// **'Pending · Posts stay active'**
  String get pendingPostsActive;

  /// No description provided for @handoverRequest.
  ///
  /// In en, this message translates to:
  /// **'Handover request'**
  String get handoverRequest;

  /// No description provided for @didYouReceive.
  ///
  /// In en, this message translates to:
  /// **'Did you receive the item?'**
  String get didYouReceive;

  /// No description provided for @didYouReceiveHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm only if it\'s safely back with you. If you reject, both posts stay active.'**
  String get didYouReceiveHint;

  /// No description provided for @confirmReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirm receipt'**
  String get confirmReceipt;

  /// No description provided for @rejectRequest.
  ///
  /// In en, this message translates to:
  /// **'Reject request'**
  String get rejectRequest;

  /// No description provided for @confirmReceiptQuestion.
  ///
  /// In en, this message translates to:
  /// **'Confirm that the item is back with you? Both posts will be completed and this can\'t be undone.'**
  String get confirmReceiptQuestion;

  /// No description provided for @rejectRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject this request? It means you haven\'t received the item. Both posts stay active.'**
  String get rejectRequestQuestion;

  /// No description provided for @itemReturned.
  ///
  /// In en, this message translates to:
  /// **'Item returned'**
  String get itemReturned;

  /// No description provided for @itemReturnedHint.
  ///
  /// In en, this message translates to:
  /// **'Both of you confirmed. The Lost and Found posts are now completed and no longer appear in Browse.'**
  String get itemReturnedHint;

  /// No description provided for @requestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get requestRejected;

  /// No description provided for @requestRejectedHint.
  ///
  /// In en, this message translates to:
  /// **'The posts remain active. Discuss the next steps in the conversation.'**
  String get requestRejectedHint;

  /// No description provided for @handoverBusy.
  ///
  /// In en, this message translates to:
  /// **'Another handover is in progress for this item.'**
  String get handoverBusy;

  /// No description provided for @openConversation.
  ///
  /// In en, this message translates to:
  /// **'Open conversation'**
  String get openConversation;

  /// No description provided for @backToConversation.
  ///
  /// In en, this message translates to:
  /// **'Back to conversation'**
  String get backToConversation;

  /// No description provided for @seeMyPosts.
  ///
  /// In en, this message translates to:
  /// **'See my posts'**
  String get seeMyPosts;

  /// No description provided for @requestHandoverConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Request handover confirmation'**
  String get requestHandoverConfirmation;

  /// No description provided for @matchUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated successfully.'**
  String get matchUpdated;

  /// No description provided for @actionNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You\'re not allowed to do this.'**
  String get actionNotAllowed;

  /// No description provided for @actionOutdated.
  ///
  /// In en, this message translates to:
  /// **'The status has changed. The latest status is shown now.'**
  String get actionOutdated;

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your connection and try again.'**
  String get actionFailed;

  /// No description provided for @couldNotLoadMatch.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the match.'**
  String get couldNotLoadMatch;

  /// No description provided for @otherConfirms.
  ///
  /// In en, this message translates to:
  /// **'{name} confirms'**
  String otherConfirms(String name);

  /// No description provided for @handoverWith.
  ///
  /// In en, this message translates to:
  /// **'Handover with {name}'**
  String handoverWith(String name);

  /// No description provided for @waitForOther.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be notified when {name} answers.'**
  String waitForOther(String name);

  /// No description provided for @receiverWaits.
  ///
  /// In en, this message translates to:
  /// **'After you get the item back, {name} sends you a confirmation request here.'**
  String receiverWaits(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
