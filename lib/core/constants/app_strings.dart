/// Centralized string constants for Gig Task Manager.
class AppStrings {
  AppStrings._();

  // --- App ---
  static const String appName = 'Gig Task Manager';
  static const String appTagline = 'Stay on top of your gigs.';

  // --- Auth ---
  static const String signIn = 'Sign In';
  static const String signUp = 'Sign Up';
  static const String logOut = 'Log Out';
  static const String email = 'Email Address';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String forgotPassword = 'Forgot Password?';
  static const String dontHaveAccount = "Don't have an account? ";
  static const String alreadyHaveAccount = 'Already have an account? ';
  static const String createAccount = 'Create Account';
  static const String getStarted = 'Get Started';
  static const String welcomeBack = 'Welcome Back!';
  static const String letsGetStarted = "Let's Get Started!";

  // --- Tasks ---
  static const String myTasks = 'My Tasks';
  static const String addTask = 'Add Task';
  static const String editTask = 'Edit Task';
  static const String deleteTask = 'Delete Task';
  static const String taskTitle = 'Task Title';
  static const String taskDescription = 'Description';
  static const String dueDate = 'Due Date';
  static const String priority = 'Priority';
  static const String completed = 'Completed';
  static const String incomplete = 'Incomplete';
  static const String noTasksFound = 'No tasks found';
  static const String noTasksMessage =
      'Tap the + button to create your first task.';
  static const String searchTasks = 'Search tasks...';
  static const String confirmDelete = 'Delete Task?';
  static const String deleteConfirmMessage = 'This action cannot be undone.';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String save = 'Save';
  static const String update = 'Update';

  // --- Filters ---
  static const String all = 'All';
  static const String high = 'High';
  static const String medium = 'Medium';
  static const String low = 'Low';
  static const String completedFilter = 'Done';
  static const String incompleteFilter = 'Pending';

  // --- Profile ---
  static const String profile = 'Profile';
  static const String editProfile = 'Edit Profile';
  static const String accountSettings = 'Account Settings';
  static const String notifications = 'Notifications';
  static const String darkMode = 'Dark Mode';
  static const String about = 'About';
  static const String version = 'Version';

  // --- Errors ---
  static const String somethingWentWrong =
      'Something went wrong. Please try again.';
  static const String networkError =
      'Network error. Please check your connection.';
  static const String invalidEmail = 'Please enter a valid email address.';
  static const String weakPassword = 'Password must be at least 6 characters.';
  static const String passwordMismatch = 'Passwords do not match.';
  static const String userNotFound = 'No account found with this email.';
  static const String wrongPassword = 'Incorrect password. Please try again.';
  static const String emailAlreadyInUse =
      'An account already exists with this email.';
  static const String fieldRequired = 'This field is required.';
  static const String titleRequired = 'Please enter a task title.';
  static const String dueDateRequired = 'Please select a due date.';

  // --- Success ---
  static const String taskCreated = 'Task created successfully!';
  static const String taskUpdated = 'Task updated successfully!';
  static const String taskDeleted = 'Task deleted.';
  static const String taskCompleted = 'Task marked as complete!';

  // --- Misc ---
  static const String today = 'Today';
  static const String tomorrow = 'Tomorrow';
  static const String yesterday = 'Yesterday';
  static const String overdue = 'Overdue';
  static const String noDueDate = 'No due date';
}
