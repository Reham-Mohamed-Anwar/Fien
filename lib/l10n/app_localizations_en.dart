// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'F!en';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get english => 'English';

  @override
  String get arabic => 'Arabic';

  @override
  String get systemDefault => 'System Default';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get home => 'Home';

  @override
  String get browse => 'Browse';

  @override
  String get chats => 'Chats';

  @override
  String get profile => 'Profile';

  @override
  String get notifications => 'Notifications';

  @override
  String get login => 'Login';

  @override
  String get welcome => 'Welcome';

  @override
  String get lost => 'Lost';

  @override
  String get found => 'Found';

  @override
  String get search => 'Search';

  @override
  String get myPosts => 'My Posts';

  @override
  String get changeName => 'Change Name';

  @override
  String get goToHome => 'Go to Home';

  @override
  String get openChat => 'Open Chat';

  @override
  String welcomeTo(String userName) {
    return 'Welcome, $userName';
  }

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get couldNotLoadNotifications => 'Could not load notifications';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String unreadNotifications(int count) {
    return '$count unread notifications';
  }

  @override
  String failedUpdateNotification(String error) {
    return 'Failed to update notification: $error';
  }

  @override
  String get messagesTitle => 'Messages';

  @override
  String get hideConversation => 'Hide conversation';

  @override
  String get deleteConversation => 'Delete conversation';

  @override
  String get deleteConversationTitle => 'Delete conversation?';

  @override
  String get confirmDeleteConversation =>
      'Are you sure you want to delete this conversation?';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get conversationHiddenSuccess => 'Conversation hidden successfully';

  @override
  String get conversationDeletedSuccess => 'Conversation deleted successfully';

  @override
  String couldNotHideConversation(String error) {
    return 'Could not hide conversation: $error';
  }

  @override
  String couldNotDeleteConversation(String error) {
    return 'Could not delete conversation: $error';
  }

  @override
  String get conversationOptionsTooltip => 'Conversation options';

  @override
  String get hiddenConversationsTooltip => 'Hidden conversations';

  @override
  String get messagesRefreshTooltip => 'Refresh';

  @override
  String get couldNotLoadConversations => 'Could not load conversations';

  @override
  String get noConversationsYet => 'No conversations yet';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String userLabel(int id) {
    return 'User $id';
  }

  @override
  String get editMessage => 'Edit message';

  @override
  String get deleteMessage => 'Delete message';

  @override
  String get editMessageHint => 'Enter your new message';

  @override
  String get saveAction => 'Save';

  @override
  String get deleteMessageTitle => 'Delete message?';

  @override
  String get confirmDeleteMessage =>
      'This message will be deleted from the conversation.';

  @override
  String get messageUpdatedSuccess => 'Message updated successfully';

  @override
  String get messageDeletedSuccess => 'Message deleted successfully';

  @override
  String couldNotSendMessage(String error) {
    return 'Could not send message: $error';
  }

  @override
  String couldNotEditMessage(String error) {
    return 'Could not edit message: $error';
  }

  @override
  String couldNotDeleteMessage(String error) {
    return 'Could not delete message: $error';
  }

  @override
  String get messageEditedLabel => 'Edited';

  @override
  String get deletedMessageLabel => 'This message was deleted';

  @override
  String get chatTitle => 'Chat';

  @override
  String get couldNotLoadMessages => 'Could not load messages';

  @override
  String get noMessagesGreeting => 'No messages yet. Say hello!';

  @override
  String get typeMessageHint => 'Type a message...';

  @override
  String get hiddenConversationsTitle => 'Hidden Conversations';

  @override
  String get restoreConversation => 'Restore conversation';

  @override
  String get conversationRestoredSuccess =>
      'Conversation restored successfully';

  @override
  String couldNotRestoreConversation(String error) {
    return 'Could not restore conversation: $error';
  }

  @override
  String get couldNotLoadHiddenConversations =>
      'Could not load hidden conversations';

  @override
  String get noHiddenConversations => 'No hidden conversations';

  @override
  String get newMessageNotification => 'You received a new message';

  @override
  String get aiMatchNotification => 'You have a new potential match';

  @override
  String get all => 'All';

  @override
  String resultsCount(int count) {
    return '$count results';
  }

  @override
  String get filters => 'Filters';

  @override
  String get governorate => 'Governorate';

  @override
  String get city => 'City';

  @override
  String get date => 'Date';

  @override
  String get category => 'Category';

  @override
  String get applyFilters => 'Apply Filters';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get noPostsFound => 'No posts found';

  @override
  String get noPostsHint => 'Try a different area or fewer filters.';

  @override
  String get couldNotLoadPosts => 'Couldn\'t load posts';

  @override
  String get loadingPosts => 'Looking for posts…';

  @override
  String get bags => 'Bags';

  @override
  String get electronics => 'Electronics';

  @override
  String get accessories => 'Accessories';

  @override
  String get clothing => 'Clothing';

  @override
  String get booksAndStationery => 'Books & Stationery';

  @override
  String get keysAndOthers => 'Keys & Others';

  @override
  String get identification => 'Identification';

  @override
  String get officialDocuments => 'Official Documents';

  @override
  String get fromDate => 'From';

  @override
  String get toDate => 'To';

  @override
  String get selectDateRange => 'Select date range';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get homeIntro => 'Let\'s help lost belongings find their way home.';

  @override
  String get searchHomeHint => 'Search for lost or found items...';

  @override
  String get lostItems => 'Lost Items';

  @override
  String get foundItems => 'Found Items';

  @override
  String get categories => 'Categories';

  @override
  String get recentPosts => 'Recent posts';

  @override
  String get seeAll => 'See All';

  @override
  String get createPost => 'Create Post';

  @override
  String get createLostPost => 'I Lost Something';

  @override
  String get createFoundPost => 'I Found Something';

  @override
  String get title => 'Item title';

  @override
  String get description => 'Item description';

  @override
  String get requiredField => 'This field is required';

  @override
  String get area => 'Area';
}
